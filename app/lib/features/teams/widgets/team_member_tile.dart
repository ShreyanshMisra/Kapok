import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/enums/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/role_icons.dart';
import '../../../core/widgets/priority_stars.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/user_model.dart';
import '../../tasks/bloc/task_bloc.dart';

/// A member that expands to their details and assigned tasks.
class TeamMemberTile extends StatelessWidget {
  const TeamMemberTile({
    super.key,
    required this.member,
    required this.leadsTeam,
    required this.onOpenTask,
    this.actions,
  });

  final UserModel member;
  final bool leadsTeam;
  final ValueChanged<TaskModel> onOpenTask;

  /// Shown below the details, to the team's leader.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final tasks = context
        .watch<TaskBloc>()
        .state
        .tasks
        .where((task) => task.assignedTo == member.id)
        .toList();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: primary.withValues(alpha: 0.1),
          child: Icon(getRoleIcon(member.role), color: primary, size: 20),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                member.name,
                style: TextStyle(
                  fontWeight: leadsTeam ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l.professionName(member.role),
                style: TextStyle(
                  fontSize: 11,
                  color: primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        // Leading this team is not the same as the account's role, which is
        // listed in the details.
        subtitle: leadsTeam
            ? Text(
                l.leadsThisTeam,
                style: TextStyle(color: primary, fontSize: 12),
              )
            : null,
        trailing: leadsTeam
            ? Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        childrenPadding: const EdgeInsets.all(16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(Icons.person, l.role, l.userRoleName(member.userRole)),
          const SizedBox(height: 8),
          _InfoRow(Icons.work, l.profession, l.professionName(member.role)),
          const SizedBox(height: 8),
          _InfoRow(Icons.email, l.email, member.email),
          const SizedBox(height: 16),
          _AssignedTasks(tasks: tasks, onOpenTask: onOpenTask),
          if (actions case final actions?) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            actions,
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface;
    final muted = color.withValues(alpha: 0.6);
    return Row(
      children: [
        Icon(icon, size: 16, color: muted),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: muted,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _AssignedTasks extends StatelessWidget {
  const _AssignedTasks({required this.tasks, required this.onOpenTask});

  final List<TaskModel> tasks;
  final ValueChanged<TaskModel> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.assignment, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              l.assignedTasksCount('${tasks.length}'),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          Text(
            l.noAssignedTasks,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        for (final task in tasks)
          Card(
            margin: const EdgeInsets.only(bottom: 4),
            elevation: 0,
            color: theme.scaffoldBackgroundColor,
            child: ListTile(
              dense: true,
              leading: PriorityStars(priority: task.priority, size: 12),
              title: Text(
                '${l.taskCategoryName(task.category)}: ${task.title}',
                style: theme.textTheme.bodySmall,
              ),
              trailing: const Icon(Icons.chevron_right, size: 16),
              onTap: () => onOpenTask(task),
            ),
          ),
      ],
    );
  }
}

/// What the leader can do with a member.
class TeamMemberActions extends StatelessWidget {
  const TeamMemberActions({
    super.key,
    required this.member,
    required this.onChangeProfession,
    required this.onRemove,
    required this.onMakeLeader,
  });

  final UserModel member;
  final VoidCallback onChangeProfession;
  final VoidCallback onRemove;
  final VoidCallback onMakeLeader;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onChangeProfession,
                icon: const Icon(Icons.swap_horiz),
                label: Text(l.changeProfession.toUpperCase()),
              ),
            ),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.person_remove),
                label: Text(l.remove.toUpperCase()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
        // Only Team Leader accounts can lead a team.
        if (member.userRole == UserRole.teamLeader)
          OutlinedButton.icon(
            onPressed: onMakeLeader,
            icon: const Icon(Icons.swap_horiz),
            label: Text(l.makeTeamLeader.toUpperCase()),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(color: colors.primary),
            ),
          )
        else
          Text(
            l.transferLeadershipMemberNotEligibleSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.55),
            ),
          ),
      ],
    );
  }
}
