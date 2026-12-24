import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';

/// Shows [options] as radio buttons and calls [onSelected] with the choice.
Future<void> showFilterDialog<T>(
  BuildContext context, {
  required String title,
  required T? selected,
  required Map<T?, String> options,
  required ValueChanged<T?> onSelected,
}) => showDialog(
  context: context,
  builder: (dialogContext) {
    void select(T? value) {
      onSelected(value);
      Navigator.of(dialogContext).pop();
    }

    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: RadioGroup<T?>(
          groupValue: selected,
          onChanged: select,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(key: value, value: label) in options.entries)
                ListTile(
                  title: Text(label),
                  leading: Radio<T?>(value: value),
                  onTap: () => select(value),
                ),
            ],
          ),
        ),
      ),
    );
  },
);

/// Asks for a range of creation dates and calls [onSelected] with it, or with
/// null for any date.
Future<void> showDateFilterDialog(
  BuildContext context, {
  required DateTimeRange? selected,
  required ValueChanged<DateTimeRange?> onSelected,
}) {
  final l = AppLocalizations.of(context);
  final color = Theme.of(context).colorScheme.primary;
  final now = DateTime.now();
  DateTimeRange lastDays(int days) => DateTimeRange(
    start: now.subtract(Duration(days: days)),
    end: now,
  );

  return showDialog(
    context: context,
    builder: (dialogContext) {
      Widget option(IconData icon, String label, VoidCallback onTap) =>
          ListTile(
            leading: Icon(icon, color: color),
            title: Text(label),
            onTap: () {
              Navigator.of(dialogContext).pop();
              onTap();
            },
          );

      return AlertDialog(
        title: Text(l.filterByDateCreated),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(Icons.clear, l.anyDate, () => onSelected(null)),
            option(Icons.today, l.pastDay, () => onSelected(lastDays(1))),
            option(Icons.date_range, l.pastWeek, () => onSelected(lastDays(7))),
            option(Icons.edit_calendar, l.customRange, () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(now.year - 5),
                lastDate: now,
                initialDateRange: selected ?? lastDays(7),
              );
              if (picked != null) onSelected(picked);
            }),
          ],
        ),
      );
    },
  );
}
