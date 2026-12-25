import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/error/app_error_code.dart';
import 'package:kapok_app/core/localization/app_localizations.dart';
import 'package:kapok_app/features/auth/bloc/auth_bloc.dart';
import 'package:kapok_app/features/auth/bloc/auth_event.dart';
import 'package:kapok_app/features/auth/bloc/auth_state.dart';
import 'package:kapok_app/features/auth/pages/login_page.dart';
import 'package:kapok_app/features/teams/bloc/team_bloc.dart';
import 'package:kapok_app/features/teams/bloc/team_event.dart';
import 'package:kapok_app/features/teams/bloc/team_state.dart';
import 'package:kapok_app/features/teams/pages/create_team_page.dart';
import 'package:kapok_app/features/teams/pages/join_team_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockTeamBloc extends MockBloc<TeamEvent, TeamState>
    implements TeamBloc {}

void main() {
  late _MockAuthBloc auth;
  late _MockTeamBloc teams;

  setUp(() {
    auth = _MockAuthBloc();
    teams = _MockTeamBloc();
    whenListen(
      teams,
      const Stream<TeamState>.empty(),
      initialState: const TeamInitial(),
    );
  });

  void signedInAs(UserRole role) => whenListen(
    auth,
    const Stream<AuthState>.empty(),
    initialState: AuthAuthenticated(
      user: makeUser('new', userRole: role),
      isNewSignup: true,
    ),
  );

  Future<void> open(WidgetTester tester, Widget page, {String? language}) =>
      tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<TeamBloc>.value(value: teams),
          ],
          child: MaterialApp(
            locale: language == null ? null : Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );

  // Sign-up opens these as the only page, so there is no back button.
  for (final (role, page) in [
    (UserRole.teamMember, const JoinTeamPage()),
    (UserRole.teamLeader, const CreateTeamPage()),
  ]) {
    testWidgets('a new ${role.value} can go on without a team', (tester) async {
      signedInAs(role);
      await open(tester, page);

      await tester.tap(find.text('Skip'));

      verify(() => auth.add(const TeamMembershipChanged())).called(1);
    });
  }

  testWidgets('Join Team opened from the Teams tab has no Skip', (
    tester,
  ) async {
    signedInAs(UserRole.teamMember);
    await open(tester, const Scaffold());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const JoinTeamPage()));
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('a pasted team code may have spaces around it', (tester) async {
    signedInAs(UserRole.teamMember);
    await open(tester, const JoinTeamPage());

    await tester.enterText(find.byType(TextFormField), ' abc123 ');
    final button = find.widgetWithText(ElevatedButton, 'Join Team');
    await tester.ensureVisible(button);
    await tester.tap(button);

    verify(
      () =>
          teams.add(const JoinTeamRequested(teamCode: 'ABC123', userId: 'new')),
    ).called(1);
  });

  testWidgets('team form errors are in the chosen language', (tester) async {
    signedInAs(UserRole.teamLeader);
    await open(tester, const CreateTeamPage(), language: 'es');

    final button = find.widgetWithText(ElevatedButton, 'Crear Equipo');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('El nombre es requerido'), findsOneWidget);
  });

  testWidgets('an error on the reset page is shown once', (tester) async {
    whenListen(
      auth,
      Stream<AuthState>.fromFuture(
        Future.delayed(
          const Duration(seconds: 5),
          () => const AuthError(AppErrorCode.network),
        ),
      ),
      initialState: const AuthUnauthenticated(),
    );
    await open(tester, const LoginPage());
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}
