import 'dart:async';

import 'package:flutter/material.dart';

import '../../injection_container.dart';
import '../localization/app_localizations.dart';
import '../services/sync_service.dart';

/// Bar showing changes that are uploading, waiting or were refused. Hidden
/// when everything is saved. Refused changes can be retried or discarded.
class SyncStatusWidget extends StatefulWidget {
  const SyncStatusWidget({super.key});

  @override
  State<SyncStatusWidget> createState() => _SyncStatusWidgetState();
}

class _SyncStatusWidgetState extends State<SyncStatusWidget>
    with SingleTickerProviderStateMixin {
  final _sync = sl<SyncService>();
  late final StreamSubscription<SyncState> _subscription;
  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void initState() {
    super.initState();
    _subscription = _sync.syncStateStream.listen((state) {
      if (!mounted) return;
      if (state == SyncState.syncing) {
        _spinController.repeat();
      } else {
        _spinController.stop();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    _spinController.dispose();
    super.dispose();
  }

  Future<void> _showFailedChanges() async {
    final failed = _sync.failedChanges;
    if (failed.isEmpty) return;
    final retry = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l.failedChangesCount(failed.length)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.failedChangesBody),
                const SizedBox(height: 12),
                for (final change in failed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${change.operation?.label ?? l.failedChangeOther}',
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.discard),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.retry),
            ),
          ],
        );
      },
    );
    if (retry == null) return;
    await (retry ? _sync.retryFailed() : _sync.discardFailed());
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (
      MaterialColor color,
      IconData icon,
      String label,
    ) = switch (_sync.currentSyncState) {
      SyncState.synced => (Colors.green, Icons.cloud_done, ''),
      SyncState.syncing => (Colors.blue, Icons.sync, l.syncing),
      SyncState.pending => (
        Colors.orange,
        Icons.cloud_queue,
        l.pendingCount('${_sync.pendingCount}'),
      ),
      SyncState.error => (
        Colors.red,
        Icons.cloud_off,
        _sync.failedChanges.isEmpty
            ? l.syncError
            : l.failedChangesCount(_sync.failedChanges.length),
      ),
    };
    if (label.isEmpty) return const SizedBox.shrink();

    final iconWidget = Icon(icon, size: 14, color: color.shade700);
    return Material(
      color: color.shade50,
      child: InkWell(
        onTap: _sync.failedChanges.isEmpty ? null : _showFailedChanges,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_sync.currentSyncState == SyncState.syncing)
                RotationTransition(turns: _spinController, child: iconWidget)
              else
                iconWidget,
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
