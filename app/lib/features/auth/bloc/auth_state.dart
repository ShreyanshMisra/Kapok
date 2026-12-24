import 'package:equatable/equatable.dart';

import '../../../core/error/app_error_code.dart';
import '../../../data/models/user_model.dart';

/// Authentication states.
///
/// Once signed in, the state stays [AuthAuthenticated] until sign-out or
/// account deletion succeeds. Failures of anything done while signed in are
/// reported to the event's `onComplete`, never through [AuthError], so a
/// failed profile edit can't send the user back to the login page.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

/// A sign-in, sign-up, password reset or session check is running.
class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.user,
    this.needsOnboarding = false,
    this.isNewSignup = false,
  });

  final UserModel user;

  /// The account has no profile yet, so the user must pick a role.
  final bool needsOnboarding;

  /// The user just signed up and should create or join a team next.
  final bool isNewSignup;

  @override
  List<Object> get props => [user, needsOnboarding, isNewSignup];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Signing in, signing up or resetting the password failed.
class AuthError extends AuthState {
  const AuthError(this.code);

  final AppErrorCode code;

  @override
  List<Object> get props => [code];
}

class PasswordResetSent extends AuthState {
  const PasswordResetSent({required this.email});

  final String email;

  @override
  List<Object> get props => [email];
}
