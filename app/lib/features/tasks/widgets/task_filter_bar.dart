import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../models/task_filters.dart';
import 'task_filter_dialogs.dart';

/// Search field and filter chips above the task list.
class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({
    super.key,
    required this.filters,
    required this.searchController,
    required this.onChanged,
    required this.onClear,
  });

  final TaskFilters filters;
  final TextEditingController searchController;
  final ValueChanged<TaskFilters> onChanged;
  final VoidCallback onClear;

  static String _dateLabel(DateTimeRange range) {
    String format(DateTime d) =>
        '${d.month}/${d.day}/${d.year.toString().substring(2)}';
    return DateUtils.isSameDay(range.start, range.end)
        ? format(range.start)
        : '${format(range.start)}–${format(range.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final statuses = {
      null: l.allStatuses,
      for (final status in TaskStatus.values) status: l.taskStatusName(status),
    };
    final priorities = {
      null: l.allPriorities,
      TaskPriority.high: l.threeStars,
      TaskPriority.medium: l.twoStars,
      TaskPriority.low: l.oneStar,
    };
    final categories = {
      null: l.allCategories,
      for (final category in TaskCategory.values)
        category: l.taskCategoryName(category),
    };
    final assignments = {
      null: l.allTasks,
      AssignmentFilter.mine: l.myTasks,
      AssignmentFilter.unassigned: l.unassignedTasks,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: l.searchTasks,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filters.query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        onChanged(filters.copyWith(query: ''));
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (query) => onChanged(filters.copyWith(query: query)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                label: statuses[filters.status]!,
                icon: Icons.task_alt,
                isSelected: filters.status != null,
                onTap: () => showFilterDialog(
                  context,
                  title: l.filterByStatus,
                  selected: filters.status,
                  options: statuses,
                  onSelected: (value) =>
                      onChanged(filters.copyWith(status: () => value)),
                ),
              ),
              _FilterChip(
                label: priorities[filters.priority]!,
                icon: Icons.flag,
                isSelected: filters.priority != null,
                onTap: () => showFilterDialog(
                  context,
                  title: l.filterByPriority,
                  selected: filters.priority,
                  options: priorities,
                  onSelected: (value) =>
                      onChanged(filters.copyWith(priority: () => value)),
                ),
              ),
              _FilterChip(
                label: categories[filters.category]!,
                icon: Icons.category,
                isSelected: filters.category != null,
                onTap: () => showFilterDialog(
                  context,
                  title: l.filterByCategory,
                  selected: filters.category,
                  options: categories,
                  onSelected: (value) =>
                      onChanged(filters.copyWith(category: () => value)),
                ),
              ),
              _FilterChip(
                label: assignments[filters.assignment]!,
                icon: Icons.person,
                isSelected: filters.assignment != null,
                onTap: () => showFilterDialog(
                  context,
                  title: l.filterByAssignment,
                  selected: filters.assignment,
                  options: assignments,
                  onSelected: (value) =>
                      onChanged(filters.copyWith(assignment: () => value)),
                ),
              ),
              _FilterChip(
                label: switch (filters.created) {
                  null => l.anyDate,
                  final range => _dateLabel(range),
                },
                icon: Icons.date_range,
                isSelected: filters.created != null,
                onTap: () => showDateFilterDialog(
                  context,
                  selected: filters.created,
                  onSelected: (range) =>
                      onChanged(filters.copyWith(created: () => range)),
                ),
              ),
              if (filters.isActive)
                ActionChip(
                  label: Text(l.clearFilters),
                  avatar: const Icon(Icons.clear_all, size: 18),
                  onPressed: onClear,
                  backgroundColor: AppColors.error.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: theme.brightness == Brightness.dark
          ? colors.surface
          : Colors.grey.shade100,
      selectedColor: colors.primary.withValues(alpha: 0.2),
      checkmarkColor: colors.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? colors.primary
            : colors.onSurface.withValues(alpha: 0.8),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
