import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/localization/app_localizations.dart';
import 'package:kapok_app/features/auth/bloc/auth_bloc.dart';
import 'package:kapok_app/features/auth/bloc/auth_event.dart';
import 'package:kapok_app/features/auth/bloc/auth_state.dart';
import 'package:kapok_app/features/profile/pages/edit_profile_page.dart';
import 'package:kapok_app/features/profile/pages/profile_page.dart';

import '../../helpers/test_app.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  for (final page in [const ProfilePage(), const EditProfilePage()]) {
    for (final role in UserRole.values) {
      testWidgets('${page.runtimeType} shows a ${role.value} whose name '
          'starts with an emoji', (tester) async {
        final auth = _MockAuthBloc();
        whenListen(
          auth,
          const Stream<AuthState>.empty(),
          initialState: AuthAuthenticated(
            user: makeUser('u1', userRole: role).copyWith(name: '🌳 Ana'),
          ),
        );
        await tester.pumpWidget(
          BlocProvider<AuthBloc>.value(
            value: auth,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: page,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('🌳'), findsOneWidget);
      });
    }
  }
}
