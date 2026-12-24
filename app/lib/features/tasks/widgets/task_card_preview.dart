import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/priority_stars.dart';
import '../../../data/models/task_model.dart';
import 'name_with_id.dart';

/// The sheet shown when a task card is long-pressed.
void showTaskCardPreview(
  BuildContext context, {
  required TaskModel task,
  required String? teamName,
  required String? assigneeName,
  required VoidCallback onOpen,
}) {
  final loc = AppLocalizations.of(context);
  final isUnassigned = task.assignedTo == null || task.assignedTo!.isEmpty;
  final theme = Theme.of(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textDisabled,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              task.title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                PriorityStars(priority: task.priority),
                const SizedBox(width: 12),
                Text(
                  '${AppLocalizations.of(context).taskCategoryName(task.category)} • ${AppLocalizations.of(context).taskStatusName(task.status)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                task.description!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(loc.location),
              subtitle: Text(
                task.address ??
                    '${task.latitude.toStringAsFixed(4)}, ${task.longitude.toStringAsFixed(4)}',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(loc.teamName),
              subtitle: NameWithId(name: teamName, id: task.teamId),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(loc.assignedToLabel),
              subtitle: isUnassigned
                  ? Text(loc.unassignedTasks)
                  : NameWithId(name: assigneeName, id: task.assignedTo!),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onOpen();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: Text(loc.openTask),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
