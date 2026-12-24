import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/priority_stars.dart';
import '../../../data/models/task_model.dart';
import '../../tasks/bloc/task_bloc.dart';
import '../../tasks/bloc/task_state.dart';
import 'section_card.dart';

/// The team's tasks.
class TeamTasksCard extends StatelessWidget {
  const TeamTasksCard({
    super.key,
    required this.teamId,
    required this.onOpenTask,
  });

  final String teamId;
  final ValueChanged<TaskModel> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard(
      icon: Icons.assignment,
      title: l.teamTasks,
      trailing: TextButton.icon(
        onPressed: () => Navigator.of(context).pushNamed(AppRouter.createTask),
        icon: const Icon(Icons.add),
        label: Text(l.createTask),
      ),
      child: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          final tasks = state.tasks.where((t) => t.teamId == teamId).toList();
          if (tasks.isEmpty) {
            return switch (state) {
              TaskInitial() ||
              TaskLoading() => const SectionPlaceholder.loading(),
              TaskError(:final code) => SectionPlaceholder.text(
                l.errorMessage(code),
                color: AppColors.error,
              ),
              _ => SectionPlaceholder.text(l.noTasksYetCreateOne),
            };
          }
          return Column(
            children: [
              for (final task in tasks)
                _TaskCard(task: task, onTap: () => onOpenTask(task)),
            ],
          );
        },
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final TaskModel task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final description = task.description ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: PriorityStars(priority: task.priority, size: 14),
        title: Text(
          '${l.taskCategoryName(task.category)}: ${task.title}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (description.isNotEmpty)
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                l.taskStatusName(task.status),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: primary,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
