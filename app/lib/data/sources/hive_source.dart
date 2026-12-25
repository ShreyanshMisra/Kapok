import '../../core/services/hive_service.dart';
import '../../core/utils/json_map.dart';
import '../../core/utils/logger.dart';
import '../models/task_model.dart';
import '../models/team_model.dart';
import '../models/user_model.dart';

/// Typed access to the local cache.
class HiveSource {
  HiveSource({required HiveService hive}) : _hive = hive;

  final HiveService _hive;

  /// Parses cached rows, skipping (and logging) any that can't be read so one
  /// bad record doesn't hide the rest.
  List<T> _parse<T>(
    Iterable<dynamic> rows,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final parsed = <T>[];
    for (final row in rows) {
      try {
        parsed.add(fromJson(deepCastMap(row as Map)));
      } catch (e) {
        Logger.hive('Skipping unreadable cached $T', error: e);
      }
    }
    return parsed;
  }

  // Users
  Future<void> saveUser(UserModel user) =>
      _hive.storeUser(user.id, user.toJson());

  Future<UserModel?> getUser(String userId) async =>
      _parse([?_hive.getUser(userId)], UserModel.fromJson).firstOrNull;

  // Teams
  Future<void> saveTeam(TeamModel team) =>
      _hive.storeTeam(team.id, team.toJson());

  Future<TeamModel?> getTeam(String teamId) async =>
      _parse([?_hive.getTeam(teamId)], TeamModel.fromJson).firstOrNull;

  /// Every cached active team, whoever it belongs to.
  Future<List<TeamModel>> getAllTeams() async => _parse(
    _hive.teamsBox.values,
    TeamModel.fromJson,
  ).where((team) => team.isActive).toList();

  Future<List<TeamModel>> getUserTeams(String userId) async =>
      (await getAllTeams())
          .where((team) => team.isMember(userId) || team.isLeader(userId))
          .toList();

  /// Caches [teams] and drops cached teams matching [scope] that are no longer
  /// among them, with their tasks, so a team the user was removed from doesn't
  /// reappear offline.
  Future<void> replaceTeams(
    List<TeamModel> teams, {
    required bool Function(TeamModel team) scope,
  }) async {
    final current = {for (final team in teams) team.id};
    final stale = {
      for (final cached in _parse(_hive.teamsBox.values, TeamModel.fromJson))
        if (scope(cached) && !current.contains(cached.id)) cached.id,
    };
    if (stale.isNotEmpty) {
      await _hive.teamsBox.deleteAll(stale);
      await replaceTasks(
        const [],
        scope: (task) => stale.contains(task.teamId),
      );
    }
    await _hive.teamsBox.putAll({for (final t in teams) t.id: t.toJson()});
  }

  Future<void> deleteTeam(String teamId) => _hive.teamsBox.delete(teamId);

  // Tasks
  Future<void> saveTask(TaskModel task) =>
      _hive.storeTask(task.id, task.toJson());

  Future<TaskModel?> getTask(String taskId) async =>
      _parse([?_hive.getTask(taskId)], TaskModel.fromJson).firstOrNull;

  Future<List<TaskModel>> getTasks() async =>
      _parse(_hive.tasksBox.values, TaskModel.fromJson)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<List<TaskModel>> getTasksByTeam(String teamId) async =>
      (await getTasks()).where((task) => task.teamId == teamId).toList();

  Future<void> deleteTask(String taskId) => _hive.deleteTask(taskId);

  /// Caches [tasks] and drops cached tasks matching [scope] that are no longer
  /// among them, so tasks deleted by others don't reappear offline.
  Future<void> replaceTasks(
    List<TaskModel> tasks, {
    required bool Function(TaskModel task) scope,
  }) async {
    final current = {for (final task in tasks) task.id};
    final stale = [
      for (final cached in await getTasks())
        if (scope(cached) && !current.contains(cached.id)) cached.id,
    ];
    await _hive.tasksBox.deleteAll(stale);
    await _hive.tasksBox.putAll({for (final t in tasks) t.id: t.toJson()});
  }
}
