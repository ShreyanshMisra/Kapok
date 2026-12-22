import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../data/models/task_model.dart';
import 'task_preview_sheet.dart';

/// Which tasks have markers. Null shows all.
typedef MapFilter = ({TaskStatus? status, TaskPriority? priority});

extension MapFilterRules on MapFilter {
  int get activeCount => [status, priority].nonNulls.length;

  bool matches(TaskModel task) =>
      (status == null || task.status == status) &&
      (priority == null || task.priority == priority);
}

/// Opens the marker filters. Shows how many are active.
class MapFilterButton extends StatelessWidget {
  const MapFilterButton({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final MapFilter filter;
  final ValueChanged<MapFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isActive = filter.activeCount > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        FloatingActionButton(
          heroTag: 'map_filter_fab',
          backgroundColor: isActive ? colors.primary : colors.surface,
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) =>
                _MapFilterSheet(initialFilter: filter, onChanged: onChanged),
          ),
          tooltip: AppLocalizations.of(context).filterMarkers,
          child: Icon(
            Icons.filter_list,
            color: isActive ? colors.onPrimary : colors.primary,
          ),
        ),
        if (isActive)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${filter.activeCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MapFilterSheet extends StatefulWidget {
  const _MapFilterSheet({required this.initialFilter, required this.onChanged});

  final MapFilter initialFilter;
  final ValueChanged<MapFilter> onChanged;

  @override
  State<_MapFilterSheet> createState() => _MapFilterSheetState();
}

class _MapFilterSheetState extends State<_MapFilterSheet> {
  late MapFilter _filter = widget.initialFilter;

  void _update(MapFilter filter) {
    setState(() => _filter = filter);
    widget.onChanged(filter);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const heading = TextStyle(fontWeight: FontWeight.w600);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Text(
            l.filterMapMarkers,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(l.statusLabel, style: heading),
          const SizedBox(height: 8),
          _ChoiceChips<TaskStatus>(
            values: TaskStatus.values,
            selected: _filter.status,
            label: l.taskStatusName,
            onSelected: (status) =>
                _update((status: status, priority: _filter.priority)),
          ),
          const SizedBox(height: 16),
          Text(l.priority, style: heading),
          const SizedBox(height: 8),
          _ChoiceChips<TaskPriority>(
            values: TaskPriority.values,
            selected: _filter.priority,
            label: l.taskPriorityName,
            onSelected: (priority) =>
                _update((status: _filter.status, priority: priority)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.apply),
            ),
          ),
        ],
      ),
    );
  }
}

/// "All" plus one chip per value. Tapping the selected value returns to "All".
class _ChoiceChips<T> extends StatelessWidget {
  const _ChoiceChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<T> values;
  final T? selected;
  final String Function(T value) label;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      FilterChip(
        label: Text(AppLocalizations.of(context).all),
        selected: selected == null,
        onSelected: (_) => onSelected(null),
      ),
      for (final value in values)
        FilterChip(
          label: Text(label(value)),
          selected: selected == value,
          onSelected: (_) => onSelected(selected == value ? null : value),
        ),
    ],
  );
}
