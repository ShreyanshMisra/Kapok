import 'package:flutter/material.dart';

import '../../../core/enums/task_category.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/role_icons.dart';
import '../../../core/widgets/field_decoration.dart';
import '../../../data/models/user_model.dart';

/// Picks who a new task is for. Members whose profession matches [category]
/// are listed first and highlighted.
class NewTaskAssigneeDropdown extends StatelessWidget {
  const NewTaskAssigneeDropdown({
    super.key,
    required this.members,
    required this.category,
    required this.value,
    required this.onChanged,
  });

  final List<UserModel> members;
  final TaskCategory category;
  final String? value;
  final ValueChanged<String?> onChanged;

  bool _matches(UserModel member) =>
      category != TaskCategory.other &&
      member.role.toLowerCase() == category.value.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sorted = [...members]
      ..sort((a, b) {
        if (_matches(a) != _matches(b)) return _matches(a) ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return DropdownButtonFormField<String?>(
      initialValue: members.any((m) => m.id == value) ? value : null,
      isExpanded: true,
      decoration: outlinedField(
        context,
        label: l.assignedToOptional,
        hint: l.selectATeamMember,
        icon: Icons.person_outline,
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(l.unassigned)),
        for (final member in sorted)
          DropdownMenuItem(
            value: member.id,
            child: _MemberRow(member: member, isMatch: _matches(member)),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.isMatch});

  final UserModel member;
  final bool isMatch;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          getRoleIcon(member.role),
          size: 16,
          color: isMatch
              ? colors.primary
              : colors.onSurface.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            member.name,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: isMatch ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: isMatch ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            AppLocalizations.of(context).professionName(member.role),
            style: TextStyle(
              fontSize: 12,
              color: colors.primary,
              fontWeight: isMatch ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
