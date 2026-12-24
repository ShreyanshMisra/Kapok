import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/role_icons.dart';
import '../../../core/widgets/field_decoration.dart';
import '../../../data/models/user_model.dart';

/// Changes who an existing task is assigned to.
class TaskEditAssigneeDropdown extends StatelessWidget {
  const TaskEditAssigneeDropdown({
    super.key,
    required this.members,
    required this.value,
    required this.valueLabel,
    required this.onChanged,
  });

  final List<UserModel> members;
  final String? value;

  /// Shown for [value] while its member isn't in [members], for example
  /// because the list is still loading.
  final String valueLabel;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: outlinedField(
        context,
        label: l.assignedTo,
        icon: Icons.person,
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(l.unassigned)),
        if (value != null && members.every((m) => m.id != value))
          DropdownMenuItem(
            value: value,
            child: Text(valueLabel, overflow: TextOverflow.ellipsis),
          ),
        for (final member in members)
          DropdownMenuItem(
            value: member.id,
            child: Row(
              children: [
                Icon(
                  getRoleIcon(member.role),
                  size: 16,
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${member.name} (${l.professionName(member.role)})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
