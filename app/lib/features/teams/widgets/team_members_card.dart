import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/enums/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/team_model.dart';
import '../../../data/models/user_model.dart';
import '../bloc/team_bloc.dart';
import '../bloc/team_state.dart';
import 'section_card.dart';
import 'team_member_tile.dart';

/// The team's members. The leader also gets actions for each of them.
class TeamMembersCard extends StatelessWidget {
  const TeamMembersCard({
    super.key,
    required this.team,
    required this.isLeader,
    required this.onOpenTask,
    required this.onChangeProfession,
    required this.onRemove,
    required this.onMakeLeader,
  });

  final TeamModel team;
  final bool isLeader;
  final ValueChanged<TaskModel> onOpenTask;
  final ValueChanged<UserModel> onChangeProfession;
  final ValueChanged<UserModel> onRemove;
  final ValueChanged<UserModel> onMakeLeader;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard(
      icon: Icons.people,
      title: l.teamMembers,
      child: BlocBuilder<TeamBloc, TeamState>(
        builder: (context, state) {
          final members = state.membersOf(team.id);
          if (members.isEmpty) {
            return switch (state) {
              TeamError(:final code) => SectionPlaceholder.text(
                l.errorMessage(code),
                color: AppColors.error,
              ),
              TeamMembersLoaded() => SectionPlaceholder.text(l.noMembersFound),
              _ => const SectionPlaceholder.loading(),
            };
          }
          return Column(
            children: [
              if (isLeader)
                _TransferHint(
                  hasCandidate: members.any(
                    (m) =>
                        !team.isLeader(m.id) &&
                        m.userRole == UserRole.teamLeader,
                  ),
                ),
              for (final member in members)
                TeamMemberTile(
                  key: ValueKey(member.id),
                  member: member,
                  leadsTeam: team.isLeader(member.id),
                  onOpenTask: onOpenTask,
                  actions: !isLeader || team.isLeader(member.id)
                      ? null
                      : TeamMemberActions(
                          member: member,
                          onChangeProfession: () => onChangeProfession(member),
                          onRemove: () => onRemove(member),
                          onMakeLeader: () => onMakeLeader(member),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Tells the leader how leadership can be transferred.
class _TransferHint extends StatelessWidget {
  const _TransferHint({required this.hasCandidate});

  final bool hasCandidate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.swap_horiz, size: 16, color: primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasCandidate
                  ? l.transferLeadershipDiscoverHintEligible
                  : l.transferLeadershipNoEligibleExplanation,
              style: theme.textTheme.bodySmall?.copyWith(color: primary),
            ),
          ),
        ],
      ),
    );
  }
}
