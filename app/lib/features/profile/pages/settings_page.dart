import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../app/legal_document_page.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/privacy_policy.dart';
import '../../../core/constants/terms_of_service.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/settings/language_cubit.dart';
import '../../../core/settings/theme_cubit.dart';
import '../../../core/utils/snackbars.dart';
import '../../../data/repositories/map_repository.dart';
import '../../../injection_container.dart';
import '../../auth/bloc/auth_state.dart';
import '../widgets/delete_account_dialog.dart';
import '../../../core/services/geolocation_service.dart';
import '../../../core/services/hive_service.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/widgets/sign_out_flow.dart';
import '../../teams/bloc/team_bloc.dart';
import '../../teams/bloc/team_event.dart';
import '../../map/bloc/map_bloc.dart';
import '../../map/bloc/map_event.dart';
import '../../tasks/bloc/task_bloc.dart';
import '../../tasks/bloc/task_event.dart';
import '../../../core/widgets/app_version.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../core/utils/logger.dart';

/// Settings page for app configuration
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _geolocation = sl<GeolocationService>();
  bool _locationEnabled = false;
  bool _changingLocation = false;
  bool _deletingAccount = false;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLocationAccess());
  }

  Future<void> _loadLocationAccess() async {
    final hasAccess = await _geolocation.hasAccess();
    if (mounted) setState(() => _locationEnabled = hasAccess);
  }

  Future<void> _setLocationEnabled(bool value) async {
    setState(() => _changingLocation = true);
    try {
      await (value ? _geolocation.turnOn() : _geolocation.turnOff());
      if (mounted) setState(() => _locationEnabled = value);
    } on LocationUnavailableException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      showMessage(context, switch (e.reason) {
        LocationFailure.servicesOff => l.locationServicesDisabled,
        LocationFailure.denied => l.locationPermissionDenied,
        LocationFailure.deniedForever => l.allowLocationInPhoneSettings,
        _ => l.couldNotGetCurrentLocation,
      });
    } finally {
      if (mounted) setState(() => _changingLocation = false);
    }
  }

  /// Roughly 2 KB per task and 1 KB per team.
  int _estimateStorageKB() {
    final hive = sl<HiveService>();
    return hive.tasksBox.length * 2 + hive.teamsBox.length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(AppLocalizations.of(context).settings),
        centerTitle: true,
        elevation: 0,
        actions: const [KapokLogo()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Location section
          _buildSection(AppLocalizations.of(context).location, [
            SwitchListTile(
              title: Text(AppLocalizations.of(context).locationServices),
              subtitle: Text(
                AppLocalizations.of(
                  context,
                ).allowAppToAccessYourLocationForTaskMapping,
              ),
              value: _locationEnabled,
              onChanged: _changingLocation ? null : _setLocationEnabled,
              activeThumbColor: Theme.of(context).colorScheme.primary,
            ),
          ]),
          const SizedBox(height: 16),

          // Language section
          _buildSection(AppLocalizations.of(context).language, [
            ListTile(
              title: Text(AppLocalizations.of(context).language),
              subtitle: Text(switch (context
                  .watch<LanguageCubit>()
                  .state
                  .languageCode) {
                'es' => AppLocalizations.of(context).spanish,
                _ => AppLocalizations.of(context).english,
              }),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showLanguageDialog,
            ),
          ]),
          const SizedBox(height: 16),

          // Theme section
          _buildSection(AppLocalizations.of(context).appearance, [
            ListTile(
              title: Text(AppLocalizations.of(context).theme),
              subtitle: Text(_themeName(context.watch<ThemeCubit>().state)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showThemeDialog,
            ),
          ]),
          const SizedBox(height: 16),

          // Data section
          _buildSection(AppLocalizations.of(context).data, [
            ListTile(
              leading: const Icon(Icons.delete_sweep),
              title: Text(AppLocalizations.of(context).clearCache),
              subtitle: Text(
                AppLocalizations.of(
                  context,
                ).cachedLocallyKB(_estimateStorageKB()),
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showClearCacheDialog,
            ),
          ]),
          const SizedBox(height: 16),

          // About section
          _buildSection(AppLocalizations.of(context).about, [
            ListTile(
              title: Text(AppLocalizations.of(context).appVersionLabel),
              subtitle: const AppVersion(),
              onTap: () {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                AppLocalizations.of(context).builtWithLove,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              title: Text(AppLocalizations.of(context).privacyPolicy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showPrivacyPolicy();
              },
            ),
            ListTile(
              title: Text(AppLocalizations.of(context).termsOfService),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showTermsOfService();
              },
            ),
          ]),
          const SizedBox(height: 24),

          // Sign Out button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _signingOut ? null : _showSignOutDialog,
              icon: const Icon(Icons.logout),
              label: Text(AppLocalizations.of(context).signOut.toUpperCase()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Delete account button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _deletingAccount ? null : _showDeleteAccountDialog,
              icon: _deletingAccount
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_forever),
              label: Text(
                AppLocalizations.of(context).deleteAccount.toUpperCase(),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Build settings section
  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  String _themeName(ThemeMode mode) {
    final l = AppLocalizations.of(context);
    return switch (mode) {
      ThemeMode.system => l.system,
      ThemeMode.light => l.light,
      ThemeMode.dark => l.dark,
    };
  }

  Future<void> _showLanguageDialog() async {
    final cubit = context.read<LanguageCubit>();
    final l = AppLocalizations.of(context);
    final locale = await _pick(
      title: l.language,
      closeLabel: l.close,
      selected: cubit.state,
      options: {const Locale('en'): l.english, const Locale('es'): l.spanish},
    );
    if (locale == null) return;
    await cubit.setLanguage(locale);
    if (!mounted) return;
    // The page hasn't rebuilt in the new language yet.
    final chosen = lookupAppLocalizations(locale);
    final name = locale.languageCode == 'es' ? chosen.spanish : chosen.english;
    showMessage(context, '${chosen.language}: $name');
  }

  Future<void> _showThemeDialog() async {
    final cubit = context.read<ThemeCubit>();
    final l = AppLocalizations.of(context);
    final mode = await _pick(
      title: l.selectTheme,
      closeLabel: l.cancel,
      selected: cubit.state,
      options: {for (final mode in ThemeMode.values) mode: _themeName(mode)},
    );
    if (mode != null) await cubit.setMode(mode);
  }

  /// Returns the option the user picks, or null if they close the dialog.
  Future<T?> _pick<T>({
    required String title,
    required String closeLabel,
    required T selected,
    required Map<T, String> options,
  }) => showDialog<T>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: RadioGroup<T>(
        groupValue: selected,
        onChanged: (value) => Navigator.of(context).pop(value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final MapEntry(key: value, value: label) in options.entries)
              RadioListTile<T>(title: Text(label), value: value),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(closeLabel),
        ),
      ],
    ),
  );

  /// Show clear cache dialog
  void _showClearCacheDialog() {
    final localizations = AppLocalizations.of(context);
    final sizeKB = _estimateStorageKB();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(localizations.clearCache),
        content: Text(localizations.clearCacheConfirmBody('$sizeKB')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(localizations.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _clearCache();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(localizations.clear),
          ),
        ],
      ),
    );
  }

  Future<void> _clearCache() async {
    final l = AppLocalizations.of(context);
    final auth = context.read<AuthBloc>().state;
    final userId = auth is AuthAuthenticated ? auth.user.id : null;
    try {
      await sl<HiveService>().clearCache(keepUserId: userId);
      await sl<MapRepository>().clear();
    } catch (e) {
      Logger.error('Failed to clear cache', tag: 'SETTINGS', error: e);
      if (mounted) showMessage(context, l.clearCacheFailed);
      return;
    }
    if (!mounted) return;
    context.read<TaskBloc>().add(const TaskReset());
    context.read<TeamBloc>().add(const TeamReset());
    // Load everything again, or the other tabs stay empty and no map is
    // available offline. Tasks follow once the teams are known.
    if (userId != null) {
      context.read<TeamBloc>().add(LoadUserTeams(userId: userId));
    }
    context.read<MapBloc>().add(const OfflineBubbleRefreshRequested());
    setState(() {});
    showMessage(context, l.cacheClearedSuccessfully);
  }

  void _showPrivacyPolicy() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalDocumentPage(
          title: AppLocalizations.of(context).privacyPolicy,
          body: PrivacyPolicy.content,
          lastUpdated: PrivacyPolicy.lastUpdated,
        ),
      ),
    );
  }

  void _showTermsOfService() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalDocumentPage(
          title: AppLocalizations.of(context).termsOfService,
          body: TermsOfService.content,
          lastUpdated: TermsOfService.lastUpdated,
        ),
      ),
    );
  }

  /// Asks for the user's password and for them to type "DELETE" before
  /// destroying their account. The password re-authenticates the session,
  /// which Firebase Auth requires before deleting a long-lived sign-in.
  Future<void> _showDeleteAccountDialog() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const DeleteAccountDialog(),
    );
    if (password == null || password.isEmpty || !mounted) return;
    _performAccountDeletion(password);
  }

  void _performAccountDeletion(String password) {
    final messenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context);
    // KapokApp resets the BLoCs and opens the login page once the account is
    // gone.
    setState(() => _deletingAccount = true);
    context.read<AuthBloc>().add(
      DeleteAccountRequested(
        password: password,
        onComplete: (error) {
          if (error == null) {
            messenger.showSnackBar(
              SnackBar(content: Text(localizations.deleteAccountSuccess)),
            );
            return;
          }
          messenger.showSnackBar(
            SnackBar(
              content: Text(localizations.errorMessage(error)),
              backgroundColor: AppColors.error,
            ),
          );
          if (mounted) setState(() => _deletingAccount = false);
        },
      ),
    );
  }

  void _showSignOutDialog() {
    confirmAndSignOut(
      context,
      onStarted: () => setState(() => _signingOut = true),
      onComplete: (error) {
        if (!mounted) return;
        setState(() => _signingOut = false);
        if (error != null) showError(context, error);
      },
    );
  }
}
