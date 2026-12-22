import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/enums/user_role.dart';
import '../../../core/localization/app_localizations.dart';

/// What each role can do, with [currentRole] highlighted.
class PermissionsTable extends StatelessWidget {
  const PermissionsTable({super.key, required this.currentRole});

  final UserRole currentRole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final localizations = AppLocalizations.of(context);

    int roleIndex(UserRole role) {
      switch (role) {
        case UserRole.teamMember:
          return 0;
        case UserRole.teamLeader:
          return 1;
        case UserRole.admin:
          return 2;
      }
    }

    final currentIdx = roleIndex(currentRole);

    final actions = <String, List<bool>>{
      localizations.createTeam: [false, true, true],
      localizations.joinTeam: [true, true, true],
      localizations.viewTeam: [true, true, true],
      localizations.editTeam: [false, true, true],
      localizations.closeTeam: [false, true, true],
      localizations.deleteTeam: [false, true, true],
      localizations.removeMember: [false, true, false],
      localizations.leaveTeam: [true, false, true],
      localizations.viewAllTeams: [false, false, true],
      localizations.editOwnTasks: [true, true, true],
      localizations.editAllTasks: [false, true, true],
    };

    final roleLabels = [
      localizations.teamMember,
      localizations.teamLeader,
      localizations.admin,
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.security, color: accent, size: 22),
                const SizedBox(width: 8),
                Text(
                  localizations.permissions,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${localizations.yourRole}: ${localizations.userRoleName(currentRole)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _HorizontallyScrollableTable(
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  accent.withValues(alpha: 0.08),
                ),
                columnSpacing: 20,
                columns: [
                  DataColumn(
                    label: Text(
                      localizations.action,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                  ),
                  for (int i = 0; i < roleLabels.length; i++)
                    DataColumn(
                      label: Text(
                        roleLabels[i],
                        style: TextStyle(
                          fontWeight: i == currentIdx
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: i == currentIdx
                              ? accent
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                        ),
                      ),
                    ),
                ],
                rows: actions.entries.map((entry) {
                  return DataRow(
                    cells: [
                      DataCell(Text(entry.key)),
                      for (int i = 0; i < entry.value.length; i++)
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: i == currentIdx
                                ? BoxDecoration(
                                    color: accent.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(6),
                                  )
                                : null,
                            child: Text(
                              entry.value[i] ? '✓' : '✗',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: i == currentIdx
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: entry.value[i]
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal scroll container that always shows its scrollbar so users
/// see at a glance that there's more content off-screen.
class _HorizontallyScrollableTable extends StatefulWidget {
  const _HorizontallyScrollableTable({required this.child});

  final Widget child;

  @override
  State<_HorizontallyScrollableTable> createState() =>
      _HorizontallyScrollableTableState();
}

class _HorizontallyScrollableTableState
    extends State<_HorizontallyScrollableTable> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      trackVisibility: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: widget.child,
        ),
      ),
    );
  }
}
