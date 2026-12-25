import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/task_status.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/field_decoration.dart';
import '../../../core/widgets/help_overlay.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../data/models/task_access.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/user_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../teams/bloc/team_bloc.dart';
import '../../teams/bloc/team_event.dart';
import '../../teams/bloc/team_state.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/task_dropdowns.dart';
import '../widgets/task_edit_assignee_dropdown.dart';
import '../widgets/task_location_map.dart';
import '../widgets/task_timeline.dart';

/// Shows a task, and lets people with permission edit or delete it.
class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({
    super.key,
    required this.task,
    required this.currentUserId,
  });

  final TaskModel task;
  final String currentUserId;

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  /// How long the confetti shows before the page closes.
  static const _celebration = Duration(milliseconds: 1200);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _confetti = ConfettiController(duration: const Duration(seconds: 3));

  late TaskPriority _priority;
  late TaskStatus _status;
  late TaskCategory _category;
  String? _assignedTo;

  bool _isEditing = false;
  bool _showMap = true;

  /// Set while this page waits for its own save or delete.
  bool _isSaving = false;

  TaskModel get _task => widget.task;

  @override
  void initState() {
    super.initState();
    _resetForm();
    // Names come from the team's member list.
    context.read<TeamBloc>().add(LoadTeamMembers(teamId: _task.teamId));
  }

  @override
  void dispose() {
    _confetti.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _titleController.text = _task.title;
    _descriptionController.text = _task.description ?? '';
    _priority = _task.priority;
    _status = _task.status;
    _category = _task.category;
    final assignedTo = _task.assignedTo ?? '';
    _assignedTo = assignedTo.isEmpty ? null : assignedTo;
  }

  UserModel? get _user => switch (context.read<AuthBloc>().state) {
    AuthAuthenticated(:final user) => user,
    _ => null,
  };

  /// Null when nobody is signed in.
  TaskAccess? get _access {
    final user = _user;
    if (user == null) return null;
    return TaskAccess(
      task: _task,
      userId: user.id,
      userRole: user.userRole,
      team: context
          .read<TeamBloc>()
          .state
          .teams
          .where((team) => team.id == _task.teamId)
          .firstOrNull,
    );
  }

  /// Tasks without a location are stored at 0, 0.
  bool get _hasLocation => _task.latitude != 0 || _task.longitude != 0;

  UserModel? _findUser(String userId) {
    final members = context.read<TeamBloc>().state.members;
    return members.where((m) => m.id == userId).firstOrNull ??
        (_user?.id == userId ? _user : null);
  }

  String _nameOf(String userId) => _findUser(userId)?.name ?? userId;

  String _assigneeLabel(AppLocalizations l) {
    final assignedTo = _task.assignedTo ?? '';
    if (assignedTo.isEmpty) return l.unassigned;
    final user = _findUser(assignedTo);
    return user == null
        ? assignedTo
        : '${user.name} (${l.professionName(user.role)})';
  }

  void _startEditing() {
    setState(() {
      _resetForm();
      _isEditing = true;
    });
  }

  void _cancelEditing() => setState(() {
    _resetForm();
    _isEditing = false;
  });

  void _save() {
    final user = _user;
    if (_isSaving || user == null || !_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final unchanged =
        title == _task.title &&
        description == (_task.description ?? '') &&
        _priority == _task.priority &&
        _status == _task.status &&
        _category == _task.category &&
        (_assignedTo ?? '') == (_task.assignedTo ?? '');
    if (unchanged) {
      _cancelEditing();
      return;
    }
    setState(() => _isSaving = true);
    context.read<TaskBloc>().add(
      EditTaskRequested(
        taskId: _task.id,
        userId: user.id,
        userRole: user.userRole.value,
        title: title,
        description: description,
        priority: _priority,
        status: _status,
        category: _category,
        assignedTo: _assignedTo,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteTask),
        content: Text(l.deleteTaskConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(l.delete.toUpperCase()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isSaving = true);
    context.read<TaskBloc>().add(DeleteTaskRequested(taskId: _task.id));
  }

  Future<void> _onTaskState(BuildContext context, TaskState state) async {
    if (!_isSaving) return;
    final l = AppLocalizations.of(context);
    switch (state) {
      case TaskUpdated(:final task) when task.id == _task.id:
        showMessage(context, l.taskUpdated);
        if (task.status == TaskStatus.completed &&
            _task.status != TaskStatus.completed) {
          _confetti.play();
          await Future<void>.delayed(_celebration);
        }
      case TaskDeleted(:final taskId) when taskId == _task.id:
        showMessage(context, l.taskDeleted);
      case TaskError(:final code):
        setState(() => _isSaving = false);
        showError(context, code);
        return;
      default:
        return;
    }
    if (context.mounted) Navigator.of(context).pop();
  }

  void _share() {
    final l = AppLocalizations.of(context);
    Share.share(
      '[Kapok Task]\n'
      '${_task.title}\n'
      '${l.priority}: ${l.taskPriorityName(_task.priority)}\n'
      '${l.statusLabel}: ${l.taskStatusName(_task.status)}\n'
      '${l.category}: ${l.taskCategoryName(_task.category)}\n'
      '${_task.description ?? ''}',
      subject: _task.title,
    );
  }

  void _showHelp() {
    final l = AppLocalizations.of(context);
    HelpOverlay.show(
      context,
      title: l.taskDetails,
      tips: [
        HelpTip(
          icon: Icons.edit,
          title: l.edit,
          description: l.helpEditTaskTip,
        ),
        HelpTip(
          icon: Icons.share,
          title: l.share,
          description: l.helpShareTaskTip,
        ),
        HelpTip(
          icon: Icons.delete,
          title: l.delete,
          description: l.helpDeleteTaskTip,
        ),
        HelpTip(
          icon: Icons.check_circle,
          title: l.completing,
          description: l.helpCompletingTaskTip,
        ),
      ],
    );
  }

  List<Widget> _buildActions(AppLocalizations l) => [
    if (_isEditing) ...[
      TextButton(
        onPressed: _isSaving ? null : _cancelEditing,
        child: Text(l.cancel),
      ),
      TextButton(onPressed: _isSaving ? null : _save, child: Text(l.save)),
    ] else ...[
      IconButton(
        icon: const Icon(Icons.help_outline),
        tooltip: l.help,
        onPressed: _showHelp,
      ),
      IconButton(
        icon: const Icon(Icons.share),
        tooltip: l.shareTask,
        onPressed: _share,
      ),
      if (_access?.canEdit ?? false)
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: l.editTask,
          onPressed: _startEditing,
        ),
      if (_access?.canDelete ?? false)
        IconButton(
          icon: const Icon(Icons.delete),
          tooltip: l.deleteTask,
          onPressed: _isSaving ? null : _confirmDelete,
        ),
    ],
    const KapokLogo(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: theme.appBarTheme.backgroundColor,
            foregroundColor: theme.appBarTheme.foregroundColor,
            title: Text(_isEditing ? l.editTask : l.taskDetails),
            centerTitle: true,
            elevation: 0,
            actions: _buildActions(l),
          ),
          body: BlocListener<TaskBloc, TaskState>(
            listener: _onTaskState,
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  // Hidden while editing to leave room for the form.
                  if (_hasLocation && !_isEditing) _buildMap(constraints),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(key: _formKey, child: _buildFields(context)),
                    ),
                  ),
                  if (_isEditing) _buildSaveButton(context),
                ],
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.orange,
                Colors.pink,
                Colors.purple,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMap(BoxConstraints constraints) {
    final colors = Theme.of(context).colorScheme;
    final toggle = IconButton(
      icon: Icon(_showMap ? Icons.visibility_off : Icons.visibility),
      onPressed: () => setState(() => _showMap = !_showMap),
      style: IconButton.styleFrom(
        backgroundColor: colors.surface.withValues(alpha: 0.9),
        foregroundColor: colors.onSurface,
      ),
    );
    if (!_showMap) {
      return Align(
        alignment: Alignment.topRight,
        child: Padding(padding: const EdgeInsets.all(8), child: toggle),
      );
    }
    return SizedBox(
      height: constraints.maxHeight / 2,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(child: TaskLocationMap(task: _task)),
          Positioned(top: 8, right: 8, child: toggle),
        ],
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            AppLocalizations.of(context).save.toUpperCase(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildFields(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final readOnlyFill = colors.surfaceContainerHighest;
    final fill = _isEditing ? colors.surface : readOnlyFill;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        TextFormField(
          controller: _titleController,
          enabled: _isEditing,
          decoration: outlinedField(
            context,
            label: l.titleLabel,
            icon: Icons.title,
            fillColor: fill,
          ),
          validator: (value) {
            final title = value?.trim() ?? '';
            if (title.isEmpty) return l.pleaseEnterATitle;
            return title.length > 100 ? l.titleTooLong : null;
          },
        ),
        TextFormField(
          controller: _descriptionController,
          enabled: _isEditing,
          maxLines: 3,
          decoration: outlinedField(
            context,
            label: l.description,
            icon: Icons.description,
            fillColor: fill,
          ),
          validator: (value) =>
              (value?.length ?? 0) > 500 ? l.descriptionTooLong : null,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            TextFormField(
              initialValue: _task.address,
              enabled: false,
              decoration: outlinedField(
                context,
                label: l.location,
                icon: Icons.location_on,
                fillColor: readOnlyFill,
              ),
            ),
            if (_hasLocation)
              Text(
                l.coordinatesValue(
                  '${_task.latitude.toStringAsFixed(6)}, '
                  '${_task.longitude.toStringAsFixed(6)}',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
          ],
        ),
        TaskStatusDropdown(
          value: _status,
          fillColor: fill,
          options: [
            for (final status in TaskStatus.values)
              if (status == _task.status ||
                  !_isEditing ||
                  (_access?.allowsStep(status) ?? false))
                status,
          ],
          onChanged: _isEditing
              ? (value) => setState(() => _status = value)
              : null,
        ),
        TaskCategoryDropdown(
          value: _category,
          fillColor: fill,
          onChanged: _isEditing
              ? (value) => setState(() => _category = value)
              : null,
        ),
        TaskPriorityDropdown(
          value: _priority,
          icon: Icons.priority_high,
          fillColor: fill,
          onChanged: _isEditing
              ? (value) => setState(() => _priority = value)
              : null,
        ),
        BlocBuilder<TeamBloc, TeamState>(
          builder: (context, state) {
            final label = _assigneeLabel(l);
            if (!_isEditing) {
              return TextFormField(
                // initialValue is read once, so rebuild when the name loads.
                key: ValueKey(label),
                initialValue: label,
                enabled: false,
                decoration: outlinedField(
                  context,
                  label: l.assignedTo,
                  icon: Icons.person,
                  fillColor: readOnlyFill,
                ),
              );
            }
            final members = state.membersOf(_task.teamId);
            return TaskEditAssigneeDropdown(
              // Team members can only assign tasks to themselves.
              members: _access?.isManager ?? false
                  ? members
                  : members.where((m) => m.id == _user?.id).toList(),
              value: _assignedTo,
              valueLabel: label,
              onChanged: (value) => setState(() => _assignedTo = value),
            );
          },
        ),
        BlocBuilder<TeamBloc, TeamState>(
          builder: (context, _) => TaskTimeline(task: _task, nameOf: _nameOf),
        ),
      ],
    );
  }
}
