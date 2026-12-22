import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';

/// Warns that the list may be old because the device has been offline.
class StaleDataBanner extends StatelessWidget {
  const StaleDataBanner({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return MaterialBanner(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      content: Row(
        children: [
          const Icon(Icons.warning_amber, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.dataMayBeOutdated,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.orange.shade700,
      actions: [
        TextButton(
          onPressed: onDismiss,
          child: Text(l.dismiss, style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
