import 'package:flutter/material.dart';

import '../../../core/enums/task_status.dart';
import '../../../data/models/task_model.dart';

extension TaskStatusStyle on TaskStatus {
  Color get color => switch (this) {
    TaskStatus.pending => const Color(0xFF9E9E9E),
    TaskStatus.inProgress => const Color(0xFF2196F3),
    TaskStatus.completed => const Color(0xFF4CAF50),
  };

  IconData get icon => switch (this) {
    TaskStatus.pending => Icons.schedule,
    TaskStatus.inProgress => Icons.play_arrow,
    TaskStatus.completed => Icons.check_circle,
  };
}

extension TaskTimeInStatus on TaskModel {
  /// How long the task has had its current status.
  Duration get timeInStatus {
    final changedAt = statusHistory.lastOrNull?['changedAt'];
    final since = changedAt is String ? DateTime.tryParse(changedAt) : null;
    return DateTime.now().difference(since ?? createdAt);
  }
}
