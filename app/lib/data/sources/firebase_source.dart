import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/enums/user_role.dart';
import '../../core/error/exceptions.dart';
import '../../core/utils/logger.dart';
import '../models/user_model.dart';
import '../models/team_model.dart';
import '../models/task_model.dart';

/// The only class that talks to Firestore and Firebase Auth.
///
/// Writes run as transactions even when they read nothing: a transaction
/// fails when the server can't be reached, while a plain write waits in the
/// SDK's own offline queue and would be applied again after SyncService
/// replays it.
///
/// Methods throw the raw Firebase error, or an [AppException] with a code
/// when the reason is known here. Repositories add the user-facing code.
class FirebaseSource {
  FirebaseSource({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const _writeTimeout = Duration(seconds: 15);

  /// Firestore allows 500 writes per commit; this leaves room for the final
  /// team and user writes that share a commit with tasks.
  static const _maxWritesPerCommit = 450;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _teams =>
      _firestore.collection('teams');
  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');
  CollectionReference<Map<String, dynamic>> get _teamCodes =>
      _firestore.collection('teamCodes');

  Future<T> _transact<T>(Future<T> Function(Transaction tx) body) =>
      _firestore.runTransaction(body, timeout: _writeTimeout);

  /// Runs [writes] in as few commits as possible, in order. The last commit
  /// also runs [last], so it takes effect only once everything else has.
  Future<void> _writeInChunks(
    List<void Function(Transaction tx)> writes, {
    required Future<void> Function(Transaction tx) last,
  }) async {
    var rest = writes;
    while (rest.length > _maxWritesPerCommit) {
      final chunk = rest.sublist(0, _maxWritesPerCommit);
      rest = rest.sublist(_maxWritesPerCommit);
      await _transact((tx) async {
        for (final write in chunk) {
          write(tx);
        }
      });
    }
    await _transact((tx) async {
      // `last` runs first because it may read, and reads must come before
      // writes. The commit is atomic either way.
      await last(tx);
      for (final write in rest) {
        write(tx);
      }
    });
  }

  // ---------- users ----------

  Future<void> createUser(UserModel user) =>
      _transact((tx) async => tx.set(_users.doc(user.id), user.toFirestore()));

  Future<UserModel> getUser(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) {
      throw const DatabaseException(message: 'User not found');
    }
    return UserModel.fromFirestore(doc);
  }

  /// The user's profile, or null if they have an account but no profile yet
  /// (sign-up was interrupted before role selection).
  Future<UserModel?> findUser(String userId) async {
    final doc = await _users.doc(userId).get();
    return doc.exists ? UserModel.fromFirestore(doc) : null;
  }

  /// Saves the user's profile, creating it during onboarding.
  Future<void> updateUser(UserModel user) => _transact(
    (tx) async => tx.set(
      _users.doc(user.id),
      user.toFirestoreProfile(),
      SetOptions(merge: true),
    ),
  );

  // ---------- teams ----------

  /// Generates a random 6-character invite code (A-Z, 0-9).
  static String generateTeamCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Resolves an invite code to a team ID, or null if the code doesn't exist.
  /// Team documents are only readable by members, so joining goes through
  /// this lookup.
  Future<String?> lookupTeamIdByCode(String teamCode) async {
    final doc = await _teamCodes.doc(teamCode).get();
    final teamId = doc.data()?['teamId'];
    return teamId is String && teamId.isNotEmpty ? teamId : null;
  }

  /// Creates [team], reserves its invite code (security rules require both in
  /// one commit) and makes it the leader's current team. If the code was taken
  /// meanwhile, which can happen for a team created offline, picks a new one.
  /// Returns the team as stored.
  Future<TeamModel> createTeam(TeamModel team) async {
    var code = team.teamCode;
    for (var attempt = 0; ; attempt++) {
      final owner = await lookupTeamIdByCode(code);
      if (owner == null) break;
      // An earlier attempt went through but its response was lost.
      if (owner == team.id) return getTeam(team.id);
      if (attempt >= 5) {
        throw const DatabaseException(code: AppErrorCode.createTeamFailed);
      }
      code = generateTeamCode();
    }
    final stored = team.copyWith(teamCode: code);
    await _transact((tx) async {
      tx.set(_teams.doc(stored.id), stored.toFirestore());
      tx.set(_teamCodes.doc(code), {
        'teamId': stored.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(_users.doc(stored.leaderId), {
        'teamId': stored.id,
        'teamIds': FieldValue.arrayUnion([stored.id]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return stored;
  }

  Future<TeamModel> getTeam(String teamId) async {
    final doc = await _teams.doc(teamId).get();
    if (!doc.exists) {
      throw const DatabaseException(code: AppErrorCode.teamNotFound);
    }
    return TeamModel.fromFirestore(doc);
  }

  /// Creates the /teamCodes entry for a team that predates the teamCodes
  /// collection. Only the team's leader is allowed to do this. Best effort.
  Future<void> ensureTeamCodeIndexed(TeamModel team) async {
    if (team.teamCode.isEmpty || !team.isActive) return;
    final ref = _teamCodes.doc(team.teamCode);
    try {
      if ((await ref.get()).exists) return;
      await _transact(
        (tx) async => tx.set(ref, {
          'teamId': team.id,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    } catch (e) {
      Logger.firebase('Could not backfill team code for ${team.id}', error: e);
    }
  }

  /// Active teams the user leads or is a member of.
  Future<List<TeamModel>> getUserTeams(String userId) async {
    final active = _teams.where('isActive', isEqualTo: true);
    final results = await Future.wait([
      active.where('memberIds', arrayContains: userId).get(),
      active.where('leaderId', isEqualTo: userId).get(),
    ]);
    final byId = {
      for (final result in results)
        for (final doc in result.docs) doc.id: TeamModel.fromFirestore(doc),
    };
    return byId.values.toList();
  }

  /// Every active team, newest first (admins only). Sorted here because
  /// ordering in the query would need a composite index.
  Future<List<TeamModel>> getAllTeams() async {
    final snapshot = await _teams.where('isActive', isEqualTo: true).get();
    return snapshot.docs.map(TeamModel.fromFirestore).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Saves the fields a leader edits directly. memberIds, taskIds, leaderId
  /// and teamCode have their own writes; saving them from a possibly stale
  /// cached model would drop members who joined meanwhile.
  Future<void> updateTeam(TeamModel team) => _transact(
    (tx) async => tx.update(_teams.doc(team.id), {
      'teamName': team.teamName,
      'description': team.description ?? FieldValue.delete(),
      'isActive': team.isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  /// Adds the user to a team. `joinCode` is how security rules check that the
  /// user knows the invite code, since they can't read the team yet.
  Future<void> joinTeam({
    required String teamId,
    required String teamCode,
    required String userId,
  }) => _transact((tx) async {
    tx.update(_users.doc(userId), {
      'teamId': teamId,
      'teamIds': FieldValue.arrayUnion([teamId]),
      'joinCode': teamCode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    tx.update(_teams.doc(teamId), {
      'memberIds': FieldValue.arrayUnion([userId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  /// Removes the user from the team and unassigns their tasks in it.
  Future<void> leaveTeam({required String teamId, required String userId}) =>
      _detachMember(
        teamId: teamId,
        memberId: userId,
        check: (team) {
          if (team.leaderId == userId) {
            throw const TeamException(code: AppErrorCode.leaderCannotLeave);
          }
        },
      );

  /// Same as [leaveTeam], done by the team's leader to someone else.
  Future<void> removeMember({
    required String teamId,
    required String memberId,
    required String leaderId,
  }) => _detachMember(
    teamId: teamId,
    memberId: memberId,
    removedByLeader: true,
    check: (team) {
      if (team.leaderId != leaderId) {
        throw const TeamException(code: AppErrorCode.leaderOnly);
      }
      if (team.leaderId == memberId) {
        throw const TeamException(code: AppErrorCode.cannotRemoveLeader);
      }
    },
  );

  Future<void> _detachMember({
    required String teamId,
    required String memberId,
    required void Function(TeamModel team) check,
    bool removedByLeader = false,
  }) async {
    // Transactions can't run queries, so find the tasks first.
    final assigned = await _tasks
        .where('teamId', isEqualTo: teamId)
        .where('assignedTo', isEqualTo: memberId)
        .get();

    await _writeInChunks(
      [
        for (final task in assigned.docs)
          (tx) => tx.update(task.reference, {
            'assignedTo': FieldValue.delete(),
            'updatedAt': FieldValue.serverTimestamp(),
          }),
      ],
      last: (tx) async {
        final teamDoc = await tx.get(_teams.doc(teamId));
        if (!teamDoc.exists) {
          throw const TeamException(code: AppErrorCode.teamNotFound);
        }
        final team = TeamModel.fromFirestore(teamDoc);
        check(team);
        if (!team.memberIds.contains(memberId)) {
          throw const TeamException(code: AppErrorCode.notTeamMember);
        }
        final userDoc = await tx.get(_users.doc(memberId));
        tx.update(teamDoc.reference, {
          'memberIds': FieldValue.arrayRemove([memberId]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (userDoc.exists) {
          tx.update(
            userDoc.reference,
            _leaveTeamFields(
              UserModel.fromFirestore(userDoc),
              teamId,
              removedByLeader: removedByLeader,
            ),
          );
        }
      },
    );
  }

  /// Takes [teamId] out of a user's profile. A user who leaves by themselves
  /// falls back to another of their teams; a leader may only clear `teamId`,
  /// and names the team in `removedFromTeam` so rules can check they lead it.
  static Map<String, Object?> _leaveTeamFields(
    UserModel user,
    String teamId, {
    required bool removedByLeader,
  }) {
    final others = user.teamIds.where((id) => id != teamId);
    return {
      if (user.teamId == teamId)
        'teamId': removedByLeader || others.isEmpty
            ? FieldValue.delete()
            : others.last,
      'teamIds': FieldValue.arrayRemove([teamId]),
      if (removedByLeader) 'removedFromTeam': teamId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Deletes the team with its tasks, and releases its invite code.
  Future<void> deleteTeam(TeamModel team) async {
    // Members first, while the team still exists for rules to check who leads
    // it. One write each, so an account that no longer exists doesn't block
    // the rest.
    await Future.wait(
      {team.leaderId, ...team.memberIds}.map((memberId) async {
        try {
          await _transact((tx) async {
            final doc = await tx.get(_users.doc(memberId));
            if (!doc.exists) return;
            tx.update(
              doc.reference,
              _leaveTeamFields(
                UserModel.fromFirestore(doc),
                team.id,
                removedByLeader: memberId != _auth.currentUser?.uid,
              ),
            );
          });
        } catch (e) {
          Logger.firebase('Could not detach $memberId from team', error: e);
        }
      }),
    );
    final ownsCode =
        team.teamCode.isNotEmpty &&
        await lookupTeamIdByCode(team.teamCode) == team.id;
    final tasks = await _tasks.where('teamId', isEqualTo: team.id).get();
    // The team goes last: rules let its leader delete the tasks only while it
    // exists, and a failure part way can be tried again.
    await _writeInChunks(
      [for (final task in tasks.docs) (tx) => tx.delete(task.reference)],
      last: (tx) async {
        tx.delete(_teams.doc(team.id));
        if (ownsCode) tx.delete(_teamCodes.doc(team.teamCode));
      },
    );
  }

  /// Hands the team to another member, who must have a Team Leader account.
  Future<TeamModel> transferLeadership({
    required String teamId,
    required String currentLeaderId,
    required String newLeaderId,
  }) => _transact((tx) async {
    final teamDoc = await tx.get(_teams.doc(teamId));
    if (!teamDoc.exists) {
      throw const TeamException(code: AppErrorCode.teamNotFound);
    }
    final team = TeamModel.fromFirestore(teamDoc);
    if (team.leaderId != currentLeaderId) {
      throw const TeamException(code: AppErrorCode.leaderOnly);
    }
    if (newLeaderId == currentLeaderId ||
        !team.memberIds.contains(newLeaderId)) {
      throw const TeamException(code: AppErrorCode.newLeaderNotEligible);
    }
    final newLeader = await tx.get(_users.doc(newLeaderId));
    if (!newLeader.exists ||
        UserModel.fromFirestore(newLeader).userRole != UserRole.teamLeader) {
      throw const TeamException(code: AppErrorCode.newLeaderNotEligible);
    }
    tx.update(teamDoc.reference, {
      'leaderId': newLeaderId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return team.copyWith(leaderId: newLeaderId, updatedAt: DateTime.now());
  });

  Future<void> changeMemberProfession({
    required String memberId,
    required String profession,
  }) => _transact(
    (tx) async => tx.update(_users.doc(memberId), {
      'role': profession,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  /// Profiles of the given users. Rules allow reading a teammate's document
  /// but can't check that for a whereIn query, so each is fetched on its own.
  /// Unreadable profiles are skipped; throws only if none could be read.
  Future<List<UserModel>> getUsers(List<String> userIds) async {
    Object? firstError;
    final users = await Future.wait(
      userIds.map((id) async {
        try {
          return await findUser(id);
        } catch (e) {
          firstError ??= e;
          Logger.firebase('Could not load member $id', error: e);
          return null;
        }
      }),
    );
    final found = users.nonNulls.toList();
    if (found.isEmpty && firstError != null) throw firstError!;
    return found;
  }

  /// Whether [userId] is the leader of at least one active team.
  Future<bool> userLeadsActiveTeam(String userId) async {
    final snapshot = await _teams.where('leaderId', isEqualTo: userId).get();
    // Documents without `isActive` are active (TeamModel defaults to true).
    return snapshot.docs.any((doc) => doc.data()['isActive'] != false);
  }

  // ---------- tasks ----------

  Future<void> createTask(TaskModel task) => _transact((tx) async {
    tx.set(_tasks.doc(task.id), task.toFirestore());
    tx.update(_teams.doc(task.teamId), {
      'taskIds': FieldValue.arrayUnion([task.id]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  Future<void> updateTask(TaskModel task) => _transact(
    (tx) async => tx.update(_tasks.doc(task.id), task.toFirestoreUpdate()),
  );

  Future<void> deleteTask(String taskId, {required String teamId}) => _transact(
    (tx) async {
      final teamDoc = teamId.isEmpty ? null : await tx.get(_teams.doc(teamId));
      tx.delete(_tasks.doc(taskId));
      // Rules freeze closed teams, and a deleted team has nothing to update.
      if (teamDoc != null &&
          teamDoc.exists &&
          teamDoc.data()?['isActive'] != false) {
        tx.update(teamDoc.reference, {
          'taskIds': FieldValue.arrayRemove([taskId]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    },
  );

  Future<TaskModel> getTask(String taskId) async {
    final doc = await _tasks.doc(taskId).get();
    if (!doc.exists) {
      throw const DatabaseException(code: AppErrorCode.taskNotFound);
    }
    return TaskModel.fromFirestore(doc);
  }

  Future<List<TaskModel>> getTasksByTeam(String teamId) async {
    final query = await _tasks
        .where('teamId', isEqualTo: teamId)
        .orderBy('createdAt', descending: true)
        .get();
    return query.docs.map(TaskModel.fromFirestore).toList();
  }

  /// The 1000 newest tasks across all teams (admins only).
  Future<List<TaskModel>> getAllTasks() async {
    final snapshot = await _tasks
        .orderBy('createdAt', descending: true)
        .limit(1000)
        .get();
    return snapshot.docs.map(TaskModel.fromFirestore).toList();
  }

  // ---------- authentication ----------

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => _guardAuth(
    AppErrorCode.signInFailed,
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) => _guardAuth(
    AppErrorCode.signUpFailed,
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  Future<void> signOut() =>
      _guardAuth(AppErrorCode.signOutFailed, _auth.signOut);

  Future<void> sendPasswordResetEmail(String email) => _guardAuth(
    AppErrorCode.passwordResetFailed,
    () => _auth.sendPasswordResetEmail(email: email),
  );

  /// Deletes a user account. Tasks they created or were assigned stay usable
  /// for their team but point at "deleted_user" instead; the profile, map
  /// snapshot, team memberships and sign-in are removed.
  ///
  /// [password] re-authenticates the user first. Firebase Auth refuses
  /// delete() unless the sign-in is fresh, and the app keeps sessions signed
  /// in for days. Doing it before touching data also means we never erase the
  /// profile and then fail to delete the sign-in.
  ///
  /// A leader of an active team must transfer or close it first, so it isn't
  /// orphaned.
  Future<void> deleteAccount(String userId, {required String password}) async {
    final authUser = _auth.currentUser;
    if (authUser == null || authUser.uid != userId) {
      throw const AuthException(code: AppErrorCode.notSignedIn);
    }
    final email = authUser.email;
    if (email == null || email.isEmpty) {
      throw const AuthException(code: AppErrorCode.accountHasNoEmail);
    }
    try {
      await authUser.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e) {
      final wrongPassword = const {
        'wrong-password',
        'invalid-credential',
        'INVALID_LOGIN_CREDENTIALS',
      }.contains(e.code);
      throw AuthException(
        code: wrongPassword
            ? AppErrorCode.wrongPassword
            : _authErrorCode(e.code, AppErrorCode.deleteAccountFailed),
        originalError: e,
      );
    }

    await _guardAuth(AppErrorCode.deleteAccountFailed, () async {
      if (await userLeadsActiveTeam(userId)) {
        throw const AuthException(code: AppErrorCode.leadsTeamCannotDelete);
      }
      await _eraseUserData(userId);
      await authUser.delete();
    });
  }

  Future<void> _eraseUserData(String userId) async {
    const marker = 'deleted_user';
    final (created, assigned, memberOf) = await (
      _tasks.where('createdBy', isEqualTo: userId).get(),
      _tasks.where('assignedTo', isEqualTo: userId).get(),
      _teams.where('memberIds', arrayContains: userId).get(),
    ).wait;

    // One update per task, so a task the user both created and was assigned
    // changes both fields at once. The rules' anonymization clause expects
    // that, and works even for teams the user has since left.
    final taskUpdates =
        <DocumentReference<Map<String, dynamic>>, Map<String, Object?>>{};
    for (final doc in created.docs) {
      (taskUpdates[doc.reference] ??= {})['createdBy'] = marker;
    }
    for (final doc in assigned.docs) {
      (taskUpdates[doc.reference] ??= {})['assignedTo'] = marker;
    }

    await _writeInChunks(
      [
        for (final MapEntry(key: ref, value: fields) in taskUpdates.entries)
          (tx) => tx.update(ref, fields),
        for (final team in memberOf.docs)
          // Closed teams this user led keep their history; rules don't let a
          // leader remove themselves.
          if (team.data()['leaderId'] != userId)
            (tx) => tx.update(team.reference, {
              'memberIds': FieldValue.arrayRemove([userId]),
              'updatedAt': FieldValue.serverTimestamp(),
            }),
      ],
      last: (tx) async {
        tx.delete(_firestore.collection('mapSnapshots').doc(userId));
        tx.delete(_users.doc(userId));
      },
    );
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Turns Firebase Auth errors into an [AuthException] with a code the UI can
  /// explain, using [fallback] when Firebase's reason has no wording.
  Future<T> _guardAuth<T>(
    AppErrorCode fallback,
    Future<T> Function() body,
  ) async {
    try {
      return await body();
    } on AuthException {
      rethrow;
    } catch (e) {
      Logger.firebase('Auth operation failed', error: e);
      final code = e is FirebaseAuthException
          ? _authErrorCode(e.code, fallback)
          : fallback;
      throw AuthException(code: code, originalError: e);
    }
  }

  static AppErrorCode _authErrorCode(String code, AppErrorCode fallback) =>
      switch (code) {
        'user-not-found' => AppErrorCode.emailNotRegistered,
        'wrong-password' => AppErrorCode.wrongPassword,
        // What Firebase returns for either of the above once email
        // enumeration protection is on.
        'invalid-credential' ||
        'INVALID_LOGIN_CREDENTIALS' => AppErrorCode.invalidCredentials,
        'invalid-email' => AppErrorCode.invalidEmail,
        'user-disabled' => AppErrorCode.userDisabled,
        'too-many-requests' => AppErrorCode.tooManyRequests,
        'operation-not-allowed' => AppErrorCode.signInNotAllowed,
        'email-already-in-use' => AppErrorCode.emailInUse,
        'weak-password' ||
        'password-does-not-meet-requirements' => AppErrorCode.weakPassword,
        'admin-restricted-operation' => AppErrorCode.signUpsDisabled,
        'network-request-failed' => AppErrorCode.network,
        'requires-recent-login' => AppErrorCode.recentLoginRequired,
        _ => fallback,
      };
}
