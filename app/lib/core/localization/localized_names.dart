import '../enums/task_category.dart';
import '../enums/task_priority.dart';
import '../enums/task_status.dart';
import '../enums/user_role.dart';
import '../error/app_error_code.dart';
import 'generated/app_localizations.dart';

/// Translated names for values that are stored in English.
extension LocalizedNames on AppLocalizations {
  String taskStatusName(TaskStatus status) => switch (status) {
    TaskStatus.pending => pending,
    TaskStatus.inProgress => inProgress,
    TaskStatus.completed => completed,
  };

  String taskPriorityName(TaskPriority priority) => switch (priority) {
    TaskPriority.low => low,
    TaskPriority.medium => medium,
    TaskPriority.high => high,
  };

  String taskCategoryName(TaskCategory category) => switch (category) {
    TaskCategory.medical => medical,
    TaskCategory.engineering => engineering,
    TaskCategory.carpentry => carpentry,
    TaskCategory.plumbing => plumbing,
    TaskCategory.construction => construction,
    TaskCategory.electrical => electrical,
    TaskCategory.supplies => supplies,
    TaskCategory.transportation => transportation,
    TaskCategory.other => other,
  };

  String userRoleName(UserRole role) => switch (role) {
    UserRole.admin => admin,
    UserRole.teamLeader => teamLeader,
    UserRole.teamMember => teamMember,
  };

  /// Professions are stored as free text. Unknown ones are shown as stored.
  String professionName(String value) => switch (value.trim().toLowerCase()) {
    'medical' => medical,
    'engineering' => engineering,
    'carpentry' => carpentry,
    'plumbing' => plumbing,
    'construction' => construction,
    'electrical' => electrical,
    'supplies' => supplies,
    'transportation' => transportation,
    'other' => other,
    _ => value,
  };

  String errorMessage(AppErrorCode code) => switch (code) {
    AppErrorCode.unknown => errorUnknown,
    AppErrorCode.offline => errorOffline,
    AppErrorCode.network => errorNetwork,
    AppErrorCode.permissionDenied => errorPermissionDenied,
    AppErrorCode.emailNotRegistered => errorEmailNotRegistered,
    AppErrorCode.wrongPassword => errorWrongPassword,
    AppErrorCode.invalidCredentials => errorInvalidCredentials,
    AppErrorCode.invalidEmail => errorInvalidEmail,
    AppErrorCode.userDisabled => errorUserDisabled,
    AppErrorCode.tooManyRequests => errorTooManyRequests,
    AppErrorCode.signInNotAllowed => errorSignInNotAllowed,
    AppErrorCode.emailInUse => errorEmailInUse,
    AppErrorCode.weakPassword => errorWeakPassword,
    AppErrorCode.signUpsDisabled => errorSignUpsDisabled,
    AppErrorCode.recentLoginRequired => errorRecentLoginRequired,
    AppErrorCode.notSignedIn => errorNotSignedIn,
    AppErrorCode.signInFailed => errorSignInFailed,
    AppErrorCode.signUpFailed => errorSignUpFailed,
    AppErrorCode.signOutFailed => errorSignOutFailed,
    AppErrorCode.passwordResetFailed => errorPasswordResetFailed,
    AppErrorCode.profileUpdateFailed => errorProfileUpdateFailed,
    AppErrorCode.roleChangeNotAllowed => errorRoleChangeNotAllowed,
    AppErrorCode.roleChangeFailed => errorRoleChangeFailed,
    AppErrorCode.leadsTeamCannotStepDown => errorLeadsTeamCannotStepDown,
    AppErrorCode.leadsTeamCannotDelete => errorLeadsTeamCannotDelete,
    AppErrorCode.accountHasNoEmail => errorAccountHasNoEmail,
    AppErrorCode.deleteAccountFailed => errorDeleteAccountFailed,
    AppErrorCode.teamNotFound => errorTeamNotFound,
    AppErrorCode.invalidTeamCode => errorInvalidTeamCode,
    AppErrorCode.alreadyTeamMember => errorAlreadyTeamMember,
    AppErrorCode.teamNotJoinable => errorTeamNotJoinable,
    AppErrorCode.joinTeamFailed => errorJoinTeamFailed,
    AppErrorCode.createTeamFailed => errorCreateTeamFailed,
    AppErrorCode.loadTeamsFailed => errorLoadTeamsFailed,
    AppErrorCode.updateTeamFailed => errorUpdateTeamFailed,
    AppErrorCode.leaveTeamFailed => errorLeaveTeamFailed,
    AppErrorCode.leaderCannotLeave => errorLeaderCannotLeave,
    AppErrorCode.notTeamMember => errorNotTeamMember,
    AppErrorCode.leaderOnly => errorLeaderOnly,
    AppErrorCode.leaderOrAdminOnly => errorLeaderOrAdminOnly,
    AppErrorCode.closeTeamFailed => errorCloseTeamFailed,
    AppErrorCode.deleteTeamFailed => errorDeleteTeamFailed,
    AppErrorCode.loadMembersFailed => errorLoadMembersFailed,
    AppErrorCode.cannotRemoveLeader => errorCannotRemoveLeader,
    AppErrorCode.removeMemberFailed => errorRemoveMemberFailed,
    AppErrorCode.changeProfessionFailed => errorChangeProfessionFailed,
    AppErrorCode.newLeaderNotEligible => errorNewLeaderNotEligible,
    AppErrorCode.transferFailed => errorTransferFailed,
    AppErrorCode.taskTitleRequired => errorTaskTitleRequired,
    AppErrorCode.taskTeamRequired => errorTaskTeamRequired,
    AppErrorCode.taskCreateDenied => errorTaskCreateDenied,
    AppErrorCode.createTaskFailed => errorCreateTaskFailed,
    AppErrorCode.taskNotFound => errorTaskNotFound,
    AppErrorCode.loadTasksFailed => errorLoadTasksFailed,
    AppErrorCode.updateTaskFailed => errorUpdateTaskFailed,
    AppErrorCode.taskEditDenied => errorTaskEditDenied,
    AppErrorCode.statusChangeNotAllowed => errorStatusChangeNotAllowed,
    AppErrorCode.deleteTaskFailed => errorDeleteTaskFailed,
  };
}
