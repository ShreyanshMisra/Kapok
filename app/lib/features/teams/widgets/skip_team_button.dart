import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';

/// Lets a new account go on without a team. Sign-up opens the Create Team and
/// Join Team pages as the only page, with no back button. Opened from the
/// Teams tab they have one, and this shows nothing.
class SkipTeamButton extends StatelessWidget {
  const SkipTeamButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.of(context)?.canPop ?? false) return const SizedBox.shrink();
    return TextButton(
      // Ends the sign-up steps, so KapokApp opens the next page.
      onPressed: () =>
          context.read<AuthBloc>().add(const TeamMembershipChanged()),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
      ),
      child: Text(AppLocalizations.of(context).skip),
    );
  }
}
