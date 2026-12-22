import '../../core/enums/task_category.dart';
import '../../core/enums/task_priority.dart';
import '../../core/enums/task_status.dart';
import '../../core/enums/user_role.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failure_kind.dart';
import '../../core/services/network_checker.dart';
import '../../core/services/sync_operation.dart';
import '../../core/services/sync_service.dart';
import '../../core/utils/logger.dart';
import '../models/task_model.dart';
import '../sources/firebase_source.dart';
import '../sources/hive_source.dart';

/// Reads and changes tasks, online or offline.
///
/// Changes go through [SyncService.submit] and are cached only once the
/// server accepted or the queue stored them, so a refused change never
/// lingers locally as if it had worked.
class TaskRepository {
  TaskRepository({
    required FirebaseSource firebaseSource,
    required HiveSource hiveSource,
    required NetworkChecker networkChecker,
    required SyncService syncService,
  }) : _firebaseSource = firebaseSource,
       _hiveSource = hiveSource,
       _networkChecker = networkChecker,
       _syncService = syncService;

  final FirebaseSource _firebaseSource;
  final HiveSource _hiveSource;
  final NetworkChecker _networkChecker;
  final SyncService _syncService;

  /// Runs [body], turning raw errors into a [TaskException] with [code].
  Future<T> _guard<T>(
    AppErrorCode code,
    Future<T> Function() body, {
    AppErrorCode? denied,
  }) async {
    try {
      return await body();
    } on AppException catch (e) {
      if (e.code != null) rethrow;
      throw TaskException(code: code, originalError: e);
    } catch (e) {
      Logger.task('Task operation failed', error: e);
      throw TaskException(
        code: isPermissionDenied(e) ? denied ?? code : code,
        originalError: e,
      );
    }
  }

  Future<TaskModel> createTask(TaskModel task) async {
    if (task.title.trim().isEmpty) {
      throw const TaskException(code: AppErrorCode.taskTitleRequired);
    }
    if (task.teamId.isEmpty) {
      throw const TaskException(code: AppErrorCode.taskTeamRequired);
    }
    return _guard(
      AppErrorCode.createTaskFailed,
      denied: AppErrorCode.taskCreateDenied,
      () async {
        await _syncService.submit(SyncOperation.createTask(task));
        await _hiveSource.saveTask(task);
        await _updateCachedTeam(task.teamId, (ids) => {...ids, task.id});
        return task;
      },
    );
  }

  Future<void> _updateCachedTeam(
    String teamId,
    Set<String> Function(List<String> taskIds) change,
  ) async {
    final team = await _hiveSource.getTeam(teamId);
    if (team == null) return;
    await _hiveSource.saveTeam(
      team.copyWith(taskIds: change(team.taskIds).toList()),
    );
  }

  Future<TaskModel> getTask(String taskId) =>
      _guard(AppErrorCode.taskNotFound, () async {
        TaskModel? task;
        if (_syncService.pendingCount == 0 &&
            await _networkChecker.isConnected()) {
          try {
            task = await _firebaseSource.getTask(taskId);
            await _hiveSource.saveTask(task);
          } catch (e) {
            Logger.task('Could not load task, using the cache', error: e);
          }
        }
        task ??= await _hiveSource.getTask(taskId);
        if (task == null) {
          throw const TaskException(code: AppErrorCode.taskNotFound);
        }
        return task;
      });

  Future<List<TaskModel>> getTasksByTeam(String teamId) =>
      _guard(AppErrorCode.loadTasksFailed, () async {
        final tasks = await _loadTeamTasks(teamId);
        return _withPending(tasks, (task) => task.teamId == teamId);
      });

  /// Tasks of the given teams, or every task if [userId] is an admin.
  Future<List<TaskModel>> getTasksForUserTeams(
    List<String> teamIds, {
    String? userId,
  }) => _guard(AppErrorCode.loadTasksFailed, () async {
    if (userId != null) {
      final user = await _hiveSource.getUser(userId);
      if (user?.userRole == UserRole.admin) {
        return _withPending(await _loadAllTasks(), (_) => true);
      }
    }
    final perTeam = await Future.wait(teamIds.map(_loadTeamTasks));
    return _withPending(
      perTeam.expand((tasks) => tasks).toList(),
      (task) => teamIds.contains(task.teamId),
    );
  });

  List<TaskModel> _withPending(
    List<TaskModel> tasks,
    bool Function(TaskModel task) where,
  ) =>
      _syncService.overlayPendingTasks(tasks, where: where)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// One team's tasks from the server, or from the cache if that fails.
  Future<List<TaskModel>> _loadTeamTasks(String teamId) => _serverOrCache(
    server: () => _firebaseSource.getTasksByTeam(teamId),
    scope: (task) => task.teamId == teamId,
  );

  Future<List<TaskModel>> _loadAllTasks() =>
      _serverOrCache(server: _firebaseSource.getAllTasks, scope: (_) => true);

  Future<List<TaskModel>> _serverOrCache({
    required Future<List<TaskModel>> Function() server,
    required bool Function(TaskModel task) scope,
  }) async {
    if (await _networkChecker.isConnected()) {
      try {
        final tasks = await server();
        await _hiveSource.replaceTasks(tasks, scope: scope);
        return tasks;
      } catch (e) {
        Logger.task('Could not load tasks, using the cache', error: e);
      }
    }
    return (await _hiveSource.getTasks()).where(scope).toList();
  }

  Future<TaskModel> _saveChanges(TaskModel task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await _syncService.submit(SyncOperation.updateTask(updated));
    await _hiveSource.saveTask(updated);
    return updated;
  }

  Future<void> deleteTask(String taskId) =>
      _guard(AppErrorCode.deleteTaskFailed, () async {
        final task = await getTask(taskId);
        await _syncService.submit(
          SyncOperation.deleteTask(taskId: taskId, teamId: task.teamId),
        );
        await _hiveSource.deleteTask(taskId);
        await _updateCachedTeam(
          task.teamId,
          (ids) => ids.toSet()..remove(taskId),
        );
      });

  /// Team members can edit only tasks assigned to them; leaders and admins
  /// can edit any task.
  bool canEditTask(TaskModel task, String userId, {String? userRole}) =>
      _isLeaderOrAdmin(userRole) || task.assignedTo == userId;

  bool _isLeaderOrAdmin(String? userRole) =>
      userRole == UserRole.admin.value || userRole == UserRole.teamLeader.value;

  /// Saves the task edit form. [assignedTo] null means unassigned.
  Future<TaskModel> editTask({
    required String taskId,
    required String userId,
    required String userRole,
    required String title,
    required String description,
    required TaskPriority priority,
    required TaskStatus status,
    required TaskCategory category,
    required String? assignedTo,
  }) => _guard(
    AppErrorCode.updateTaskFailed,
    denied: AppErrorCode.taskEditDenied,
    () async {
      final current = await getTask(taskId);
      if (!canEditTask(current, userId, userRole: userRole)) {
        throw const TaskException(code: AppErrorCode.taskEditDenied);
      }
      final edited = current.copyWith(
        title: title,
        description: description.isEmpty ? null : description,
        priority: priority,
        category: category,
        assignedTo: assignedTo,
      );
      return _saveChanges(_withStatus(edited, status, userId, userRole));
    },
  );

  Future<TaskModel> changeTaskStatus({
    required String taskId,
    required TaskStatus newStatus,
    required String userId,
    required String userRole,
  }) => _guard(
    AppErrorCode.updateTaskFailed,
    denied: AppErrorCode.taskEditDenied,
    () async {
      final current = await getTask(taskId);
      if (current.status == newStatus) return current;
      return _saveChanges(_withStatus(current, newStatus, userId, userRole));
    },
  );

  /// Moves [task] to [status] and records it in the history. Team members can
  /// only go one step forward; leaders and admins can skip and reverse.
  TaskModel _withStatus(
    TaskModel task,
    TaskStatus status,
    String userId,
    String userRole,
  ) {
    if (task.status == status) return task;
    final oneStepForward = status.index == task.status.index + 1;
    if (!oneStepForward && !_isLeaderOrAdmin(userRole)) {
      throw const TaskException(code: AppErrorCode.statusChangeNotAllowed);
    }
    final now = DateTime.now();
    return task.copyWith(
      status: status,
      completedAt: status == TaskStatus.completed ? now : null,
      statusHistory: [
        ...task.statusHistory,
        {
          'status': status.value,
          'changedBy': userId,
          'changedAt': now.toIso8601String(),
          'previousStatus': task.status.value,
        },
      ],
    );
  }
}
