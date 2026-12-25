import 'package:flutter/material.dart';

import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/field_decoration.dart';
import '../../../core/widgets/priority_stars.dart';
import 'task_status_style.dart';

/// Each dropdown is read-only when its `onChanged` is null.
class TaskStatusDropdown extends StatelessWidget {
  const TaskStatusDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.options = TaskStatus.values,
    this.fillColor,
  });

  final TaskStatus value;

  /// The statuses to choose from, including [value].
  final List<TaskStatus> options;
  final ValueChanged<TaskStatus>? onChanged;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DropdownButtonFormField<TaskStatus>(
      initialValue: value,
      decoration: outlinedField(
        context,
        label: l.statusLabel,
        icon: Icons.flag,
        fillColor: fillColor,
      ),
      items: [
        for (final status in options)
          DropdownMenuItem(
            value: status,
            child: Row(
              children: [
                Icon(Icons.circle, size: 12, color: status.color),
                const SizedBox(width: 8),
                Text(l.taskStatusName(status)),
              ],
            ),
          ),
      ],
      onChanged: onChanged == null ? null : (value) => onChanged!(value!),
    );
  }
}

class TaskCategoryDropdown extends StatelessWidget {
  const TaskCategoryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.fillColor,
  });

  final TaskCategory value;
  final ValueChanged<TaskCategory>? onChanged;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DropdownButtonFormField<TaskCategory>(
      initialValue: value,
      decoration: outlinedField(
        context,
        label: l.taskCategory,
        icon: Icons.category_outlined,
        fillColor: fillColor,
      ),
      items: [
        for (final category in TaskCategory.values)
          DropdownMenuItem(
            value: category,
            child: Text(l.taskCategoryName(category)),
          ),
      ],
      onChanged: onChanged == null ? null : (value) => onChanged!(value!),
    );
  }
}

class TaskPriorityDropdown extends StatelessWidget {
  const TaskPriorityDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    required this.icon,
    this.fillColor,
  });

  final TaskPriority value;
  final ValueChanged<TaskPriority>? onChanged;
  final IconData icon;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DropdownButtonFormField<TaskPriority>(
      initialValue: value,
      decoration: outlinedField(
        context,
        label: l.priority,
        icon: icon,
        fillColor: fillColor,
      ),
      items: [
        for (final priority in TaskPriority.values)
          DropdownMenuItem(
            value: priority,
            child: Row(
              children: [
                PriorityStars(priority: priority, size: 14),
                const SizedBox(width: 8),
                Text(l.taskPriorityName(priority)),
              ],
            ),
          ),
      ],
      onChanged: onChanged == null ? null : (value) => onChanged!(value!),
    );
  }
}
