import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;
import '../core/enums/task_status.dart';
import '../core/localization/app_localizations.dart';
import '../core/widgets/sync_status_widget.dart';
import '../features/tasks/bloc/task_bloc.dart';
import '../features/tasks/bloc/task_state.dart';
import '../features/map/pages/map_page.dart';
import '../features/teams/pages/teams_page.dart';
import '../features/tasks/pages/tasks_page.dart';
import '../features/profile/pages/profile_page.dart';
import '../core/services/network_checker.dart';
import '../injection_container.dart';
import 'router.dart';

/// The signed-in app: map, tasks, teams and profile tabs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _network = sl<NetworkChecker>();
  int _currentIndex = 0;
  late bool _isOffline = !_network.lastKnownOnline;
  late final StreamSubscription<bool> _connectivity;

  static const _pages = [MapPage(), TasksPage(), TeamsPage(), ProfilePage()];

  @override
  void initState() {
    super.initState();
    _connectivity = _network.onConnectivityChanged.listen(_setOnline);
    unawaited(_network.isConnected().then(_setOnline));
  }

  void _setOnline(bool online) {
    if (mounted && online == _isOffline) setState(() => _isOffline = !online);
  }

  @override
  void dispose() {
    _connectivity.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          // Offline banner
          if (_isOffline)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              content: Row(
                children: [
                  const Icon(Icons.cloud_off, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).offlineBanner,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.orange.shade700,
              actions: const [SizedBox.shrink()],
            ),
          // Sync status indicator
          const SyncStatusWidget(),
          // Main content
          Expanded(
            child: IndexedStack(index: _currentIndex, children: _pages),
          ),
        ],
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            HapticFeedback.selectionClick();
            setState(() => _currentIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: theme.bottomNavigationBarTheme.backgroundColor,
          selectedItemColor: theme.bottomNavigationBarTheme.selectedItemColor,
          unselectedItemColor:
              theme.bottomNavigationBarTheme.unselectedItemColor,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.map),
              label: AppLocalizations.of(context).map,
            ),
            BottomNavigationBarItem(
              icon: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, taskState) {
                  final pendingCount = taskState.tasks
                      .where((t) => t.status != TaskStatus.completed)
                      .length;
                  if (pendingCount == 0) {
                    return const Icon(Icons.assignment);
                  }
                  return badges.Badge(
                    badgeContent: Text(
                      pendingCount > 99 ? '99+' : '$pendingCount',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 10,
                      ),
                    ),
                    badgeStyle: badges.BadgeStyle(
                      badgeColor: Theme.of(context).colorScheme.primary,
                      padding: const EdgeInsets.all(4),
                    ),
                    child: const Icon(Icons.assignment),
                  );
                },
              ),
              label: AppLocalizations.of(context).tasks,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.group),
              label: AppLocalizations.of(context).teams,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: AppLocalizations.of(context).profile,
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  /// Build floating action button based on current page
  Widget? _buildFloatingActionButton() {
    final theme = Theme.of(context);
    switch (_currentIndex) {
      case 0: // Map page
        return FloatingActionButton(
          heroTag: 'home_fab',
          onPressed: () {
            Navigator.of(context).pushNamed(AppRouter.createTask);
          },
          backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
          foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
          child: const Icon(Icons.add),
        );
      case 1: // Tasks page
        return FloatingActionButton(
          heroTag: 'home_fab',
          onPressed: () {
            Navigator.of(context).pushNamed(AppRouter.createTask);
          },
          backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
          foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
          child: const Icon(Icons.add),
        );
      case 2: // Teams page
        return FloatingActionButton(
          heroTag: 'home_fab',
          onPressed: () {
            Navigator.of(context).pushNamed(AppRouter.joinTeam);
          },
          backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
          foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
          child: const Icon(Icons.person_add),
        );
      default:
        return null;
    }
  }
}
