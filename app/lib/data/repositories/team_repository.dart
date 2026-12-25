import 'dart:async';

import '../../core/enums/user_role.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failure_kind.dart';
import '../../core/services/network_checker.dart';
import '../../core/services/sync_operation.dart';
import '../../core/services/sync_service.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/logger.dart';
import '../models/team_model.dart';
import '../models/user_model.dart';
import '../sources/firebase_source.dart';
import '../sources/hive_source.dart';

/// Reads and changes teams.
///
/// Creating and editing a team works offline through [SyncService]. Changing
/// who is in a team or who leads it needs a connection, because the server
/// has to check it against the team's current state.
class TeamRepository {
  TeamRepository({
    required FirebaseSource firebaseSource,
    required HiveSource hiveSource,
    required NetworkChecker networkChecker,
    required SyncService syncService,
  }) : _firebaseSource = firebaseSource,
       _hiveSource = hiveSource,
       _networkChecker = networkChecker,
       _syncService = syncService;

  final FirebaseSource _firebaseSource;
  final HiveSource _hiveSource;
  final NetworkChecker _networkChecker;
  final SyncService _syncService;

  /// Runs [body], turning raw errors into a [TeamException] with [code].
  Future<T> _guard<T>(
    AppErrorCode code,
    Future<T> Function() body, {
    AppErrorCode? denied,
    bool requiresConnection = false,
  }) async {
    try {
      if (requiresConnection && !await _networkChecker.isConnected()) {
        throw const TeamException(code: AppErrorCode.offline);
      }
      return await body();
    } on AppException catch (e) {
      if (e.code != null) rethrow;
      throw TeamException(code: code, originalError: e);
    } catch (e) {
      Logger.team('Team operation failed', error: e);
      throw TeamException(
        code: isTransientFailure(e)
            ? AppErrorCode.network
            : isPermissionDenied(e)
            ? denied ?? AppErrorCode.permissionDenied
            : code,
        originalError: e,
      );
    }
  }

  Future<TeamModel> createTeam({
    required String teamName,
    required String leaderId,
    String? description,
  }) => _guard(AppErrorCode.createTeamFailed, () async {
    final now = DateTime.now();
    final team = TeamModel(
      id: newDocumentId('team'),
      teamName: teamName,
      leaderId: leaderId,
      teamCode: FirebaseSource.generateTeamCode(),
      memberIds: [leaderId],
      description: description,
      createdAt: now,
      updatedAt: now,
    );
    final result = await _syncService.submit(SyncOperation.createTeam(team));
    // The server may have replaced the code if it was already taken.
    final stored = result is TeamModel ? result : team;
    await _hiveSource.saveTeam(stored);
    await _addTeamToCachedUser(leaderId, stored.id);
    return stored;
  });

  /// Joins the team with invite code [teamCode].
  Future<TeamModel> joinTeam({
    required String teamCode,
    required String userId,
  }) => _guard(
    AppErrorCode.joinTeamFailed,
    denied: AppErrorCode.teamNotJoinable,
    requiresConnection: true,
    () async {
      final code = teamCode.trim().toUpperCase();
      final teamId = await _firebaseSource.lookupTeamIdByCode(code);
      if (teamId == null) {
        throw const TeamException(code: AppErrorCode.invalidTeamCode);
      }
      if (await _isAlreadyInTeam(teamId, userId)) {
        throw const TeamException(code: AppErrorCode.alreadyTeamMember);
      }
      await _firebaseSource.joinTeam(
        teamId: teamId,
        teamCode: code,
        userId: userId,
      );
      final team = await _firebaseSource.getTeam(teamId);
      await _hiveSource.saveTeam(team);
      await _addTeamToCachedUser(userId, teamId);
      return team;
    },
  );

  Future<bool> _isAlreadyInTeam(String teamId, String userId) async {
    try {
      final team = await _firebaseSource.getTeam(teamId);
      return team.isMember(userId) || team.isLeader(userId);
    } catch (_) {
      // Only members can read a team, so this is expected for a new member.
      return false;
    }
  }

  Future<void> leaveTeam({required String teamId, required String userId}) =>
      _guard(AppErrorCode.leaveTeamFailed, requiresConnection: true, () async {
        await _firebaseSource.leaveTeam(teamId: teamId, userId: userId);
        // The team is no longer readable, so drop it instead of refreshing.
        await _forgetTeam(teamId);
        await _removeTeamFromCachedUser(userId, teamId);
      });

  /// Active teams the user belongs to, or all active teams for an admin.
  Future<List<TeamModel>> getUserTeams(String userId) =>
      _guard(AppErrorCode.loadTeamsFailed, () async {
        final user = await _hiveSource.getUser(userId);
        final isAdmin = user?.userRole == UserRole.admin;

        if (await _networkChecker.isConnected()) {
          try {
            final teams = isAdmin
                ? await _firebaseSource.getAllTeams()
                : await _firebaseSource.getUserTeams(userId);
            final pending = _syncService.pendingTeamIds;
            await _hiveSource.replaceTeams(
              teams,
              scope: (team) =>
                  !pending.contains(team.id) &&
                  (isAdmin || team.isMember(userId) || team.isLeader(userId)),
            );
            // Teams created before /teamCodes existed can't be joined until
            // their code is indexed; only the leader may do that.
            for (final team in teams.where((t) => t.isLeader(userId))) {
              unawaited(_firebaseSource.ensureTeamCodeIndexed(team));
            }
            return _syncService.pendingCount == 0
                ? teams
                : _withPendingTeams(teams, userId);
          } catch (e) {
            Logger.team('Could not load teams, using the cache', error: e);
          }
        }
        return isAdmin
            ? _hiveSource.getAllTeams()
            : _hiveSource.getUserTeams(userId);
      });

  /// Adds teams created on this device that haven't been uploaded yet.
  Future<List<TeamModel>> _withPendingTeams(
    List<TeamModel> teams,
    String userId,
  ) async {
    final pending = _syncService.pendingTeamIds;
    final known = {for (final team in teams) team.id};
    final cached = await _hiveSource.getUserTeams(userId);
    return [
      ...teams,
      ...cached.where((t) => pending.contains(t.id) && !known.contains(t.id)),
    ];
  }

  Future<TeamModel> getTeam(String teamId) =>
      _guard(AppErrorCode.teamNotFound, () async {
        if (await _networkChecker.isConnected()) {
          try {
            final team = await _firebaseSource.getTeam(teamId);
            await _hiveSource.saveTeam(team);
            return team;
          } catch (e) {
            // A team created offline isn't on the server yet.
            if (!isTransientFailure(e) &&
                !_syncService.pendingTeamIds.contains(teamId)) {
              rethrow;
            }
          }
        }
        final cached = await _hiveSource.getTeam(teamId);
        if (cached == null) {
          throw const TeamException(code: AppErrorCode.teamNotFound);
        }
        return cached;
      });

  Future<List<UserModel>> getTeamMembers(String teamId) => _guard(
    AppErrorCode.loadMembersFailed,
    () async {
      final team = await getTeam(teamId);
      if (await _networkChecker.isConnected()) {
        try {
          final members = await _firebaseSource.getUsers(team.memberIds);
          for (final member in members) {
            await _hiveSource.saveUser(member);
          }
          return members;
        } catch (e) {
          if (!isTransientFailure(e)) rethrow;
        }
      }
      final cached = await Future.wait(team.memberIds.map(_hiveSource.getUser));
      return cached.nonNulls.toList();
    },
  );

  Future<TeamModel> updateTeam(TeamModel team) => _guard(
    AppErrorCode.updateTeamFailed,
    denied: AppErrorCode.leaderOnly,
    () async {
      final updated = team.copyWith(updatedAt: DateTime.now());
      await _syncService.submit(SyncOperation.updateTeam(updated));
      await _hiveSource.saveTeam(updated);
      return updated;
    },
  );

  /// Closes a team: it becomes read-only and leaves everyone's list.
  Future<void> closeTeam({required String teamId, required String userId}) =>
      _guard(AppErrorCode.closeTeamFailed, () async {
        final team = await getTeam(teamId);
        if (!team.isLeader(userId)) {
          throw const TeamException(code: AppErrorCode.leaderOnly);
        }
        await updateTeam(team.copyWith(isActive: false));
      });

  Future<void> deleteTeam({required String teamId, required String userId}) =>
      _guard(AppErrorCode.deleteTeamFailed, requiresConnection: true, () async {
        final team = await getTeam(teamId);
        final user = await _hiveSource.getUser(userId);
        if (!team.isLeader(userId) && user?.userRole != UserRole.admin) {
          throw const TeamException(code: AppErrorCode.leaderOrAdminOnly);
        }
        await _firebaseSource.deleteTeam(team);
        await _forgetTeam(teamId);
        for (final memberId in {team.leaderId, ...team.memberIds}) {
          await _removeTeamFromCachedUser(memberId, teamId);
        }
      });

  Future<void> removeMember({
    required String teamId,
    required String memberId,
    required String leaderId,
  }) => _guard(
    AppErrorCode.removeMemberFailed,
    requiresConnection: true,
    () async {
      await _firebaseSource.removeMember(
        teamId: teamId,
        memberId: memberId,
        leaderId: leaderId,
      );
      await _hiveSource.saveTeam(await _firebaseSource.getTeam(teamId));
      await _removeTeamFromCachedUser(memberId, teamId);
      for (final task in await _hiveSource.getTasksByTeam(teamId)) {
        if (task.assignedTo == memberId) {
          await _hiveSource.saveTask(task.copyWith(assignedTo: null));
        }
      }
    },
  );

  /// Hands the team to a member with a Team Leader account.
  Future<TeamModel> transferLeadership({
    required String teamId,
    required String currentLeaderId,
    required String newLeaderId,
  }) => _guard(AppErrorCode.transferFailed, requiresConnection: true, () async {
    final team = await _firebaseSource.transferLeadership(
      teamId: teamId,
      currentLeaderId: currentLeaderId,
      newLeaderId: newLeaderId,
    );
    await _hiveSource.saveTeam(team);
    return team;
  });

  /// Changes a member's profession (Medical, Engineering, …).
  Future<void> changeMemberRole({
    required String teamId,
    required String memberId,
    required String leaderId,
    required String newRole,
  }) => _guard(
    AppErrorCode.changeProfessionFailed,
    requiresConnection: true,
    () async {
      final team = await getTeam(teamId);
      if (!team.isLeader(leaderId)) {
        throw const TeamException(code: AppErrorCode.leaderOnly);
      }
      await _firebaseSource.changeMemberProfession(
        memberId: memberId,
        profession: newRole,
      );
      final member = await _hiveSource.getUser(memberId);
      if (member != null) {
        await _hiveSource.saveUser(member.copyWith(role: newRole));
      }
    },
  );

  /// The name of a user outside the loaded teams, or null if it's unknown.
  Future<String?> getUserName(String userId) async {
    try {
      return (await _firebaseSource.getUser(userId)).name;
    } catch (_) {
      return (await _hiveSource.getUser(userId))?.name;
    }
  }

  Future<void> _forgetTeam(String teamId) async {
    await _hiveSource.deleteTeam(teamId);
    await _hiveSource.replaceTasks(
      const [],
      scope: (task) => task.teamId == teamId,
    );
  }

  Future<void> _addTeamToCachedUser(String userId, String teamId) async {
    final user = await _hiveSource.getUser(userId);
    if (user == null) return;
    await _hiveSource.saveUser(
      user.copyWith(
        teamId: teamId,
        teamIds: {...user.teamIds, teamId}.toList(),
      ),
    );
  }

  Future<void> _removeTeamFromCachedUser(String userId, String teamId) async {
    final user = await _hiveSource.getUser(userId);
    if (user == null) return;
    final remaining = user.teamIds.where((id) => id != teamId).toList();
    await _hiveSource.saveUser(
      user.copyWith(
        teamId: user.teamId == teamId ? remaining.lastOrNull : user.teamId,
        teamIds: remaining,
      ),
    );
  }
}
