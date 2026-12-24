import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/error_message.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/team_model.dart';
import '../../../data/repositories/team_repository.dart';
import 'team_event.dart';
import 'team_state.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({required TeamRepository teamRepository})
    : _teamRepository = teamRepository,
      super(const TeamInitial()) {
    on<CreateTeamRequested>(_onCreate);
    on<JoinTeamRequested>(_onJoin);
    on<LeaveTeamRequested>(_onLeave);
    on<LoadUserTeams>(_onLoadUserTeams);
    on<UpdateTeamRequested>(_onUpdate);
    on<CloseTeamRequested>(_onClose);
    on<DeleteTeamRequested>(_onDelete);
    on<LoadTeamMembers>(_onLoadMembers);
    on<RemoveMemberRequested>(_onRemoveMember);
    on<ChangeMemberRoleRequested>(_onChangeProfession);
    on<TransferLeadershipRequested>(_onTransferLeadership);
    on<TeamReset>((event, emit) => emit(const TeamInitial()));
  }

  final TeamRepository _teamRepository;

  /// Shows loading, then the state [body] returns, or the error it throws.
  Future<void> _run(
    Emitter<TeamState> emit,
    Future<TeamState> Function() body,
  ) async {
    emit(TeamLoading(teams: state.teams, members: state.members));
    try {
      emit(await body());
    } catch (e) {
      Logger.team('Team request failed', error: e);
      emit(
        TeamError(errorCodeFor(e), teams: state.teams, members: state.members),
      );
    }
  }

  /// The current list with [team] added, or replaced where it already is.
  List<TeamModel> _withTeam(TeamModel team) {
    final teams = [...state.teams];
    final index = teams.indexWhere((t) => t.id == team.id);
    if (index < 0) return [team, ...teams];
    teams[index] = team;
    return teams;
  }

  TeamRemoved _removed(String teamId, TeamRemovalReason reason) => TeamRemoved(
    teamId: teamId,
    reason: reason,
    teams: state.teams.where((t) => t.id != teamId).toList(),
  );

  Future<void> _onCreate(CreateTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        final team = await _teamRepository.createTeam(
          teamName: event.name,
          leaderId: event.leaderId,
          description: event.description,
        );
        return TeamCreated(
          team: team,
          teams: _withTeam(team),
          members: state.members,
        );
      });

  Future<void> _onJoin(JoinTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        final team = await _teamRepository.joinTeam(
          teamCode: event.teamCode,
          userId: event.userId,
        );
        return TeamJoined(
          team: team,
          teams: _withTeam(team),
          members: state.members,
        );
      });

  Future<void> _onLeave(LeaveTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        await _teamRepository.leaveTeam(
          teamId: event.teamId,
          userId: event.userId,
        );
        return _removed(event.teamId, TeamRemovalReason.left);
      });

  Future<void> _onLoadUserTeams(LoadUserTeams event, Emitter<TeamState> emit) =>
      _run(
        emit,
        () async => TeamLoaded(
          teams: await _teamRepository.getUserTeams(event.userId),
          members: state.members,
        ),
      );

  Future<void> _onUpdate(UpdateTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        final current = await _teamRepository.getTeam(event.teamId);
        final team = await _teamRepository.updateTeam(
          current.copyWith(
            teamName: event.name,
            description: event.description,
          ),
        );
        return TeamUpdated(
          team: team,
          teams: _withTeam(team),
          members: state.members,
        );
      });

  Future<void> _onClose(CloseTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        await _teamRepository.closeTeam(
          teamId: event.teamId,
          userId: event.userId,
        );
        return _removed(event.teamId, TeamRemovalReason.closed);
      });

  Future<void> _onDelete(DeleteTeamRequested event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        await _teamRepository.deleteTeam(
          teamId: event.teamId,
          userId: event.userId,
        );
        return _removed(event.teamId, TeamRemovalReason.deleted);
      });

  Future<void> _onLoadMembers(LoadTeamMembers event, Emitter<TeamState> emit) =>
      _run(emit, () async {
        final members = await _teamRepository.getTeamMembers(event.teamId);
        return TeamMembersLoaded(teams: state.teams, members: members);
      });

  Future<void> _onRemoveMember(
    RemoveMemberRequested event,
    Emitter<TeamState> emit,
  ) => _run(emit, () async {
    await _teamRepository.removeMember(
      teamId: event.teamId,
      memberId: event.memberId,
      leaderId: event.leaderId,
    );
    return MemberRemoved(
      teamId: event.teamId,
      memberId: event.memberId,
      teams: [
        for (final team in state.teams)
          if (team.id == event.teamId)
            team.copyWith(
              memberIds: team.memberIds
                  .where((id) => id != event.memberId)
                  .toList(),
            )
          else
            team,
      ],
      members: state.members.where((m) => m.id != event.memberId).toList(),
    );
  });

  Future<void> _onChangeProfession(
    ChangeMemberRoleRequested event,
    Emitter<TeamState> emit,
  ) => _run(emit, () async {
    await _teamRepository.changeMemberRole(
      teamId: event.teamId,
      memberId: event.memberId,
      leaderId: event.leaderId,
      newRole: event.newRole,
    );
    return MemberProfessionChanged(
      memberId: event.memberId,
      profession: event.newRole,
      teams: state.teams,
      members: [
        for (final member in state.members)
          if (member.id == event.memberId)
            member.copyWith(role: event.newRole)
          else
            member,
      ],
    );
  });

  Future<void> _onTransferLeadership(
    TransferLeadershipRequested event,
    Emitter<TeamState> emit,
  ) => _run(emit, () async {
    final team = await _teamRepository.transferLeadership(
      teamId: event.teamId,
      currentLeaderId: event.currentLeaderId,
      newLeaderId: event.newLeaderId,
    );
    return LeadershipTransferred(
      team: team,
      teams: _withTeam(team),
      members: state.members,
    );
  });
}
