import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/enums/task_status.dart';
import '../../../core/error/error_message.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({required TaskRepository taskRepository})
    : _taskRepository = taskRepository,
      super(const TaskInitial()) {
    on<CreateTaskRequested>(_onCreate);
    on<LoadTasksByTeamRequested>(_onLoadTeam);
    on<LoadTasksForUserTeamsRequested>(_onLoadUserTeams);
    on<EditTaskRequested>(_onEdit);
    on<StatusChangeRequested>(_onStatusChange);
    on<DeleteTaskRequested>(_onDelete);
    on<TaskReset>((event, emit) => emit(const TaskInitial()));
  }

  final TaskRepository _taskRepository;

  /// Shows loading, then the state [body] returns, or the error it throws.
  Future<void> _run(
    Emitter<TaskState> emit,
    Future<TaskState> Function() body,
  ) async {
    emit(TaskLoading(tasks: state.tasks));
    try {
      emit(await body());
    } catch (e) {
      Logger.task('Task request failed', error: e);
      emit(TaskError(errorCodeFor(e), tasks: state.tasks));
    }
  }

  /// The current list with [task] added, or replaced where it already is.
  List<TaskModel> _withTask(TaskModel task) {
    final tasks = [...state.tasks];
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) return [task, ...tasks];
    tasks[index] = task;
    return tasks;
  }

  Future<void> _onCreate(CreateTaskRequested event, Emitter<TaskState> emit) =>
      _run(emit, () async {
        final now = DateTime.now();
        final address = event.address?.trim() ?? '';
        final task = await _taskRepository.createTask(
          TaskModel(
            id: newDocumentId('task'),
            title: event.title,
            description: event.description.isEmpty ? null : event.description,
            createdBy: event.createdBy,
            assignedTo: event.assignedTo,
            teamId: event.teamId,
            geoLocation: GeoPoint(event.latitude, event.longitude),
            address: address.isEmpty ? null : address,
            status: TaskStatus.pending,
            priority: event.priority,
            category: event.category,
            createdAt: now,
            updatedAt: now,
          ),
        );
        return TaskCreated(task: task, tasks: _withTask(task));
      });

  Future<void> _onLoadTeam(
    LoadTasksByTeamRequested event,
    Emitter<TaskState> emit,
  ) => _run(emit, () async {
    final teamTasks = await _taskRepository.getTasksByTeam(event.teamId);
    return TasksLoaded(
      tasks: [
        ...state.tasks.where((t) => t.teamId != event.teamId),
        ...teamTasks,
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  });

  Future<void> _onLoadUserTeams(
    LoadTasksForUserTeamsRequested event,
    Emitter<TaskState> emit,
  ) => _run(
    emit,
    () async => TasksLoaded(
      tasks: await _taskRepository.getTasksForUserTeams(
        event.teamIds,
        userId: event.userId,
      ),
    ),
  );

  Future<void> _onEdit(EditTaskRequested event, Emitter<TaskState> emit) =>
      _run(emit, () async {
        final task = await _taskRepository.editTask(
          taskId: event.taskId,
          userId: event.userId,
          userRole: event.userRole,
          title: event.title,
          description: event.description,
          priority: event.priority,
          status: event.status,
          category: event.category,
          assignedTo: event.assignedTo,
        );
        return TaskUpdated(task: task, tasks: _withTask(task));
      });

  Future<void> _onStatusChange(
    StatusChangeRequested event,
    Emitter<TaskState> emit,
  ) => _run(emit, () async {
    final task = await _taskRepository.changeTaskStatus(
      taskId: event.taskId,
      newStatus: event.newStatus,
      userId: event.userId,
      userRole: event.userRole,
    );
    return TaskUpdated(task: task, tasks: _withTask(task));
  });

  Future<void> _onDelete(DeleteTaskRequested event, Emitter<TaskState> emit) =>
      _run(emit, () async {
        await _taskRepository.deleteTask(event.taskId);
        return TaskDeleted(
          taskId: event.taskId,
          tasks: state.tasks.where((t) => t.id != event.taskId).toList(),
        );
      });
}
