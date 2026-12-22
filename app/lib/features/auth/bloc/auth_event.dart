import 'package:equatable/equatable.dart';

import '../../../core/enums/user_role.dart';
import '../../../core/error/app_error_code.dart';

/// Receives null on success, or why the operation failed.
typedef AuthResultCallback = void Function(AppErrorCode? error);

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SignInRequested extends AuthEvent {
  const SignInRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object> get props => [email, password];
}

class SignUpRequested extends AuthEvent {
  const SignUpRequested({
    required this.email,
    required this.password,
    required this.name,
    required this.userRole,
    required this.profession,
  });

  final String email;
  final String password;
  final String name;
  final UserRole userRole;
  final String profession;

  @override
  List<Object> get props => [email, password, name, userRole, profession];
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested({this.onComplete});

  final AuthResultCallback? onComplete;
}

class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested({required this.email});

  final String email;

  @override
  List<Object> get props => [email];
}

/// Restores the session from the last launch.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// The user picked a role on the role selection page.
class RoleSelected extends AuthEvent {
  const RoleSelected(this.role, {this.onComplete});

  final UserRole role;
  final AuthResultCallback? onComplete;

  @override
  List<Object?> get props => [role];
}

/// The user created or joined a team. Picks up their new membership and ends
/// the new sign-up flow.
class TeamMembershipChanged extends AuthEvent {
  const TeamMembershipChanged();
}

/// Permanently deletes the account. [password] re-authenticates the user,
/// which Firebase requires before deleting a long-lived session.
class DeleteAccountRequested extends AuthEvent {
  const DeleteAccountRequested({required this.password, this.onComplete});

  final String password;
  final AuthResultCallback? onComplete;
}

/// Saves the Edit Profile form.
class ProfileUpdateRequested extends AuthEvent {
  const ProfileUpdateRequested({
    required this.name,
    required this.profession,
    this.onComplete,
  });

  final String name;
  final String profession;
  final AuthResultCallback? onComplete;

  @override
  List<Object?> get props => [name, profession];
}

/// Switches the user between team member and team leader.
class UserRoleChangeRequested extends AuthEvent {
  const UserRoleChangeRequested(this.newRole, {this.onComplete});

  final UserRole newRole;
  final AuthResultCallback? onComplete;

  @override
  List<Object?> get props => [newRole];
}
