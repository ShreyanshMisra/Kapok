import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_test/flutter_test.dart';

import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/features/tasks/models/task_filters.dart';

import '../../helpers/test_app.dart';

void main() {
  final mine = makeTask('mine', assignedTo: 'me');
  final open = makeTask('open');

  bool matches(TaskFilters filters, task, {String? assigneeName}) =>
      filters.matches(task, userId: 'me', assigneeName: assigneeName);

  test('assignment tells own tasks from unassigned ones', () {
    const onlyMine = TaskFilters(assignment: AssignmentFilter.mine);
    const unassigned = TaskFilters(assignment: AssignmentFilter.unassigned);
    expect([mine, open].where((t) => matches(onlyMine, t)), [mine]);
    expect([mine, open].where((t) => matches(unassigned, t)), [open]);
  });

  test('a date range includes its last day', () {
    final filters = TaskFilters(
      created: DateTimeRange(
        start: DateTime(2025, 12, 31),
        end: DateTime(2026),
      ),
    );
    expect(matches(filters, open), isTrue);
  });

  test('search covers the assignee name', () {
    const filters = TaskFilters(query: 'ana');
    expect(matches(filters, mine, assigneeName: 'Ana Diaz'), isTrue);
    expect(matches(filters, mine), isFalse);
  });

  test('filters other than dates and search are restored', () async {
    final app = await TestApp.start();
    addTearDown(app.stop);
    await const TaskFilters(
      status: TaskStatus.inProgress,
      assignment: AssignmentFilter.mine,
      query: 'road',
    ).save(app.hive);
    await app.restart();

    final restored = TaskFilters.load(app.hive);
    expect(restored.status, TaskStatus.inProgress);
    expect(restored.assignment, AssignmentFilter.mine);
    expect(restored.query, isEmpty);
  });
}
