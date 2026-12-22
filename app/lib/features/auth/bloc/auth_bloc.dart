import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/app_error_code.dart';
import '../../../core/error/error_message.dart';
import '../../../core/utils/logger.dart';
import '../../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<PasswordResetRequested>(_onPasswordResetRequested);
    on<RoleSelected>(_onRoleSelected);
    on<TeamMembershipChanged>(_onTeamMembershipChanged);
    on<ProfileUpdateRequested>(_onProfileUpdateRequested);
    on<UserRoleChangeRequested>(_onUserRoleChangeRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<DeleteAccountRequested>(_onDeleteAccountRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _authRepository.getCurrentSession();
      emit(
        session == null
            ? const AuthUnauthenticated()
            : AuthAuthenticated(
                user: session.user,
                needsOnboarding: !session.hasProfile,
              ),
      );
    } catch (e) {
      Logger.auth('Session check failed', error: e);
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _authRepository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
      // Users without a team go straight in; they can create or join one from
      // the Teams tab.
      emit(
        AuthAuthenticated(
          user: session.user,
          needsOnboarding: !session.hasProfile,
        ),
      );
    } catch (e) {
      emit(AuthError(errorCodeFor(e, fallback: AppErrorCode.signInFailed)));
    }
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
        name: event.name,
        userRole: event.userRole,
        profession: event.profession,
      );
      emit(AuthAuthenticated(user: user, isNewSignup: true));
    } catch (e) {
      emit(AuthError(errorCodeFor(e, fallback: AppErrorCode.signUpFailed)));
    }
  }

  Future<void> _onPasswordResetRequested(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.sendPasswordResetEmail(event.email);
      emit(PasswordResetSent(email: event.email));
    } catch (e) {
      emit(
        AuthError(errorCodeFor(e, fallback: AppErrorCode.passwordResetFailed)),
      );
    }
  }

  /// Runs [action] for the signed-in user and emits the state it returns.
  /// Failures go to [onComplete] and leave the state as it was.
  Future<void> _whileSignedIn(
    Emitter<AuthState> emit,
    AuthResultCallback? onComplete,
    AppErrorCode fallback,
    Future<AuthState> Function(AuthAuthenticated current) action,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) {
      onComplete?.call(AppErrorCode.notSignedIn);
      return;
    }
    try {
      emit(await action(current));
      onComplete?.call(null);
    } catch (e) {
      Logger.auth('Account change failed', error: e);
      onComplete?.call(errorCodeFor(e, fallback: fallback));
    }
  }

  Future<void> _onRoleSelected(RoleSelected event, Emitter<AuthState> emit) =>
      _whileSignedIn(emit, event.onComplete, AppErrorCode.profileUpdateFailed, (
        current,
      ) async {
        final user = await _authRepository.completeOnboarding(
          current.user.copyWith(
            userRole: event.role,
            updatedAt: DateTime.now(),
          ),
        );
        return AuthAuthenticated(user: user, isNewSignup: true);
      });

  Future<void> _onTeamMembershipChanged(
    TeamMembershipChanged event,
    Emitter<AuthState> emit,
  ) => _whileSignedIn(emit, null, AppErrorCode.unknown, (current) async {
    final cached = await _authRepository.getCachedUser(current.user.id);
    return AuthAuthenticated(user: cached ?? current.user);
  });

  Future<void> _onProfileUpdateRequested(
    ProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) => _whileSignedIn(
    emit,
    event.onComplete,
    AppErrorCode.profileUpdateFailed,
    (current) async {
      final user = await _authRepository.updateUserProfile(
        current.user.copyWith(name: event.name, role: event.profession),
      );
      return AuthAuthenticated(
        user: user,
        needsOnboarding: current.needsOnboarding,
        isNewSignup: current.isNewSignup,
      );
    },
  );

  Future<void> _onUserRoleChangeRequested(
    UserRoleChangeRequested event,
    Emitter<AuthState> emit,
  ) => _whileSignedIn(
    emit,
    event.onComplete,
    AppErrorCode.roleChangeFailed,
    (current) async => AuthAuthenticated(
      user: await _authRepository.changeUserRole(current.user, event.newRole),
    ),
  );

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) => _whileSignedIn(emit, event.onComplete, AppErrorCode.signOutFailed, (
    _,
  ) async {
    await _authRepository.signOut();
    return const AuthUnauthenticated();
  });

  Future<void> _onDeleteAccountRequested(
    DeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) => _whileSignedIn(
    emit,
    event.onComplete,
    AppErrorCode.deleteAccountFailed,
    (_) async {
      await _authRepository.deleteAccount(password: event.password);
      return const AuthUnauthenticated();
    },
  );
}
