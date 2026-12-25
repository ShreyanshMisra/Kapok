import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/enums/user_role.dart';
import '../core/localization/app_localizations.dart';
import '../core/services/onboarding_service.dart';
import '../core/services/sync_service.dart';
import '../core/settings/language_cubit.dart';
import '../core/settings/theme_cubit.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/bloc/auth_bloc.dart';
import '../features/auth/bloc/auth_event.dart';
import '../features/auth/bloc/auth_state.dart';
import '../features/map/bloc/map_bloc.dart';
import '../features/map/bloc/map_event.dart';
import '../features/onboarding/pages/onboarding_page.dart';
import '../features/splash/pages/splash_screen.dart';
import '../features/tasks/bloc/task_bloc.dart';
import '../features/tasks/bloc/task_event.dart';
import '../features/teams/bloc/team_bloc.dart';
import '../features/teams/bloc/team_event.dart';
import '../injection_container.dart';
import 'router.dart';

class KapokApp extends StatefulWidget {
  const KapokApp({super.key});

  @override
  State<KapokApp> createState() => _KapokAppState();
}

class _KapokAppState extends State<KapokApp> {
  // The auth listener sits above the Navigator, so it can't use
  // Navigator.of(context).
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _onboarding = sl<OnboardingService>();
  final _authBloc = sl<AuthBloc>();
  late bool _showIntro = !_onboarding.hasSeenIntro;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Timers stop while the app is in the background, and the connection may
    // have come back meanwhile.
    _lifecycle = AppLifecycleListener(onResume: sl<SyncService>().retryNow);
    if (!_showIntro) _authBloc.add(const AuthCheckRequested());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _authBloc.close();
    super.dispose();
  }

  Future<void> _finishIntro() async {
    await _onboarding.markIntroSeen();
    if (!mounted) return;
    setState(() => _showIntro = false);
    _authBloc.add(const AuthCheckRequested());
  }

  /// Whether a state change moves the user to another part of the app. Profile
  /// edits and the like must not.
  static bool _changesDestination(AuthState previous, AuthState current) =>
      switch (current) {
        AuthUnauthenticated() => true,
        AuthAuthenticated() =>
          previous is! AuthAuthenticated ||
              previous.isNewSignup != current.isNewSignup ||
              previous.needsOnboarding != current.needsOnboarding,
        _ => false,
      };

  void _navigateFor(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      context.read<MapBloc>().add(const MapReset());
      context.read<TeamBloc>().add(const TeamReset());
      context.read<TaskBloc>().add(const TaskReset());
    }
    final destination = _destinationFor(state);
    if (destination == null) return;
    // The first state can arrive before the Navigator is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        destination,
        (route) => false,
      );
    });
  }

  String? _destinationFor(AuthState state) {
    if (state is AuthUnauthenticated) return AppRouter.login;
    if (state is! AuthAuthenticated) return null;
    if (state.needsOnboarding) return AppRouter.roleSelection;
    if (state.isNewSignup) {
      return switch (state.user.userRole) {
        UserRole.teamLeader => AppRouter.createTeam,
        UserRole.teamMember => AppRouter.joinTeam,
        UserRole.admin => AppRouter.home,
      };
    }
    if (_onboarding.hasSignedInBefore(state.user.id)) return AppRouter.home;
    _onboarding.markSignedIn(state.user.id);
    return AppRouter.about;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<LanguageCubit>()),
        BlocProvider.value(value: _authBloc),
        BlocProvider(create: (_) => sl<TeamBloc>()),
        BlocProvider(create: (_) => sl<TaskBloc>()),
        BlocProvider(create: (_) => sl<MapBloc>()),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Kapok',
          debugShowCheckedModeBanner: false,
          locale: context.watch<LanguageCubit>().state,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: context.watch<ThemeCubit>().state,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: AppRouter.generateRoute,
          builder: (context, child) => BlocListener<AuthBloc, AuthState>(
            listenWhen: _changesDestination,
            listener: _navigateFor,
            child: child,
          ),
          home: _showIntro
              ? OnboardingPage(onComplete: _finishIntro)
              : const SplashScreen(),
        ),
      ),
    );
  }
}
