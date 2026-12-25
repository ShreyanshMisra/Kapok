import 'dart:async';
import 'dart:math';

import '../../data/models/task_model.dart';
import '../../data/models/team_model.dart';
import '../../data/models/user_model.dart';
import '../../data/sources/firebase_source.dart';
import '../error/failure_kind.dart';
import '../utils/json_map.dart';
import '../utils/logger.dart';
import 'hive_service.dart';
import 'network_checker.dart';
import 'sync_operation.dart';

/// Sync state enum for UI display
enum SyncState { synced, syncing, pending, error }

/// A change the server refused, kept for the user to retry or discard.
class FailedSync {
  const FailedSync({required this.key, required this.operation});

  final String key;
  final SyncOperation? operation;
}

/// Sends changes to the server, queueing them in Hive while that isn't
/// possible.
///
/// Repositories call [submit] for both online and offline changes, so a
/// replayed change goes through exactly the same write as a live one.
/// Changes are applied in the order they were made. One the server refuses
/// moves to a separate box, where the user can see it, instead of being lost
/// or blocking the ones behind it.
class SyncService {
  SyncService({
    required HiveService hive,
    required FirebaseSource firebaseSource,
    required NetworkChecker networkChecker,
    required String? Function() currentUserId,
    void Function(Object error, StackTrace stack, String reason)? reportError,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 5),
      Duration(seconds: 30),
      Duration(minutes: 5),
      Duration(minutes: 5),
    ],
  }) : _hive = hive,
       _firebaseSource = firebaseSource,
       _networkChecker = networkChecker,
       _currentUserId = currentUserId,
       _reportError = reportError;

  final HiveService _hive;
  final FirebaseSource _firebaseSource;
  final NetworkChecker _networkChecker;
  final String? Function() _currentUserId;
  final void Function(Object, StackTrace, String)? _reportError;

  /// Waits between attempts while changes are queued. The last one repeats
  /// until everything is uploaded, because a phone on a weak signal may never
  /// report that its connection came back. Empty turns retries off.
  final List<Duration> retryDelays;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _retryTimer;
  int _retryCount = 0;
  Future<void>? _running;

  /// Set when a change is queued after the running upload last read the queue.
  bool _hasUnseenChanges = false;
  int _lastKeyMicros = 0;

  final _states = StreamController<SyncState>.broadcast();
  SyncState _state = SyncState.synced;

  Stream<SyncState> get syncStateStream => _states.stream;
  SyncState get currentSyncState => _state;

  /// Starts listening for connectivity and uploads anything left from the
  /// last session.
  Future<void> initialize() async {
    _connectivitySubscription = _networkChecker.onConnectivityChanged.listen((
      online,
    ) {
      if (online) retryNow();
    });
    _refreshState();
    unawaited(syncPendingChanges());
  }

  /// Applies [operation] on the server, or queues it if the server can't be
  /// reached. Returns what the write produced (the stored team for
  /// create_team), or null when queued or when there is nothing to return.
  ///
  /// Throws if the server refuses the change.
  Future<Object?> submit(SyncOperation operation) async {
    // Older changes must land first, or replaying them later would overwrite
    // this one.
    final mustQueue =
        _ownEntries().isNotEmpty || !await _networkChecker.isConnected();
    if (!mustQueue) {
      try {
        return await _apply(operation);
      } catch (e) {
        if (!isTransientFailure(e)) rethrow;
        Logger.sync('Could not reach the server, queueing', error: e);
      }
    }
    await _enqueue(operation);
    retryNow();
    return null;
  }

  /// Tries again right away and restarts the retry schedule, for example when
  /// the user comes back to the app.
  void retryNow() {
    _retryCount = 0;
    unawaited(syncPendingChanges());
  }

  Future<void> _enqueue(SyncOperation operation) async {
    // Keys sort in creation order, even for changes in the same microsecond.
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastKeyMicros = now > _lastKeyMicros ? now : _lastKeyMicros + 1;
    await _hive.syncBox.put('sync_$_lastKeyMicros', {
      ...operation.toStored(),
      'ownerId': _currentUserId(),
    });
    _hasUnseenChanges = true;
    _refreshState();
  }

  /// Uploads queued changes. Calls made while an upload is running share it.
  /// One that is about to finish starts over if something was queued meanwhile.
  Future<void> syncPendingChanges() => _running ??= _drain().whenComplete(() {
    _running = null;
    return _hasUnseenChanges ? syncPendingChanges() : null;
  });

  Future<void> _drain() async {
    _retryTimer?.cancel();
    _hasUnseenChanges = false;
    if (_ownEntries().isEmpty) {
      _refreshState();
      return;
    }
    if (!await _networkChecker.isConnected(fresh: true)) {
      _refreshState();
      _scheduleRetry();
      return;
    }

    _setState(SyncState.syncing);
    // Re-read each time: changes can be queued while this is running.
    while (true) {
      _hasUnseenChanges = false;
      final entries = _ownEntries();
      if (entries.isEmpty) break;
      final (key, stored) = entries.first;
      try {
        final operation = SyncOperation.fromStored(stored);
        final result = await _apply(operation);
        if (result is TeamModel) {
          await _hive.storeTeam(result.id, result.toJson());
        }
        await _hive.syncBox.delete(key);
      } catch (e, stack) {
        if (isPermanentFailure(e)) {
          Logger.sync('Server refused ${stored['operation']}', error: e);
          await _hive.failedSyncBox.put(key, stored);
          await _hive.syncBox.delete(key);
          _reportError?.call(e, stack, 'Refused ${stored['operation']}');
          continue;
        }
        Logger.sync('Sync interrupted, will retry', error: e);
        _refreshState();
        _scheduleRetry();
        return;
      }
    }

    _retryCount = 0;
    await _hive.storeSetting(
      'lastSyncTimestamp',
      DateTime.now().toIso8601String(),
    );
    _refreshState();
  }

  void _scheduleRetry() {
    if (retryDelays.isEmpty || _states.isClosed) return;
    final delay = retryDelays[min(_retryCount++, retryDelays.length - 1)];
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, syncPendingChanges);
  }

  Future<Object?> _apply(SyncOperation op) async {
    switch (op.name) {
      case 'create_task':
        await _firebaseSource.createTask(TaskModel.fromJson(op.data));
      case 'update_task':
        await _firebaseSource.updateTask(TaskModel.fromJson(op.data));
      case 'delete_task':
        await _firebaseSource.deleteTask(op.taskId, teamId: op.teamId);
      case 'create_team':
        return _firebaseSource.createTeam(TeamModel.fromJson(op.data));
      case 'update_team':
        await _firebaseSource.updateTeam(TeamModel.fromJson(op.data));
      case 'update_profile':
        await _firebaseSource.updateUser(UserModel.fromJson(op.data));
      default:
        // Team membership changes queued by old builds can't be replayed.
        throw FormatException('Cannot replay ${op.name}');
    }
    return null;
  }

  /// This account's queued changes, oldest first. Changes made by another
  /// account stay queued until that account signs in again. Entries from
  /// before ownership was recorded count as the current user's.
  List<(String, Map<String, dynamic>)> _ownEntries([bool failed = false]) {
    final uid = _currentUserId();
    if (uid == null) return const [];
    final box = failed ? _hive.failedSyncBox : _hive.syncBox;
    final keys = box.keys.map((k) => '$k').toList()..sort();
    return [
      for (final key in keys)
        if (box.get(key) case final Map raw
            when raw['ownerId'] == null || raw['ownerId'] == uid)
          (key, deepCastMap(raw)),
    ];
  }

  /// Applies this account's queued task changes on top of [tasks], so lists
  /// loaded from the server still show edits that haven't been uploaded.
  List<TaskModel> overlayPendingTasks(
    List<TaskModel> tasks, {
    bool Function(TaskModel task)? where,
  }) {
    final byId = {for (final task in tasks) task.id: task};
    for (final (_, stored) in _ownEntries()) {
      try {
        final op = SyncOperation.fromStored(stored);
        switch (op.name) {
          case 'create_task' || 'update_task':
            final task = TaskModel.fromJson(op.data);
            if (where == null || where(task)) byId[task.id] = task;
          case 'delete_task':
            byId.remove(op.taskId);
        }
      } catch (e) {
        Logger.sync('Unreadable queued change', error: e);
      }
    }
    return byId.values.toList();
  }

  int get pendingCount => _ownEntries().length;

  /// Teams created on this device that haven't reached the server yet.
  Set<String> get pendingTeamIds => {
    for (final (_, stored) in _ownEntries())
      if (stored case {
        'operation': 'create_team',
        'data': {'id': final String id},
      })
        id,
  };

  /// Changes the server refused, oldest first.
  List<FailedSync> get failedChanges => [
    for (final (key, stored) in _ownEntries(true))
      FailedSync(key: key, operation: _tryParse(stored)),
  ];

  SyncOperation? _tryParse(Map<String, dynamic> stored) {
    try {
      return SyncOperation.fromStored(stored);
    } on FormatException {
      return null;
    }
  }

  /// Queues every refused change again, in its original order.
  Future<void> retryFailed() async {
    for (final (key, stored) in _ownEntries(true)) {
      await _hive.syncBox.put(key, stored);
      await _hive.failedSyncBox.delete(key);
    }
    _hasUnseenChanges = true;
    _retryCount = 0;
    await syncPendingChanges();
  }

  Future<void> discardFailed() async {
    for (final (key, _) in _ownEntries(true)) {
      await _hive.failedSyncBox.delete(key);
    }
    _refreshState();
  }

  /// When the queue was last fully uploaded.
  String? getLastSyncTimestamp() =>
      _hive.getSetting<String>('lastSyncTimestamp');

  void _refreshState() {
    if (_ownEntries(true).isNotEmpty) {
      _setState(SyncState.error);
    } else if (_ownEntries().isNotEmpty) {
      _setState(SyncState.pending);
    } else {
      _setState(SyncState.synced);
    }
  }

  void _setState(SyncState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  Future<void> dispose() async {
    _retryTimer?.cancel();
    await _connectivitySubscription?.cancel();
    await _states.close();
  }
}
