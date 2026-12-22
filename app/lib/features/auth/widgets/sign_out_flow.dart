import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/network_checker.dart';
import '../../../core/services/sync_service.dart';
import '../../../injection_container.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

/// Confirms and performs sign-out.
///
/// Signing out clears this account's local data, including changes that
/// haven't reached the server. So first try to upload them if online; if any
/// remain, warn that they'll be discarded and let the user cancel.
///
/// [onStarted] runs once the user has confirmed, and [onComplete] when
/// sign-out has finished or failed.
Future<void> confirmAndSignOut(
  BuildContext context, {
  VoidCallback? onStarted,
  AuthResultCallback? onComplete,
}) async {
  final localizations = AppLocalizations.of(context);
  final sync = sl<SyncService>();

  if (sync.pendingCount > 0 && await sl<NetworkChecker>().isConnected()) {
    // Don't hold the dialog hostage to a slow network.
    await sync.syncPendingChanges().timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
  }
  final pending = sync.pendingCount + sync.failedChanges.length;

  if (!context.mounted) return;
  final hasUnsynced = pending > 0;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        hasUnsynced
            ? localizations.unsyncedChangesTitle
            : localizations.signOut,
      ),
      content: Text(
        hasUnsynced
            ? localizations.unsyncedChangesMessage(pending)
            : localizations.confirmSignOut,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(localizations.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: hasUnsynced
                ? AppColors.error
                : Theme.of(context).colorScheme.primary,
            foregroundColor: hasUnsynced
                ? Colors.white
                : Theme.of(context).colorScheme.onPrimary,
          ),
          child: Text(
            hasUnsynced
                ? localizations.signOutAnyway
                : localizations.signOut.toUpperCase(),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;
  onStarted?.call();
  context.read<AuthBloc>().add(SignOutRequested(onComplete: onComplete));
}
