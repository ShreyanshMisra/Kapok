import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/role_icons.dart';
import '../../../data/models/user_model.dart';
import '../bloc/team_bloc.dart';
import '../bloc/team_state.dart';

/// Asks before a team change. True only if the user confirmed.
Future<bool> confirmTeamAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),
            child: Text(confirmLabel.toUpperCase()),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// The stored values of [UserModel.role].
const _professions = [
  'Medical',
  'Engineering',
  'Carpentry',
  'Plumbing',
  'Construction',
  'Electrical',
  'Supplies',
  'Transportation',
  'Other',
];

/// Returns the profession picked for [member], or null if cancelled.
Future<String?> pickProfession(BuildContext context, UserModel member) {
  var selected = member.role;
  return showDialog<String>(
    context: context,
    builder: (context) {
      final l = AppLocalizations.of(context);
      final colors = Theme.of(context).colorScheme;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.changeProfessionFor(member.name)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final profession in _professions)
                  ListTile(
                    leading: Icon(getRoleIcon(profession), size: 20),
                    title: Text(l.professionName(profession)),
                    trailing: selected.toLowerCase() == profession.toLowerCase()
                        ? Icon(Icons.check, color: colors.primary)
                        : null,
                    onTap: () => setState(() => selected = profession),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(selected),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              child: Text(l.save.toUpperCase()),
            ),
          ],
        ),
      );
    },
  );
}

/// Returns the candidate picked as the new leader, or null. Explains who
/// qualifies if there are none.
Future<UserModel?> pickNewLeader(
  BuildContext context,
  List<UserModel> candidates,
) => showDialog<UserModel>(
  context: context,
  builder: (context) {
    final l = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return AlertDialog(
      title: Text(l.transferLeadership),
      content: candidates.isEmpty
          ? Text(l.transferLeadershipNoEligibleExplanation)
          : SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(l.confirmTransferLeadership),
                  const SizedBox(height: 12),
                  for (final candidate in candidates)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: primary.withValues(alpha: 0.1),
                        child: Icon(Icons.person, color: primary, size: 20),
                      ),
                      title: Text(candidate.name),
                      subtitle: Text(candidate.email),
                      onTap: () => Navigator.of(context).pop(candidate),
                    ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
      ],
    );
  },
);

/// Confirms deleting a team and stays open until the server has answered.
class DeleteTeamDialog extends StatefulWidget {
  const DeleteTeamDialog({super.key, required this.onConfirmed});

  final VoidCallback onConfirmed;

  @override
  State<DeleteTeamDialog> createState() => _DeleteTeamDialogState();
}

class _DeleteTeamDialogState extends State<DeleteTeamDialog> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_isDeleting,
      child: BlocListener<TeamBloc, TeamState>(
        listenWhen: (previous, current) =>
            _isDeleting && (current is TeamRemoved || current is TeamError),
        listener: (context, state) => Navigator.of(context).pop(),
        child: AlertDialog(
          title: Text(l.deleteTeam),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.deleteTeamConfirm),
              if (_isDeleting) ...[
                const SizedBox(height: 16),
                const CircularProgressIndicator(),
                const SizedBox(height: 8),
                Text(l.deletingTeam),
              ],
            ],
          ),
          actions: [
            if (!_isDeleting)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.cancel),
              ),
            ElevatedButton(
              onPressed: _isDeleting
                  ? null
                  : () {
                      setState(() => _isDeleting = true);
                      widget.onConfirmed();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                disabledBackgroundColor: colors.primary.withValues(alpha: 0.5),
              ),
              child: Text(l.delete.toUpperCase()),
            ),
          ],
        ),
      ),
    );
  }
}
