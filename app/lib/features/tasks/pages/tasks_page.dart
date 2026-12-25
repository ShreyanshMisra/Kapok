import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/hive_service.dart';
import '../../../core/services/network_checker.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../data/models/task_access.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/team_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/team_repository.dart';
import '../../../injection_container.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../teams/bloc/team_bloc.dart';
import '../../teams/bloc/team_event.dart';
import '../../teams/bloc/team_state.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../models/task_filters.dart';
import '../widgets/enhanced_task_card.dart';
import '../widgets/stale_data_banner.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_list_message.dart';

/// All tasks of the user's teams, grouped by status.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _hive = sl<HiveService>();
  final _teamRepository = sl<TeamRepository>();
  final _searchController = TextEditingController();
  late TaskFilters _filters = TaskFilters.load(_hive);
  bool _isStale = false;

  // Names of teams and people outside the loaded teams, for example when an
  // admin sees every team's tasks. Each is requested once.
  final _fetchedTeamNames = <String, String>{};
  final _fetchedUserNames = <String, String>{};
  final _requestedIds = <String>{};

  /// Account deletion writes this in place of a user ID.
  static const _deletedUserMarker = 'deleted_user';

  static const _staleAfter = Duration(minutes: 30);

  @override
  void initState() {
    super.initState();
    _loadTasks();
    unawaited(_checkStaleness());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  UserModel? get _user => switch (context.read<AuthBloc>().state) {
    AuthAuthenticated(:final user) => user,
    _ => null,
  };

  /// Warns when offline with data that hasn't synced for a while.
  Future<void> _checkStaleness() async {
    final lastSync = DateTime.tryParse(
      sl<SyncService>().getLastSyncTimestamp() ?? '',
    );
    if (lastSync == null) return;
    final online = await sl<NetworkChecker>().isConnected();
    if (!mounted || online) return;
    if (DateTime.now().difference(lastSync) > _staleAfter) {
      setState(() => _isStale = true);
    }
  }

  /// Reloads the user's teams. Their tasks load once the teams are known.
  void _loadTasks() {
    final user = _user;
    if (user == null) return;
    context.read<TeamBloc>().add(LoadUserTeams(userId: user.id));
  }

  void _onTeamState(BuildContext context, TeamState state) {
    final user = _user;
    if (user == null) return;
    context.read<TaskBloc>().add(
      LoadTasksForUserTeamsRequested(
        teamIds: [for (final team in state.teams) team.id],
        userId: user.id,
      ),
    );
  }

  void _setFilters(TaskFilters filters) {
    setState(() => _filters = filters);
    unawaited(filters.save(_hive));
  }

  void _clearFilters() {
    _searchController.clear();
    _setFilters(const TaskFilters());
  }

  TeamModel? _team(String teamId) => context
      .read<TeamBloc>()
      .state
      .teams
      .where((team) => team.id == teamId)
      .firstOrNull;

  /// Null while the name is unknown; the card then shows the ID.
  String? _teamName(String teamId) =>
      _team(teamId)?.teamName ?? _fetchedTeamNames[teamId];

  /// Null when nobody is signed in.
  TaskAccess? _accessTo(TaskModel task) {
    final user = _user;
    if (user == null) return null;
    return TaskAccess(
      task: task,
      userId: user.id,
      userRole: user.userRole,
      team: _team(task.teamId),
    );
  }

  /// Null while the name is unknown; the card then shows the ID.
  String? _assigneeName(String? userId) {
    if (userId == null || userId.isEmpty) return null;
    if (userId == _deletedUserMarker) {
      return AppLocalizations.of(context).deletedUser;
    }
    final user = _user;
    if (user?.id == userId) return user!.name;
    return context
            .read<TeamBloc>()
            .state
            .members
            .where((member) => member.id == userId)
            .firstOrNull
            ?.name ??
        _fetchedUserNames[userId];
  }

  void _fetchMissingNames(List<TaskModel> tasks) {
    for (final task in tasks) {
      final teamId = task.teamId;
      if (teamId.isNotEmpty &&
          _teamName(teamId) == null &&
          _requestedIds.add(teamId)) {
        _teamRepository
            .getTeam(teamId)
            .then((team) {
              if (!mounted) return;
              setState(() => _fetchedTeamNames[teamId] = team.teamName);
            })
            .catchError((_) {});
      }
      final userId = task.assignedTo ?? '';
      if (userId.isNotEmpty &&
          _assigneeName(userId) == null &&
          _requestedIds.add(userId)) {
        unawaited(
          _teamRepository.getUserName(userId).then((name) {
            if (!mounted || name == null) return;
            setState(() => _fetchedUserNames[userId] = name);
          }),
        );
      }
    }
  }

  void _openTask(TaskModel task) {
    Navigator.of(context).pushNamed(
      AppRouter.taskDetail,
      arguments: {'task': task, 'currentUserId': _user?.id ?? ''},
    );
  }

  void _createTask() => Navigator.of(context).pushNamed(AppRouter.createTask);

  void _completeTask(TaskModel task) {
    final user = _user;
    if (user == null) return;
    context.read<TaskBloc>().add(
      StatusChangeRequested(
        taskId: task.id,
        newStatus: TaskStatus.completed,
        userId: user.id,
        userRole: user.userRole.value,
      ),
    );
  }

  void _showTaskOptions(TaskModel task) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: Text(l.taskDetails),
              onTap: () {
                Navigator.pop(sheetContext);
                _openTask(task);
              },
            ),
            if (_accessTo(task)?.canComplete ?? false)
              ListTile(
                leading: const Icon(Icons.check_circle),
                title: Text(l.markAsCompleted),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _completeTask(task);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Failures while this page is on top. Other pages report their own.
  void _onTaskState(BuildContext context, TaskState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (state is TaskError && state.tasks.isNotEmpty) {
      showError(context, state.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(AppLocalizations.of(context).tasks),
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks),
          const KapokLogo(),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<TeamBloc, TeamState>(
            listenWhen: (previous, current) => current is TeamLoaded,
            listener: _onTeamState,
          ),
          BlocListener<TaskBloc, TaskState>(listener: _onTaskState),
        ],
        child: Column(
          children: [
            if (_isStale)
              StaleDataBanner(
                onDismiss: () => setState(() => _isStale = false),
              ),
            Expanded(
              child: BlocConsumer<TaskBloc, TaskState>(
                listener: (context, state) => _fetchMissingNames(state.tasks),
                builder: _buildBody,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tasks_page_fab',
        onPressed: _createTask,
        backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
        foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskState state) {
    final l = AppLocalizations.of(context);
    if (state.tasks.isEmpty) {
      return switch (state) {
        TaskLoading() => Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        TaskError(:final code) => TaskListMessage(
          icon: Icons.error_outline,
          iconColor: AppColors.error,
          title: l.errorLoadingTasks,
          body: l.errorMessage(code),
          buttonIcon: Icons.refresh,
          buttonLabel: l.retry,
          onPressed: _loadTasks,
        ),
        _ => TaskListMessage(
          icon: Icons.task_outlined,
          iconSize: 100,
          title: l.noTasksYet,
          body: l.createYourFirstTaskToGetStarted,
          buttonIcon: Icons.add,
          buttonLabel: l.createTask,
          onPressed: _createTask,
        ),
      };
    }

    final userId = _user?.id;
    final visible = [
      for (final task in state.tasks)
        if (_filters.matches(
          task,
          userId: userId,
          assigneeName: _assigneeName(task.assignedTo),
        ))
          task,
    ];
    return Column(
      children: [
        TaskFilterBar(
          filters: _filters,
          searchController: _searchController,
          onChanged: _setFilters,
          onClear: _clearFilters,
        ),
        Expanded(
          child: visible.isEmpty
              ? TaskListMessage(
                  icon: Icons.search_off,
                  title: l.noTasksMatchFilters,
                  body: l.tryAdjustingFilters,
                  buttonIcon: Icons.clear_all,
                  buttonLabel: l.clearFilters,
                  onPressed: _clearFilters,
                )
              : _buildTaskList(visible),
        ),
      ],
    );
  }

  Widget _buildTaskList(List<TaskModel> tasks) {
    final l = AppLocalizations.of(context);
    // Section headers (strings) followed by their tasks.
    final rows = <Object>[];
    for (final status in TaskStatus.values) {
      final section = tasks.where((task) => task.status == status);
      if (section.isEmpty) continue;
      rows
        ..add('${l.taskStatusName(status)} (${section.length})')
        ..addAll(section);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is! TaskModel) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '$row',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        final access = _accessTo(row);
        return EnhancedTaskCard(
          task: row,
          assigneeName: _assigneeName(row.assignedTo),
          teamName: _teamName(row.teamId),
          onTap: () => _openTask(row),
          onComplete: access?.canComplete ?? false
              ? () => _completeTask(row)
              : null,
          onShowOptions: () => _showTaskOptions(row),
          onQuickAssign: access?.isManager ?? false
              ? () => _openTask(row)
              : null,
        );
      },
    );
  }
}
