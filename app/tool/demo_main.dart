// Runs the app against an in-memory backend, so nothing reaches Firebase:
//
//   flutter run -d chrome -t tool/demo_main.dart
//
// Sign in as leader@demo.test, member@demo.test, second@demo.test or
// admin@demo.test with any password of six or more characters. Data resets on
// reload. Creating a task with "refuse" in its title shows how a change the
// server rejects is handled. Maps still come from Mapbox.
import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kapok_app/app/kapok_app.dart';
import 'package:kapok_app/core/enums/task_category.dart';
import 'package:kapok_app/core/enums/task_priority.dart';
import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/error/exceptions.dart';
import 'package:kapok_app/core/services/hive_service.dart';
import 'package:kapok_app/core/services/sync_service.dart';
import 'package:kapok_app/data/models/task_model.dart';
import 'package:kapok_app/data/models/team_model.dart';
import 'package:kapok_app/data/models/user_model.dart';
import 'package:kapok_app/data/sources/firebase_source.dart';
import 'package:kapok_app/injection_container.dart';

class _User implements User {
  _User(this.uid, this.email);
  @override
  final String uid;
  @override
  final String? email;
  @override
  String? get displayName => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Credential implements UserCredential {
  _Credential(this.user);
  @override
  final User? user;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final _now = DateTime.now();
UserModel _u(String id, String name, UserRole r, String p, List<String> t) =>
    UserModel(
      id: id,
      name: name,
      email: '$id@demo.test',
      userRole: r,
      role: p,
      teamId: t.lastOrNull,
      teamIds: t,
      createdAt: _now,
      updatedAt: _now,
    );
TaskModel _t(
  String id,
  String title,
  TaskPriority p,
  TaskStatus s,
  double lat,
  double lon, {
  String? to,
  String team = 'A',
}) => TaskModel(
  id: id,
  title: title,
  description: 'Details for $title',
  createdBy: 'leader',
  assignedTo: to,
  teamId: team,
  geoLocation: GeoPoint(lat, lon),
  status: s,
  priority: p,
  category: TaskCategory.medical,
  address: '1 Main St',
  createdAt: _now,
  updatedAt: _now,
);

class DemoBackend implements FirebaseSource {
  final users = {
    for (final u in [
      _u('leader', 'Lena Leader', UserRole.teamLeader, 'Medical', ['A']),
      _u('member', 'Miguel Member', UserRole.teamMember, 'Plumbing', [
        'A',
        'B',
      ]),
      _u('second', 'Sam Second', UserRole.teamLeader, 'Electrical', ['A']),
      _u('admin', 'Ada Admin', UserRole.admin, 'Other', []),
    ])
      u.id: u,
  };
  final teams = {
    'A': TeamModel(
      id: 'A',
      teamName: 'Alpha',
      leaderId: 'leader',
      teamCode: 'AAAAAA',
      memberIds: ['leader', 'member', 'second'],
      description: 'First responders',
      createdAt: _now,
      updatedAt: _now,
    ),
    'B': TeamModel(
      id: 'B',
      teamName: 'Bravo',
      leaderId: 'other',
      teamCode: 'BBBBBB',
      memberIds: ['other', 'member'],
      createdAt: _now,
      updatedAt: _now,
    ),
  };
  final tasks = {
    for (final t in [
      _t(
        'task-0000001',
        'Clear road',
        TaskPriority.high,
        TaskStatus.pending,
        42.3745,
        -72.5190,
        to: 'member',
      ),
      _t(
        'task-0000002',
        'Deliver water',
        TaskPriority.medium,
        TaskStatus.inProgress,
        42.3760,
        -72.5240,
        to: 'leader',
      ),
      _t(
        'task-0000003',
        'Check shelter',
        TaskPriority.low,
        TaskStatus.completed,
        42.3700,
        -72.5170,
      ),
    ])
      t.id: t,
  };
  User? _current;
  int _ids = 0;
  Future<void> _lag() => Future.delayed(const Duration(milliseconds: 300));

  @override
  User? get currentUser => _current;
  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _lag();
    final id = email.split('@').first;
    if (!users.containsKey(id)) {
      throw const AuthException(code: AppErrorCode.invalidCredentials);
    }
    return _Credential(_current = _User(id, email));
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _lag();
    return _Credential(_current = _User('new${_ids++}', email));
  }

  @override
  Future<void> signOut() async {
    await _lag();
    _current = null;
  }

  @override
  Future<UserModel?> findUser(String id) async => users[id];
  @override
  Future<UserModel> getUser(String id) async => users[id]!;
  @override
  Future<void> createUser(UserModel u) async => users[u.id] = u;
  @override
  Future<void> updateUser(UserModel u) async {
    await _lag();
    users[u.id] = u;
  }

  @override
  Future<List<UserModel>> getUsers(List<String> ids) async =>
      ids.map((i) => users[i]).nonNulls.toList();
  @override
  Future<bool> userLeadsActiveTeam(String id) async =>
      teams.values.any((t) => t.leaderId == id && t.isActive);
  @override
  Future<List<TeamModel>> getUserTeams(String id) async => teams.values
      .where(
        (t) => t.isActive && (t.memberIds.contains(id) || t.leaderId == id),
      )
      .toList();
  @override
  Future<List<TeamModel>> getAllTeams() async =>
      teams.values.where((t) => t.isActive).toList();
  @override
  Future<void> ensureTeamCodeIndexed(TeamModel t) async {}
  @override
  Future<TeamModel> getTeam(String id) async =>
      teams[id] ??
      (throw const DatabaseException(code: AppErrorCode.teamNotFound));
  @override
  Future<String?> lookupTeamIdByCode(String c) async =>
      teams.values.where((t) => t.teamCode == c).firstOrNull?.id;
  @override
  Future<TeamModel> createTeam(TeamModel t) async {
    await _lag();
    return teams[t.id] = t;
  }

  @override
  Future<void> updateTeam(TeamModel t) async {
    await _lag();
    teams[t.id] = t;
  }

  @override
  Future<void> joinTeam({
    required String teamId,
    required String teamCode,
    required String userId,
  }) async => teams[teamId] = teams[teamId]!.copyWith(
    memberIds: [...teams[teamId]!.memberIds, userId],
  );
  @override
  Future<void> leaveTeam({required String teamId, required String userId}) =>
      _detach(teamId, userId);
  @override
  Future<void> removeMember({
    required String teamId,
    required String memberId,
    required String leaderId,
  }) => _detach(teamId, memberId);
  Future<void> _detach(String teamId, String id) async {
    await _lag();
    teams[teamId] = teams[teamId]!.copyWith(
      memberIds: teams[teamId]!.memberIds.where((m) => m != id).toList(),
    );
    for (final t in tasks.values.toList()) {
      if (t.assignedTo == id && t.teamId == teamId) {
        tasks[t.id] = t.copyWith(assignedTo: null);
      }
    }
  }

  @override
  Future<void> deleteTeam(TeamModel t) async {
    await _lag();
    teams.remove(t.id);
    tasks.removeWhere((_, task) => task.teamId == t.id);
  }

  @override
  Future<TeamModel> transferLeadership({
    required String teamId,
    required String currentLeaderId,
    required String newLeaderId,
  }) async => teams[teamId] = teams[teamId]!.copyWith(leaderId: newLeaderId);
  @override
  Future<void> changeMemberProfession({
    required String memberId,
    required String profession,
  }) async => users[memberId] = users[memberId]!.copyWith(role: profession);
  @override
  Future<void> createTask(TaskModel t) async {
    await _lag();
    if (t.title.contains('refuse')) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    tasks[t.id] = t;
  }

  @override
  Future<void> updateTask(TaskModel t) async {
    await _lag();
    tasks[t.id] = t;
  }

  @override
  Future<void> deleteTask(String id, {required String teamId}) async {
    await _lag();
    tasks.remove(id);
  }

  @override
  Future<TaskModel> getTask(String id) async => tasks[id]!;
  @override
  Future<List<TaskModel>> getTasksByTeam(String id) async =>
      tasks.values.where((t) => t.teamId == id).toList();
  @override
  Future<List<TaskModel>> getAllTasks() async => tasks.values.toList();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  initializeDependencies();
  sl
    ..unregister<FirebaseSource>()
    ..registerSingleton<FirebaseSource>(DemoBackend());
  await sl<HiveService>().initialize();
  await sl<SyncService>().initialize();
  runApp(const KapokApp());
}
