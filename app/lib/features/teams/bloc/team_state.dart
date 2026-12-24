import 'package:equatable/equatable.dart';

import '../../../core/error/app_error_code.dart';
import '../../../data/models/team_model.dart';
import '../../../data/models/user_model.dart';

/// Every state carries the user's [teams] and the [members] of the team that
/// was opened last, so screens keep showing them while something loads or
/// after something fails.
sealed class TeamState extends Equatable {
  const TeamState({this.teams = const [], this.members = const []});

  final List<TeamModel> teams;
  final List<UserModel> members;

  /// The loaded [members] that are in team [teamId]. Until that team's members
  /// have loaded, [members] can still be another team's.
  List<UserModel> membersOf(String teamId) {
    final team = teams.where((t) => t.id == teamId).firstOrNull;
    if (team == null) return members;
    return members.where((m) => team.memberIds.contains(m.id)).toList();
  }

  @override
  List<Object?> get props => [teams, members];
}

class TeamInitial extends TeamState {
  const TeamInitial();
}

class TeamLoading extends TeamState {
  const TeamLoading({super.teams, super.members});
}

/// The user's teams were loaded.
class TeamLoaded extends TeamState {
  const TeamLoaded({required super.teams, super.members});
}

class TeamMembersLoaded extends TeamState {
  const TeamMembersLoaded({required super.teams, required super.members});
}

/// The server accepted a change to [team].
sealed class TeamChanged extends TeamState {
  const TeamChanged({required this.team, super.teams, super.members});

  final TeamModel team;

  @override
  List<Object?> get props => [team, teams, members];
}

class TeamCreated extends TeamChanged {
  const TeamCreated({required super.team, super.teams, super.members});
}

class TeamJoined extends TeamChanged {
  const TeamJoined({required super.team, super.teams, super.members});
}

class TeamUpdated extends TeamChanged {
  const TeamUpdated({required super.team, super.teams, super.members});
}

class LeadershipTransferred extends TeamChanged {
  const LeadershipTransferred({
    required super.team,
    super.teams,
    super.members,
  });
}

/// Why a team left the user's list.
enum TeamRemovalReason { left, closed, deleted }

class TeamRemoved extends TeamState {
  const TeamRemoved({
    required this.teamId,
    required this.reason,
    super.teams,
    super.members,
  });

  final String teamId;
  final TeamRemovalReason reason;

  @override
  List<Object?> get props => [teamId, reason, teams, members];
}

class MemberRemoved extends TeamState {
  const MemberRemoved({
    required this.teamId,
    required this.memberId,
    super.teams,
    super.members,
  });

  final String teamId;
  final String memberId;

  @override
  List<Object?> get props => [teamId, memberId, teams, members];
}

class MemberProfessionChanged extends TeamState {
  const MemberProfessionChanged({
    required this.memberId,
    required this.profession,
    super.teams,
    super.members,
  });

  final String memberId;
  final String profession;

  @override
  List<Object?> get props => [memberId, profession, teams, members];
}

class TeamError extends TeamState {
  const TeamError(this.code, {super.teams, super.members});

  final AppErrorCode code;

  @override
  List<Object?> get props => [code, teams, members];
}
