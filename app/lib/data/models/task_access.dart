import '../../core/enums/task_status.dart';
import '../../core/enums/user_role.dart';
import 'task_model.dart';
import 'team_model.dart';

/// What a user may do with a task, matching the Firestore rules.
///
/// A Team Leader account has extra powers only in the teams it leads. In other
/// teams it counts as a member.
class TaskAccess {
  const TaskAccess({
    required this.task,
    required this.userId,
    required this.userRole,
    required this.team,
  });

  final TaskModel task;
  final String userId;
  final UserRole userRole;

  /// The task's team, or null if it isn't loaded. Then the account type
  /// decides, and the server has the last word.
  final TeamModel? team;

  /// Admins, and the leader of the task's team.
  bool get isManager =>
      userRole == UserRole.admin ||
      (team?.isLeader(userId) ?? userRole == UserRole.teamLeader);

  bool get canEdit => isManager || task.assignedTo == userId;

  bool get canDelete => isManager || task.createdBy == userId;

  /// Members can only move a task one step forward; managers can also skip
  /// steps and go back.
  bool allowsStep(TaskStatus status) =>
      isManager || status.index == task.status.index + 1;

  /// Whether to offer "Mark as Completed".
  bool get canComplete =>
      task.status != TaskStatus.completed &&
      canEdit &&
      allowsStep(TaskStatus.completed);
}
