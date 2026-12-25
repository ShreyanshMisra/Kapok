import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/services/sync_operation.dart';
import 'package:kapok_app/core/services/sync_service.dart';
import 'package:kapok_app/data/models/task_model.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.start();
    when(() => app.firebase.createTask(any())).thenAnswer((_) async {});
    when(() => app.firebase.updateTask(any())).thenAnswer((_) async {});
  });

  tearDown(() => app.stop());

  Future<void> queueOffline(List<SyncOperation> operations) async {
    app.online = false;
    for (final operation in operations) {
      await app.sync.submit(operation);
    }
    await pumpEventQueue();
    app.online = true;
  }

  test('an online change is sent right away and not queued', () async {
    await app.sync.submit(SyncOperation.createTask(makeTask('t1')));

    verify(() => app.firebase.createTask(any())).called(1);
    expect(app.sync.pendingCount, 0);
    expect(app.sync.currentSyncState, SyncState.synced);
  });

  test('changes queued before a restart are replayed in order', () async {
    await queueOffline([
      SyncOperation.createTask(makeTask('t1', assignedTo: 'member')),
      SyncOperation.updateTask(makeTask('t1', status: TaskStatus.completed)),
      SyncOperation.createTask(makeTask('t2')),
    ]);

    await app.restart();
    expect(app.sync.pendingCount, 3);
    await app.sync.syncPendingChanges();

    final sent = verifyInOrder([
      () => app.firebase.createTask(captureAny()),
      () => app.firebase.updateTask(captureAny()),
      () => app.firebase.createTask(captureAny()),
    ]).captured;
    final first = sent.first.single as TaskModel;
    expect(first.assignedTo, 'member');
    expect(first.latitude, 42.39);
    expect((sent[1].single as TaskModel).status, TaskStatus.completed);
    expect((sent[2].single as TaskModel).id, 't2');
    expect(app.sync.pendingCount, 0);
    expect(app.sync.failedChanges, isEmpty);
  });

  test('a new change waits behind older queued ones', () async {
    await queueOffline([SyncOperation.createTask(makeTask('t1'))]);

    await app.sync.submit(SyncOperation.createTask(makeTask('t2')));
    await app.sync.syncPendingChanges();

    final sent = verify(
      () => app.firebase.createTask(captureAny()),
    ).captured.cast<TaskModel>();
    expect(sent.map((task) => task.id), ['t1', 't2']);
  });

  test('a lost connection keeps the change queued', () async {
    when(
      () => app.firebase.createTask(any()),
    ).thenThrow(firestoreError('unavailable'));

    await app.sync.submit(SyncOperation.createTask(makeTask('t1')));
    await app.sync.syncPendingChanges();

    expect(app.sync.pendingCount, 1);
    expect(app.sync.failedChanges, isEmpty);
    expect(app.sync.currentSyncState, SyncState.pending);
  });

  test('a refused live change is thrown, not queued', () async {
    when(
      () => app.firebase.createTask(any()),
    ).thenThrow(firestoreError('permission-denied'));

    await expectLater(
      app.sync.submit(SyncOperation.createTask(makeTask('t1'))),
      throwsA(anything),
    );
    expect(app.sync.pendingCount, 0);
  });

  group('a refused queued change', () {
    setUp(() async {
      await queueOffline([
        SyncOperation.createTask(makeTask('refused')),
        SyncOperation.createTask(makeTask('fine')),
      ]);
      when(() => app.firebase.createTask(any())).thenAnswer((call) async {
        final task = call.positionalArguments.single as TaskModel;
        if (task.id == 'refused') throw firestoreError('permission-denied');
      });
      await app.sync.syncPendingChanges();
    });

    test('is kept for the user and does not block later ones', () async {
      expect(app.sync.pendingCount, 0);
      expect(app.sync.failedChanges.single.operation?.label, 'Task refused');
      expect(app.sync.currentSyncState, SyncState.error);
      expect(app.reportedErrors, hasLength(1));
      verify(() => app.firebase.createTask(any())).called(2);
    });

    test('survives a restart and can be retried', () async {
      await app.restart();
      when(() => app.firebase.createTask(any())).thenAnswer((_) async {});

      await app.sync.retryFailed();

      expect(app.sync.failedChanges, isEmpty);
      expect(app.sync.currentSyncState, SyncState.synced);
    });

    test('can be discarded', () async {
      await app.sync.discardFailed();

      expect(app.sync.failedChanges, isEmpty);
      expect(app.sync.pendingCount, 0);
    });
  });

  test("another account's changes are neither sent nor counted", () async {
    await queueOffline([SyncOperation.createTask(makeTask('t1'))]);

    app.userId = 'someone_else';
    await app.sync.syncPendingChanges();
    expect(app.sync.pendingCount, 0);
    verifyNever(() => app.firebase.createTask(any()));

    app.userId = 'member';
    await app.sync.syncPendingChanges();
    verify(() => app.firebase.createTask(any())).called(1);
  });

  test('changes queued by older builds are replayed', () async {
    await app.hive.syncBox.put('sync_1', {
      'operation': 'create',
      'data': makeTask('old').toJson(),
    });
    await app.restart();

    await app.sync.syncPendingChanges();

    verify(() => app.firebase.createTask(any())).called(1);
  });

  test('an unreadable change is set aside instead of deleted', () async {
    await app.hive.syncBox.put('sync_1', {'operation': 'join_team'});

    await app.sync.syncPendingChanges();

    expect(app.sync.pendingCount, 0);
    expect(app.sync.failedChanges, hasLength(1));
  });

  test('simultaneous syncs send each change once', () async {
    await queueOffline([SyncOperation.createTask(makeTask('t1'))]);
    final gate = Completer<void>();
    when(() => app.firebase.createTask(any())).thenAnswer((_) => gate.future);

    final both = Future.wait([
      app.sync.syncPendingChanges(),
      app.sync.syncPendingChanges(),
    ]);
    await pumpEventQueue();
    gate.complete();
    await both;

    verify(() => app.firebase.createTask(any())).called(1);
  });

  group('automatic retries', () {
    SyncService retrying(List<Duration> delays) {
      final sync = SyncService(
        hive: app.hive,
        firebaseSource: app.firebase,
        networkChecker: app.network,
        currentUserId: () => app.userId,
        retryDelays: delays,
      );
      addTearDown(sync.dispose);
      return sync;
    }

    Future<void> waitUntilSent(SyncService sync) async {
      for (var i = 0; i < 100 && sync.pendingCount > 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(sync.pendingCount, 0);
    }

    test('go on past the last delay, with no connectivity event', () async {
      final sync = retrying(const [Duration(milliseconds: 5)]);
      app.online = false;
      await sync.submit(SyncOperation.createTask(makeTask('t1')));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(sync.pendingCount, 1);

      app.online = true;
      await waitUntilSent(sync);
    });

    test('retryNow does not wait for the next delay', () async {
      final sync = retrying(const [Duration(hours: 1)]);
      app.online = false;
      await sync.submit(SyncOperation.createTask(makeTask('t1')));
      await pumpEventQueue();

      app.online = true;
      sync.retryNow();
      await waitUntilSent(sync);
    });
  });

  test('a change queued just as an upload finishes is sent too', () async {
    await queueOffline([SyncOperation.createTask(makeTask('t1'))]);

    // The queue is empty, but the upload hasn't returned yet.
    final uploading = app.sync.syncPendingChanges();
    while (app.sync.pendingCount > 0) {
      await Future<void>.delayed(Duration.zero);
    }
    app.online = false;
    await app.sync.submit(SyncOperation.createTask(makeTask('t2')));
    app.online = true;
    await uploading;
    await app.sync.syncPendingChanges();

    expect(app.sync.pendingCount, 0);
  });
}
