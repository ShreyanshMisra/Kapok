import 'package:flutter/material.dart';

import '../data/models/task_model.dart';
import '../data/models/team_model.dart';
import '../features/analytics/pages/analytics_page.dart';
import '../features/auth/pages/forgot_password_page.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/pages/role_selection_page.dart';
import '../features/auth/pages/signup_page.dart';
import '../features/map/pages/map_cache_page.dart';
import '../features/profile/pages/edit_profile_page.dart';
import '../features/profile/pages/settings_page.dart';
import '../features/tasks/pages/create_task_page.dart';
import '../features/tasks/pages/task_detail_page.dart';
import '../features/teams/pages/create_team_page.dart';
import '../features/teams/pages/join_team_page.dart';
import '../features/teams/pages/team_detail_page.dart';
import 'about_page.dart';
import 'acknowledgements_page.dart';
import 'home_page.dart';
import 'not_found_page.dart';

/// The app's named routes.
abstract final class AppRouter {
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const roleSelection = '/role-selection';
  static const home = '/home';
  static const about = '/about';
  static const acknowledgements = '/acknowledgements';
  static const createTeam = '/create-team';
  static const joinTeam = '/join-team';

  /// Takes the [TeamModel] as its argument.
  static const teamDetail = '/team-detail';
  static const editProfile = '/edit-profile';
  static const appSettings = '/settings';
  static const createTask = '/create-task';

  /// Takes a map with the `task` and the `currentUserId`.
  static const taskDetail = '/task-detail';
  static const mapCache = '/map-cache';
  static const analytics = '/analytics';

  static Route<dynamic> generateRoute(RouteSettings settings) =>
      MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => _pageFor(settings),
      );

  static Widget _pageFor(RouteSettings settings) => switch (settings.name) {
    login => const LoginPage(),
    signup => const SignupPage(),
    forgotPassword => const ForgotPasswordPage(),
    roleSelection => const RoleSelectionPage(),
    home => const HomePage(),
    about => const AboutPage(),
    acknowledgements => const AcknowledgementsPage(),
    createTeam => const CreateTeamPage(),
    joinTeam => const JoinTeamPage(),
    teamDetail => switch (settings.arguments) {
      final TeamModel team => TeamDetailPage(team: team),
      _ => const NotFoundPage(),
    },
    editProfile => const EditProfilePage(),
    appSettings => const SettingsPage(),
    createTask => const CreateTaskPage(),
    taskDetail => switch (settings.arguments) {
      {'task': final TaskModel task, 'currentUserId': final String userId} =>
        TaskDetailPage(task: task, currentUserId: userId),
      _ => const NotFoundPage(),
    },
    mapCache => const MapCachePage(),
    analytics => const AnalyticsPage(),
    _ => const NotFoundPage(),
  };
}
