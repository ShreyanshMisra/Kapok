import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../data/models/task_model.dart';
import 'task_status_style.dart';

String formatTimestamp(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).languageCode;
  final date = DateFormat.yMMMd(locale).format(time);
  return '$date • ${DateFormat.jm(locale).format(time)}';
}

/// When the task was created, changed and completed, and its status history.
class TaskTimeline extends StatelessWidget {
  const TaskTimeline({super.key, required this.task, required this.nameOf});

  final TaskModel task;

  /// The display name for a user ID.
  final String Function(String userId) nameOf;

  String get _timeInStatus {
    final duration = task.timeInStatus;
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final completedAt = task.completedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        _InfoCard(
          l.created,
          formatTimestamp(context, task.createdAt),
          Icons.calendar_today,
        ),
        _InfoCard(
          l.lastUpdated,
          formatTimestamp(context, task.updatedAt),
          Icons.update,
        ),
        if (completedAt != null)
          _InfoCard(
            l.completed,
            formatTimestamp(context, completedAt),
            Icons.check_circle,
          ),
        _InfoCard(
          l.timeInStatusNamed(l.taskStatusName(task.status)),
          _timeInStatus,
          Icons.timer_outlined,
        ),
        if (task.statusHistory.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.statusHistory,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          for (final entry in task.statusHistory.reversed)
            _HistoryEntry(entry: entry, nameOf: nameOf),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colors.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryEntry extends StatelessWidget {
  const _HistoryEntry({required this.entry, required this.nameOf});

  final Map<String, dynamic> entry;
  final String Function(String userId) nameOf;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = TaskStatus.fromString('${entry['status']}');
    final previous = entry['previousStatus'];
    final changedAt = DateTime.tryParse('${entry['changedAt']}');
    final change = previous is String
        ? '${l.taskStatusName(TaskStatus.fromString(previous))} → '
              '${l.taskStatusName(status)}'
        : l.taskStatusName(status);
    final when = changedAt == null
        ? l.unknownDate
        : formatTimestamp(context, changedAt);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: status.color,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 30,
              color: colors.onSurface.withValues(alpha: 0.18),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                change,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              Text(
                '${nameOf('${entry['changedBy'] ?? ''}')} • $when',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
