import 'package:firebase_auth/firebase_auth.dart';

import '../../core/enums/user_role.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failure_kind.dart';
import '../../core/services/network_checker.dart';
import '../../core/services/sync_operation.dart';
import '../../core/services/sync_service.dart';
import '../../core/utils/logger.dart';
import '../models/user_model.dart';
import '../sources/firebase_source.dart';
import '../sources/hive_source.dart';

/// A signed-in user. [hasProfile] is false when they have an account but
/// haven't picked a role yet, so no profile is stored.
typedef UserSession = ({UserModel user, bool hasProfile});

/// Sign-in, sign-up and the user's own profile.
class AuthRepository {
  AuthRepository({
    required FirebaseSource firebaseSource,
    required HiveSource hiveSource,
    required NetworkChecker networkChecker,
    required SyncService syncService,
    required Future<void> Function() clearLocalData,
  }) : _firebaseSource = firebaseSource,
       _hiveSource = hiveSource,
       _networkChecker = networkChecker,
       _syncService = syncService,
       _clearLocalData = clearLocalData;

  final FirebaseSource _firebaseSource;
  final HiveSource _hiveSource;
  final NetworkChecker _networkChecker;
  final SyncService _syncService;
  final Future<void> Function() _clearLocalData;

  /// Runs [body], turning raw errors into an [AuthException] with [code].
  Future<T> _guard<T>(AppErrorCode code, Future<T> Function() body) async {
    try {
      return await body();
    } on AppException catch (e) {
      if (e.code != null) rethrow;
      throw AuthException(code: code, originalError: e);
    } catch (e) {
      Logger.auth('Auth operation failed', error: e);
      throw AuthException(
        code: isTransientFailure(e) ? AppErrorCode.network : code,
        originalError: e,
      );
    }
  }

  Future<UserSession> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => _guard(AppErrorCode.signInFailed, () async {
    final credential = await _firebaseSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _loadSession(credential.user!);
  });

  Future<UserSession> _loadSession(User account) async {
    final profile = await _firebaseSource.findUser(account.uid);
    if (profile != null) {
      await _hiveSource.saveUser(profile);
      return (user: profile, hasProfile: true);
    }
    final now = DateTime.now();
    final email = account.email ?? '';
    final draft = UserModel(
      id: account.uid,
      name: account.displayName ?? email.split('@').first,
      email: email,
      userRole: UserRole.teamMember,
      role: '',
      createdAt: now,
      updatedAt: now,
    );
    return (user: draft, hasProfile: false);
  }

  /// Creates an account and its profile. If the profile can't be saved the
  /// account is removed again, so the user can retry with the same email.
  Future<UserModel> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required UserRole userRole,
    required String profession,
  }) => _guard(AppErrorCode.signUpFailed, () async {
    final credential = await _firebaseSource.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final account = credential.user!;
    final now = DateTime.now();
    final user = UserModel(
      id: account.uid,
      name: name,
      email: email,
      userRole: userRole,
      role: profession,
      createdAt: now,
      updatedAt: now,
    );
    try {
      await _firebaseSource.createUser(user);
    } catch (e) {
      try {
        await account.delete();
      } catch (deleteError) {
        Logger.auth('Could not roll back the account', error: deleteError);
      }
      rethrow;
    }
    await _hiveSource.saveUser(user);
    return user;
  });

  /// Saves the profile of a user who had an account but no profile.
  Future<UserModel> completeOnboarding(UserModel user) =>
      _guard(AppErrorCode.profileUpdateFailed, () async {
        await _firebaseSource.createUser(user);
        await _hiveSource.saveUser(user);
        return user;
      });

  /// Signs out and removes this account's data from the device, including
  /// changes that haven't been uploaded (the UI warns about those first).
  Future<void> signOut() => _guard(AppErrorCode.signOutFailed, () async {
    await _firebaseSource.signOut();
    await _tryClearLocalData();
  });

  Future<void> sendPasswordResetEmail(String email) => _guard(
    AppErrorCode.passwordResetFailed,
    () => _firebaseSource.sendPasswordResetEmail(email),
  );

  /// The signed-in user, or null if nobody is signed in or their profile is
  /// neither reachable nor cached.
  Future<UserSession?> getCurrentSession() async {
    final account = _firebaseSource.currentUser;
    if (account == null) return null;
    if (await _networkChecker.isConnected()) {
      try {
        return await _loadSession(account);
      } catch (e) {
        Logger.auth('Could not load profile, using the cache', error: e);
      }
    }
    final cached = await _hiveSource.getUser(account.uid);
    return cached == null ? null : (user: cached, hasProfile: true);
  }

  /// The cached profile. Team operations update it when membership changes.
  Future<UserModel?> getCachedUser(String userId) =>
      _hiveSource.getUser(userId);

  Future<UserModel> updateUserProfile(UserModel user) =>
      _guard(AppErrorCode.profileUpdateFailed, () async {
        final updated = user.copyWith(updatedAt: DateTime.now());
        await _syncService.submit(SyncOperation.updateProfile(updated));
        await _hiveSource.saveUser(updated);
        return updated;
      });

  /// Switches [user] between team member and team leader.
  ///
  /// Needs a connection, because the role decides what the user may do. A
  /// leader of an active team can't step down until they transfer it, so a
  /// team is never left without a leader.
  Future<UserModel> changeUserRole(UserModel user, UserRole newRole) =>
      _guard(AppErrorCode.roleChangeFailed, () async {
        if (user.userRole == newRole) return user;
        if (newRole == UserRole.admin || user.userRole == UserRole.admin) {
          throw const AuthException(code: AppErrorCode.roleChangeNotAllowed);
        }
        if (!await _networkChecker.isConnected()) {
          throw const AuthException(code: AppErrorCode.offline);
        }
        if (newRole == UserRole.teamMember &&
            await _firebaseSource.userLeadsActiveTeam(user.id)) {
          throw const AuthException(code: AppErrorCode.leadsTeamCannotStepDown);
        }
        final updated = user.copyWith(
          userRole: newRole,
          updatedAt: DateTime.now(),
        );
        await _firebaseSource.updateUser(updated);
        await _hiveSource.saveUser(updated);
        return updated;
      });

  /// Permanently deletes the signed-in account; see
  /// [FirebaseSource.deleteAccount].
  Future<void> deleteAccount({required String password}) =>
      _guard(AppErrorCode.deleteAccountFailed, () async {
        final account = _firebaseSource.currentUser;
        if (account == null) {
          throw const AuthException(code: AppErrorCode.notSignedIn);
        }
        if (!await _networkChecker.isConnected()) {
          throw const AuthException(code: AppErrorCode.offline);
        }
        await _firebaseSource.deleteAccount(account.uid, password: password);
        await _tryClearLocalData();
      });

  /// A cache failure must not make a completed sign-out look failed.
  Future<void> _tryClearLocalData() async {
    try {
      await _clearLocalData();
    } catch (e) {
      Logger.auth('Failed to clear local data', error: e);
    }
  }
}
