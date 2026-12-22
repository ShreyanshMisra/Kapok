import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:kapok_app/core/enums/task_priority.dart';
import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/data/models/task_model.dart';

/// Hive hands back the same Map instance while a box stays open, but
/// `Map<dynamic, dynamic>` (nested maps included) once it is read from disk.
/// Only a close and reopen shows what the app sees after a restart.
void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kapok_hive');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  final task = TaskModel(
    id: 't1',
    title: 'Clear road',
    createdBy: 'u1',
    teamId: 'team1',
    geoLocation: const GeoPoint(42.39, -72.52),
    status: TaskStatus.pending,
    priority: TaskPriority.high,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    statusHistory: const [
      {'status': 'pending', 'changedBy': 'u1'},
    ],
  );

  test('a cached task still parses after the app restarts', () async {
    var box = await Hive.openBox('tasks');
    await box.put(task.id, task.toJson());
    await box.close();

    box = await Hive.openBox('tasks');
    final stored = Map<String, dynamic>.from(box.get(task.id) as Map);
    final restored = TaskModel.fromJson(stored);

    expect(restored.title, 'Clear road');
    expect(restored.geoLocation, const GeoPoint(42.39, -72.52));
    expect(restored.statusHistory.single['changedBy'], 'u1');
  });
}
