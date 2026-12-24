import 'package:flutter/material.dart' show DateTimeRange, DateUtils;

import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/services/hive_service.dart';
import '../../../data/models/task_model.dart';

enum AssignmentFilter {
  mine('me'),
  unassigned('unassigned');

  const AssignmentFilter(this.storedValue);

  final String storedValue;
}

/// What the tasks page is narrowed down to. Null means no filter.
class TaskFilters {
  const TaskFilters({
    this.status,
    this.priority,
    this.category,
    this.assignment,
    this.created,
    this.query = '',
  });

  /// Restores the filters that survive a restart: all but dates and search.
  factory TaskFilters.load(HiveService hive) {
    final status = hive.getSetting<String>(_statusKey);
    final priority = hive.getSetting<String>(_priorityKey);
    final category = hive.getSetting<String>(_categoryKey);
    final assignment = hive.getSetting<String>(_assignmentKey);
    return TaskFilters(
      status: status == null ? null : TaskStatus.fromString(status),
      priority: priority == null ? null : TaskPriority.fromString(priority),
      category: category == null ? null : TaskCategory.fromString(category),
      assignment: AssignmentFilter.values
          .where((a) => a.storedValue == assignment)
          .firstOrNull,
    );
  }

  static const _statusKey = 'taskFilter_status';
  static const _priorityKey = 'taskFilter_priority';
  static const _categoryKey = 'taskFilter_category';
  static const _assignmentKey = 'taskFilter_assignment';

  final TaskStatus? status;
  final TaskPriority? priority;
  final TaskCategory? category;
  final AssignmentFilter? assignment;
  final DateTimeRange? created;
  final String query;

  Future<void> save(HiveService hive) async {
    final values = {
      _statusKey: status?.value,
      _priorityKey: priority?.value,
      _categoryKey: category?.value,
      _assignmentKey: assignment?.storedValue,
    };
    for (final MapEntry(:key, :value) in values.entries) {
      await (value == null
          ? hive.deleteSetting(key)
          : hive.storeSetting(key, value));
    }
  }

  bool get isActive =>
      status != null ||
      priority != null ||
      category != null ||
      assignment != null ||
      created != null ||
      query.isNotEmpty;

  /// Wrapping each argument in a function tells "set to null" apart from
  /// "leave unchanged".
  TaskFilters copyWith({
    TaskStatus? Function()? status,
    TaskPriority? Function()? priority,
    TaskCategory? Function()? category,
    AssignmentFilter? Function()? assignment,
    DateTimeRange? Function()? created,
    String? query,
  }) => TaskFilters(
    status: status == null ? this.status : status(),
    priority: priority == null ? this.priority : priority(),
    category: category == null ? this.category : category(),
    assignment: assignment == null ? this.assignment : assignment(),
    created: created == null ? this.created : created(),
    query: query ?? this.query,
  );

  /// [assigneeName] lets the search find tasks by who they're assigned to.
  bool matches(
    TaskModel task, {
    required String? userId,
    String? assigneeName,
  }) {
    if (status != null && task.status != status) return false;
    if (priority != null && task.priority != priority) return false;
    if (category != null && task.category != category) return false;
    switch (assignment) {
      case AssignmentFilter.mine when task.assignedTo != userId:
        return false;
      case AssignmentFilter.unassigned
          when task.assignedTo?.isNotEmpty ?? false:
        return false;
      default:
    }
    if (created case final range?) {
      final day = DateUtils.dateOnly(task.createdAt);
      if (day.isBefore(DateUtils.dateOnly(range.start)) ||
          day.isAfter(DateUtils.dateOnly(range.end))) {
        return false;
      }
    }
    if (query.isEmpty) return true;
    final needle = query.toLowerCase();
    return [
      task.title,
      task.description,
      task.address,
      assigneeName,
    ].any((text) => text?.toLowerCase().contains(needle) ?? false);
  }
}
