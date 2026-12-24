import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/enums/task_category.dart';
import '../../../core/enums/task_priority.dart';
import '../../../core/enums/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/field_decoration.dart';
import '../../../data/models/user_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../teams/bloc/team_bloc.dart';
import '../../teams/bloc/team_event.dart';
import '../../teams/bloc/team_state.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import 'new_task_assignee_dropdown.dart';
import 'task_dropdowns.dart';

typedef TaskLocation = ({double latitude, double longitude});

/// The form on the sheet above the create-task map. The page owns the
/// location, since it can come from the map or the address field.
class CreateTaskForm extends StatefulWidget {
  const CreateTaskForm({
    super.key,
    required this.scrollController,
    required this.addressController,
    required this.location,
    required this.onSearchAddress,
  });

  final ScrollController scrollController;
  final TextEditingController addressController;
  final TaskLocation? location;
  final VoidCallback onSearchAddress;

  @override
  State<CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<CreateTaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  TaskCategory _category = TaskCategory.other;
  String? _teamId;
  String? _assignedTo;

  @override
  void initState() {
    super.initState();
    _selectFirstTeam(context.read<TeamBloc>().state);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _selectFirstTeam(TeamState state) {
    if (_teamId == null && state.teams.isNotEmpty) {
      _selectTeam(state.teams.first.id);
    }
  }

  void _selectTeam(String teamId) {
    _teamId = teamId;
    _assignedTo = null;
    context.read<TeamBloc>().add(LoadTeamMembers(teamId: teamId));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final location = widget.location;
    if (location == null) {
      showMessage(context, l.selectLocationOnMapOrAddress);
      return;
    }
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    context.read<TaskBloc>().add(
      CreateTaskRequested(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
        category: _category,
        teamId: _teamId!,
        assignedTo: _assignedTo,
        latitude: location.latitude,
        longitude: location.longitude,
        address: widget.addressController.text,
        createdBy: auth.user.id,
      ),
    );
  }

  /// Team members can only assign tasks to themselves.
  List<UserModel> _assignableMembers(TeamState state) {
    final members = state.membersOf(_teamId!);
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated &&
        auth.user.userRole == UserRole.teamMember) {
      return members.where((m) => m.id == auth.user.id).toList();
    }
    return members;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const gap = SizedBox(height: 16);

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.createNewTask,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _titleController,
              decoration: outlinedField(
                context,
                label: l.taskTitle,
                hint: l.enterTaskTitle,
                icon: Icons.title_outlined,
              ),
              validator: (value) {
                final title = value?.trim() ?? '';
                if (title.isEmpty) return l.pleaseEnterATaskTitle;
                return title.length > 100 ? l.titleTooLong : null;
              },
            ),
            gap,
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: outlinedField(
                context,
                label: l.taskDescription,
                hint: l.enterTaskDescriptionOptional,
                icon: Icons.description_outlined,
              ),
              validator: (value) =>
                  (value?.length ?? 0) > 500 ? l.descriptionTooLong : null,
            ),
            gap,
            _buildAddressField(context),
            if (widget.location case final location?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.coordinatesValue(
                    '${location.latitude.toStringAsFixed(6)}, '
                    '${location.longitude.toStringAsFixed(6)}',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            gap,
            BlocConsumer<TeamBloc, TeamState>(
              listener: (context, state) =>
                  setState(() => _selectFirstTeam(state)),
              builder: (context, state) => _buildTeamFields(context, state),
            ),
            gap,
            TaskCategoryDropdown(
              value: _category,
              onChanged: (value) => setState(() => _category = value),
            ),
            gap,
            TaskPriorityDropdown(
              value: _priority,
              icon: Icons.priority_high_outlined,
              onChanged: (value) => setState(() => _priority = value),
            ),
            const SizedBox(height: 24),
            BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) => _SubmitButton(
                isBusy: state is TaskLoading,
                onPressed: _submit,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.doNotEnterPersonalNamesNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: widget.addressController,
            decoration: outlinedField(
              context,
              label: l.location,
              hint: l.addressOrCoordinates,
              icon: Icons.location_on_outlined,
            ),
            onFieldSubmitted: (_) => widget.onSearchAddress(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: widget.onSearchAddress,
          tooltip: l.searchAddress,
          style: IconButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildTeamFields(BuildContext context, TeamState state) {
    final l = AppLocalizations.of(context);
    final knownTeam = state.teams.any((team) => team.id == _teamId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: knownTeam ? _teamId : null,
          decoration: outlinedField(
            context,
            label: l.teamRequired,
            hint: l.selectATeam,
            icon: Icons.group,
          ),
          items: [
            for (final team in state.teams)
              DropdownMenuItem(value: team.id, child: Text(team.teamName)),
          ],
          onChanged: (teamId) => setState(() => _selectTeam(teamId!)),
          validator: (value) => value == null ? l.pleaseSelectATeam : null,
        ),
        const SizedBox(height: 16),
        if (knownTeam)
          NewTaskAssigneeDropdown(
            members: _assignableMembers(state),
            category: _category,
            value: _assignedTo,
            onChanged: (value) => setState(() => _assignedTo = value),
          )
        else
          const _SelectTeamFirst(),
      ],
    );
  }
}

class _SelectTeamFirst extends StatelessWidget {
  const _SelectTeamFirst();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context).selectTeamFirstToAssign,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.isBusy, required this.onPressed});

  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ElevatedButton(
      onPressed: isBusy ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isBusy
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              AppLocalizations.of(context).createTask,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
    );
  }
}
