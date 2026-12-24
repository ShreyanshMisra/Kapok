import 'package:flutter/material.dart';

import '../../../core/constants/terms_of_service.dart';
import '../../../core/localization/app_localizations.dart';

/// Shows the Terms of Service. Returns whether the user agreed to them.
Future<bool> showTermsDialog(BuildContext context) async {
  final agreed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      bool agreed = false;
      final dialogTheme = Theme.of(dialogContext);
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: dialogTheme.dialogTheme.backgroundColor,
            title: Row(
              children: [
                Icon(Icons.description, color: dialogTheme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).termsOfService,
                  style: TextStyle(color: dialogTheme.colorScheme.onSurface),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(
                      context,
                    ).pleaseReadAndAgreeToTheFollowingTerms,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: dialogTheme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Terms content in a scrollable container
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: dialogTheme.colorScheme.outline.withValues(
                          alpha: 0.3,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: dialogTheme.colorScheme.surfaceContainerHighest,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        TermsOfService.content,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: dialogTheme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Checkbox for agreement
                  Row(
                    children: [
                      Checkbox(
                        value: agreed,
                        onChanged: (value) {
                          setDialogState(() {
                            agreed = value ?? false;
                          });
                        },
                        activeColor: dialogTheme.colorScheme.primary,
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              agreed = !agreed;
                            });
                          },
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).iHaveReadAndAgreeToTheTermsOfService,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: dialogTheme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: Text(
                  AppLocalizations.of(context).cancel,
                  style: TextStyle(
                    color: dialogTheme.colorScheme.onSurface.withValues(
                      alpha: 0.7,
                    ),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: agreed
                    ? () => Navigator.of(dialogContext).pop(true)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: dialogTheme.colorScheme.primary,
                  foregroundColor: dialogTheme.colorScheme.onPrimary,
                ),
                child: Text(AppLocalizations.of(context).iAgree),
              ),
            ],
          );
        },
      );
    },
  );
  return agreed ?? false;
}
