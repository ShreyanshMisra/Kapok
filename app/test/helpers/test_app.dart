import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/enums/task_priority.dart';
import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/services/hive_service.dart';
import 'package:kapok_app/core/services/network_checker.dart';
import 'package:kapok_app/core/services/sync_service.dart';
import 'package:kapok_app/data/models/task_model.dart';
import 'package:kapok_app/data/models/team_model.dart';
import 'package:kapok_app/data/models/user_model.dart';
import 'package:kapok_app/data/repositories/task_repository.dart';
import 'package:kapok_app/data/repositories/team_repository.dart';
import 'package:kapok_app/data/sources/firebase_source.dart';
import 'package:kapok_app/data/sources/hive_source.dart';

class MockFirebaseSource extends Mock implements FirebaseSource {}

class MockNetworkChecker extends Mock implements NetworkChecker {}

final day = DateTime.utc(2026, 1, 1);

TaskModel makeTask(
  String id, {
  String teamId = 'team1',
  String createdBy = 'member',
  String? assignedTo,
  TaskStatus status = TaskStatus.pending,
}) => TaskModel(
  id: id,
  title: 'Task $id',
  createdBy: createdBy,
  assignedTo: assignedTo,
  teamId: teamId,
  geoLocation: const GeoPoint(42.39, -72.52),
  status: status,
  priority: TaskPriority.medium,
  createdAt: day,
  updatedAt: day,
);

TeamModel makeTeam({
  String id = 'team1',
  String leaderId = 'leader',
  List<String> memberIds = const ['leader', 'member'],
}) => TeamModel(
  id: id,
  teamName: 'Alpha',
  leaderId: leaderId,
  teamCode: 'ALPHA1',
  memberIds: memberIds,
  createdAt: day,
  updatedAt: day,
);

UserModel makeUser(
  String id, {
  UserRole userRole = UserRole.teamMember,
  List<String> teamIds = const [],
}) => UserModel(
  id: id,
  name: 'User $id',
  email: '$id@example.com',
  userRole: userRole,
  role: 'Other',
  teamId: teamIds.lastOrNull,
  teamIds: teamIds,
  createdAt: day,
  updatedAt: day,
);

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// The app's data layer on a temporary on-disk Hive, with a mocked server.
class TestApp {
  TestApp._(this._dir);

  static Future<TestApp> start() async {
    registerFallbackValue(makeTask('fallback'));
    registerFallbackValue(makeTeam());
    registerFallbackValue(makeUser('fallback'));
    final app = TestApp._(await Directory.systemTemp.createTemp('kapok_test'));
    when(
      () => app.network.isConnected(fresh: any(named: 'fresh')),
    ).thenAnswer((_) async => app.online);
    when(() => app.network.isConnected()).thenAnswer((_) async => app.online);
    when(
      () => app.network.onConnectivityChanged,
    ).thenAnswer((_) => const Stream.empty());
    await app._open();
    return app;
  }

  final Directory _dir;
  final firebase = MockFirebaseSource();
  final network = MockNetworkChecker();
  final reportedErrors = <Object>[];

  bool online = true;
  String? userId = 'member';

  late HiveService hive;
  late HiveSource cache;
  late SyncService sync;
  late TaskRepository tasks;
  late TeamRepository teams;

  Future<void> _open() async {
    Hive.init(_dir.path);
    hive = HiveService();
    await hive.openBoxes();
    cache = HiveSource(hive: hive);
    sync = SyncService(
      hive: hive,
      firebaseSource: firebase,
      networkChecker: network,
      currentUserId: () => userId,
      reportError: (error, _, _) => reportedErrors.add(error),
      retryDelays: const [],
    );
    tasks = TaskRepository(
      firebaseSource: firebase,
      hiveSource: cache,
      networkChecker: network,
      syncService: sync,
    );
    teams = TeamRepository(
      firebaseSource: firebase,
      hiveSource: cache,
      networkChecker: network,
      syncService: sync,
    );
  }

  /// Closes the boxes and reads them back from disk, like an app restart.
  Future<void> restart() async {
    await sync.dispose();
    await Hive.close();
    await _open();
  }

  Future<void> stop() async {
    await sync.dispose();
    await Hive.close();
    await _dir.delete(recursive: true);
  }
}
