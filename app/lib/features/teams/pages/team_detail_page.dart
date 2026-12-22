import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/router.dart';
import '../../../core/enums/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/team_model.dart';
import '../../../data/models/user_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../tasks/bloc/task_bloc.dart';
import '../../tasks/bloc/task_event.dart';
import '../bloc/team_bloc.dart';
import '../bloc/team_event.dart';
import '../bloc/team_state.dart';
import '../widgets/team_dialogs.dart';
import '../widgets/team_info_card.dart';
import '../widgets/team_members_card.dart';
import '../widgets/team_tasks_card.dart';
import 'edit_team_page.dart';

/// A team's details, members and tasks, with the actions the user is allowed.
class TeamDetailPage extends StatefulWidget {
  const TeamDetailPage({super.key, required this.team});

  final TeamModel team;

  @override
  State<TeamDetailPage> createState() => _TeamDetailPageState();
}

class _TeamDetailPageState extends State<TeamDetailPage> {
  /// The latest version of the team.
  late TeamModel _team = widget.team;

  /// Set while a change made on this page is running, so that only its result
  /// is reported here.
  bool _isChanging = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    context.read<TeamBloc>().add(LoadTeamMembers(teamId: _team.id));
    context.read<TaskBloc>().add(LoadTasksByTeamRequested(teamId: _team.id));
  }

  UserModel? get _user => switch (context.read<AuthBloc>().state) {
    AuthAuthenticated(:final user) => user,
    _ => null,
  };

  void _change(TeamEvent Function(String userId) event) {
    final user = _user;
    if (user == null || !mounted) return;
    _isChanging = true;
    context.read<TeamBloc>().add(event(user.id));
  }

  void _onTeamState(BuildContext context, TeamState state) {
    final latest = state.teams.where((t) => t.id == _team.id).firstOrNull;
    if (latest != null && latest != _team) setState(() => _team = latest);

    if (!_isChanging) return;
    final l = AppLocalizations.of(context);
    final String? message;
    switch (state) {
      case TeamError(:final code):
        message = l.errorMessage(code);
      case LeadershipTransferred():
        message = l.transferLeadershipSuccess;
      case MemberRemoved(:final memberId):
        message = l.memberRemovedFromTeam(_nameOf(memberId));
        // Their tasks are unassigned now.
        context.read<TaskBloc>().add(
          LoadTasksByTeamRequested(teamId: _team.id),
        );
      case MemberProfessionChanged(:final memberId, :final profession):
        message = l.professionChangedTo(
          _nameOf(memberId),
          l.professionName(profession),
        );
      case TeamRemoved(:final reason):
        message = switch (reason) {
          TeamRemovalReason.left => l.youHaveLeftTeam(_team.teamName),
          TeamRemovalReason.deleted => l.teamDeletedSuccessfully,
          TeamRemovalReason.closed => null,
        };
        _reloadTeams(context);
        Navigator.of(context).pop();
      default:
        return;
    }
    _isChanging = false;
    if (message != null) showMessage(context, message);
  }

  /// Names of the members this page has acted on. A removed member is no
  /// longer in the state when the result arrives.
  final _names = <String, String>{};

  String _nameOf(String userId) => _names[userId] ?? '';

  /// Drops the tasks of a team that's gone from the list, map and badge.
  void _reloadTeams(BuildContext context) {
    final user = _user;
    if (user == null) return;
    context.read<TeamBloc>().add(LoadUserTeams(userId: user.id));
  }

  void _openTask(TaskModel task) {
    Navigator.of(context).pushNamed(
      AppRouter.taskDetail,
      arguments: {'task': task, 'currentUserId': _user?.id ?? ''},
    );
  }

  Future<void> _changeProfession(UserModel member) async {
    final profession = await pickProfession(context, member);
    if (profession == null || profession == member.role) return;
    _names[member.id] = member.name;
    _change(
      (userId) => ChangeMemberRoleRequested(
        teamId: _team.id,
        memberId: member.id,
        leaderId: userId,
        newRole: profession,
      ),
    );
  }

  Future<void> _removeMember(UserModel member) async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmTeamAction(
      context,
      title: l.removeMember,
      body:
          '${l.confirmRemoveMember}\n\n'
          '${l.memberWillBeRemovedFrom(member.name, _team.teamName)}',
      confirmLabel: l.remove,
    );
    if (!confirmed) return;
    _names[member.id] = member.name;
    _change(
      (userId) => RemoveMemberRequested(
        teamId: _team.id,
        memberId: member.id,
        leaderId: userId,
      ),
    );
  }

  Future<void> _transferLeadership(UserModel member) async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmTeamAction(
      context,
      title: l.transferLeadership,
      body: '${l.confirmTransferLeadership}\n\n${member.name}',
      confirmLabel: l.transferLeadership,
    );
    if (!confirmed) return;
    _change(
      (userId) => TransferLeadershipRequested(
        teamId: _team.id,
        currentLeaderId: userId,
        newLeaderId: member.id,
      ),
    );
  }

  Future<void> _pickNewLeader() async {
    final candidates = context
        .read<TeamBloc>()
        .state
        .membersOf(_team.id)
        .where(
          (m) => !_team.isLeader(m.id) && m.userRole == UserRole.teamLeader,
        )
        .toList();
    final member = await pickNewLeader(context, candidates);
    if (member != null && mounted) await _transferLeadership(member);
  }

  void _editTeam() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => EditTeamPage(team: _team)));
  }

  Future<void> _closeTeam() async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmTeamAction(
      context,
      title: l.closeTeam,
      body: l.confirmCloseTeam,
      confirmLabel: l.closeTeam,
    );
    if (!confirmed) return;
    _change((userId) => CloseTeamRequested(teamId: _team.id, userId: userId));
  }

  Future<void> _leaveTeam() async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmTeamAction(
      context,
      title: l.leaveTeam,
      body: l.leaveTeamConfirm(_team.teamName),
      confirmLabel: l.leaveTeam,
    );
    if (!confirmed) return;
    _change((userId) => LeaveTeamRequested(teamId: _team.id, userId: userId));
  }

  void _deleteTeam() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DeleteTeamDialog(
        onConfirmed: () => _change(
          (userId) => DeleteTeamRequested(teamId: _team.id, userId: userId),
        ),
      ),
    );
  }

  Widget _buildMenu(BuildContext context, bool isLeader) {
    final l = AppLocalizations.of(context);
    final isAdmin = _user?.userRole == UserRole.admin;
    PopupMenuItem<VoidCallback> item(
      String label,
      VoidCallback action, [
      IconData? icon,
    ]) => PopupMenuItem(
      value: action,
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    );

    return PopupMenuButton<VoidCallback>(
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        // Admins only delete from here, even teams they lead.
        if (isAdmin)
          item(l.deleteTeam, _deleteTeam)
        else if (isLeader) ...[
          item(l.editTeam, _editTeam),
          item(
            l.transferLeadership,
            () => unawaited(_pickNewLeader()),
            Icons.swap_horiz,
          ),
          item(l.closeTeam, () => unawaited(_closeTeam())),
          item(l.deleteTeam, _deleteTeam),
        ] else
          item(l.leaveTeam, () => unawaited(_leaveTeam()), Icons.exit_to_app),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLeader = _user != null && _team.isLeader(_user!.id);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(_team.teamName),
        centerTitle: true,
        elevation: 0,
        actions: [_buildMenu(context, isLeader), const KapokLogo()],
      ),
      body: BlocListener<TeamBloc, TeamState>(
        listener: _onTeamState,
        child: RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TeamInfoCard(team: _team),
              const SizedBox(height: 16),
              if (isLeader) ...[
                TeamCodeCard(teamCode: _team.teamCode),
                const SizedBox(height: 16),
              ],
              TeamMembersCard(
                team: _team,
                isLeader: isLeader,
                onOpenTask: _openTask,
                onChangeProfession: _changeProfession,
                onRemove: _removeMember,
                onMakeLeader: _transferLeadership,
              ),
              const SizedBox(height: 16),
              TeamTasksCard(teamId: _team.id, onOpenTask: _openTask),
            ],
          ),
        ),
      ),
    );
  }
}
