import 'package:equatable/equatable.dart';

import '../../../core/error/app_error_code.dart';
import '../../../data/models/task_model.dart';

/// Every state carries the current [tasks], so screens keep showing them
/// while something loads or after something fails.
sealed class TaskState extends Equatable {
  const TaskState({this.tasks = const []});

  final List<TaskModel> tasks;

  @override
  List<Object?> get props => [tasks];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading({super.tasks});
}

class TasksLoaded extends TaskState {
  const TasksLoaded({required super.tasks});
}

class TaskCreated extends TaskState {
  const TaskCreated({required this.task, super.tasks});

  final TaskModel task;

  @override
  List<Object?> get props => [task, tasks];
}

class TaskUpdated extends TaskState {
  const TaskUpdated({required this.task, super.tasks});

  final TaskModel task;

  @override
  List<Object?> get props => [task, tasks];
}

class TaskDeleted extends TaskState {
  const TaskDeleted({required this.taskId, super.tasks});

  final String taskId;

  @override
  List<Object?> get props => [taskId, tasks];
}

class TaskError extends TaskState {
  const TaskError(this.code, {super.tasks});

  final AppErrorCode code;

  @override
  List<Object?> get props => [code, tasks];
}
