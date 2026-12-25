import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapok_app/core/enums/task_category.dart';
import 'package:kapok_app/core/enums/task_priority.dart';
import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/localization/app_localizations.dart';
import 'package:kapok_app/data/models/task_model.dart';
import 'package:kapok_app/features/tasks/widgets/enhanced_task_card.dart';

void main() {
  // Flutter refuses to draw text that holds half an emoji.
  testWidgets('a task card shows text whose emoji sits where it is cut', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 24);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: EnhancedTaskCard(
              task: TaskModel(
                id: 'task-1',
                title: 'Clear road',
                description: '${'a' * 49}🚧 blocked at the bridge',
                createdBy: 'leader',
                assignedTo: 'member',
                teamId: 'A',
                geoLocation: const GeoPoint(42, -72),
                status: TaskStatus.pending,
                priority: TaskPriority.high,
                category: TaskCategory.medical,
                createdAt: now,
                updatedAt: now,
              ),
              assigneeName: '🌳 Miguel',
              teamName: 'Alpha',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('${'a' * 49}🚧...'), findsOneWidget);
    expect(find.text('🌳'), findsOneWidget);
  });
}
