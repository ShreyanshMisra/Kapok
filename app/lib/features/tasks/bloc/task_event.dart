import 'package:equatable/equatable.dart';

import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class CreateTaskRequested extends TaskEvent {
  const CreateTaskRequested({
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.teamId,
    required this.latitude,
    required this.longitude,
    required this.createdBy,
    this.assignedTo,
    this.address,
  });

  final String title;
  final String description;
  final TaskPriority priority;
  final TaskCategory category;
  final String teamId;
  final double latitude;
  final double longitude;
  final String createdBy;
  final String? assignedTo;
  final String? address;

  @override
  List<Object?> get props => [
    title,
    description,
    priority,
    category,
    teamId,
    latitude,
    longitude,
    createdBy,
    assignedTo,
    address,
  ];
}

/// Refreshes one team's tasks and leaves other teams' tasks in place.
class LoadTasksByTeamRequested extends TaskEvent {
  const LoadTasksByTeamRequested({required this.teamId});

  final String teamId;

  @override
  List<Object> get props => [teamId];
}

/// Loads the tasks of all given teams, or every task if [userId] is an admin.
class LoadTasksForUserTeamsRequested extends TaskEvent {
  const LoadTasksForUserTeamsRequested({required this.teamIds, this.userId});

  final List<String> teamIds;
  final String? userId;

  @override
  List<Object?> get props => [teamIds, userId];
}

/// Saves the edit form. [assignedTo] null means unassigned.
class EditTaskRequested extends TaskEvent {
  const EditTaskRequested({
    required this.taskId,
    required this.userId,
    required this.userRole,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.category,
    required this.assignedTo,
  });

  final String taskId;
  final String userId;
  final String userRole;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskCategory category;
  final String? assignedTo;

  @override
  List<Object?> get props => [
    taskId,
    userId,
    userRole,
    title,
    description,
    priority,
    status,
    category,
    assignedTo,
  ];
}

class StatusChangeRequested extends TaskEvent {
  const StatusChangeRequested({
    required this.taskId,
    required this.newStatus,
    required this.userId,
    required this.userRole,
  });

  final String taskId;
  final TaskStatus newStatus;
  final String userId;
  final String userRole;

  @override
  List<Object> get props => [taskId, newStatus, userId, userRole];
}

class DeleteTaskRequested extends TaskEvent {
  const DeleteTaskRequested({required this.taskId});

  final String taskId;

  @override
  List<Object> get props => [taskId];
}

/// Clears everything when the user signs out.
class TaskReset extends TaskEvent {
  const TaskReset();
}
