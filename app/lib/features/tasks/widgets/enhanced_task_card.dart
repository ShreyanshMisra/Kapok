import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../data/models/task_model.dart';
import '../../../core/widgets/priority_stars.dart';
import 'name_with_id.dart';
import 'task_card_preview.dart';
import 'task_status_style.dart';

/// Enhanced task card with priority border, status badge, avatar, swipe actions,
/// long-press preview, and quick-assign for unassigned tasks.
class EnhancedTaskCard extends StatelessWidget {
  final TaskModel task;

  /// Resolved names; null while unknown, in which case only the ID shows.
  final String? assigneeName;
  final String? teamName;
  final VoidCallback onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onShowOptions;
  final VoidCallback? onQuickAssign;

  const EnhancedTaskCard({
    super.key,
    required this.task,
    this.assigneeName,
    this.teamName,
    required this.onTap,
    this.onComplete,
    this.onShowOptions,
    this.onQuickAssign,
  });

  String _timeInStatus() {
    final duration = task.timeInStatus;
    if (duration.inDays > 0) return '${duration.inDays}d';
    if (duration.inHours > 0) return '${duration.inHours}h';
    return '${duration.inMinutes}m';
  }

  bool get _isUnassigned => task.assignedTo == null || task.assignedTo!.isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    final statusColor = task.status.color;
    final descriptionPreview = (task.description ?? '').length > 50
        ? '${(task.description ?? '').substring(0, 50)}...'
        : (task.description ?? '');
    final locationText =
        task.address ??
        'Lat: ${task.latitude.toStringAsFixed(2)}, Lon: ${task.longitude.toStringAsFixed(2)}';

    Widget cardContent = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: () => showTaskCardPreview(
            context,
            task: task,
            teamName: teamName,
            assigneeName: assigneeName,
            onOpen: onTap,
          ),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row with status badge top-right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: statusColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(task.status.icon, size: 14, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).taskStatusName(task.status),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Category + priority
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).taskCategoryName(task.category),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PriorityStars(priority: task.priority, size: 14),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(
                        context,
                      ).timeInStatusShort(_timeInStatus()),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                if (descriptionPreview.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    descriptionPreview,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                // Footer: location, team, date, assignee
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        locationText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.group_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: NameWithId(name: teamName, id: task.teamId),
                    ),
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat.MMMd(
                        Localizations.localeOf(context).languageCode,
                      ).format(task.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Assignee row or quick-assign
                Row(
                  children: [
                    if (_isUnassigned) ...[
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.textDisabled,
                        child: Icon(
                          Icons.person_off,
                          size: 14,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (onQuickAssign != null)
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            onQuickAssign!();
                          },
                          icon: const Icon(Icons.person_add, size: 16),
                          label: Text(loc.assignedToNone),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                      else
                        Text(
                          loc.unassignedTasks,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                    ] else ...[
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.2),
                        child: Text(
                          (assigneeName?.isNotEmpty ?? false)
                              ? assigneeName![0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: NameWithId(
                          name: assigneeName,
                          id: task.assignedTo!,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (onComplete != null || onShowOptions != null) {
      return Dismissible(
        key: ValueKey('task_${task.id}'),
        direction: onComplete == null
            ? DismissDirection.endToStart
            : onShowOptions == null
            ? DismissDirection.startToEnd
            : DismissDirection.horizontal,
        // The swipe only triggers an action. The card stays, and moves to the
        // completed section once the change is saved.
        confirmDismiss: (direction) async {
          HapticFeedback.mediumImpact();
          if (direction == DismissDirection.endToStart) {
            onShowOptions?.call();
          } else {
            onComplete?.call();
          }
          return false;
        },
        background: Container(
          margin: const EdgeInsets.only(bottom: 16),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 24),
          decoration: BoxDecoration(
            color: AppColors.severity1.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.check_circle,
            color: AppColors.severity1,
            size: 32,
          ),
        ),
        secondaryBackground: Container(
          margin: const EdgeInsets.only(bottom: 16),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.more_horiz, color: AppColors.info, size: 32),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: cardContent,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: cardContent,
    );
  }
}
