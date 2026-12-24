import '../../data/models/task_model.dart';
import '../../data/models/team_model.dart';
import '../../data/models/user_model.dart';

/// A change to send to the server, now or once the device is back online.
///
/// Only changes that are safe to apply late can be expressed here. Joining,
/// leaving, deleting or transferring a team, removing members and changing
/// roles depend on the server's current state, so they require a connection.
class SyncOperation {
  SyncOperation._(this.name, this.payload);

  SyncOperation.createTask(TaskModel task)
    : this._('create_task', {'data': task.toJson()});

  SyncOperation.updateTask(TaskModel task)
    : this._('update_task', {'data': task.toJson()});

  SyncOperation.deleteTask({required String taskId, required String teamId})
    : this._('delete_task', {'taskId': taskId, 'teamId': teamId});

  SyncOperation.createTeam(TeamModel team)
    : this._('create_team', {'data': team.toJson()});

  SyncOperation.updateTeam(TeamModel team)
    : this._('update_team', {'data': team.toJson()});

  SyncOperation.updateProfile(UserModel user)
    : this._('update_profile', {'data': user.toJson()});

  /// Reads a stored entry. Operation names from builds before 1.0.0+6 are
  /// mapped to their current name.
  factory SyncOperation.fromStored(Map<String, dynamic> stored) {
    final name = switch (stored['operation']) {
      'create' => 'create_task',
      'update' => 'update_task',
      'delete' || 'delete_task_and_update_team' => 'delete_task',
      final String other => other,
      _ => throw const FormatException('Queued change has no operation'),
    };
    return SyncOperation._(name, stored);
  }

  final String name;
  final Map<String, dynamic> payload;

  Map<String, dynamic> get data {
    final data = payload['data'];
    if (data is Map<String, dynamic>) return data;
    throw FormatException('Queued $name has no data');
  }

  String get taskId {
    final id = payload['taskId'];
    if (id is String && id.isNotEmpty) return id;
    throw FormatException('Queued $name has no task ID');
  }

  String get teamId => payload['teamId'] as String? ?? '';

  /// Task or team title for showing a failed change to the user.
  String? get label =>
      (payload['data'] as Map?)?['title'] as String? ??
      (payload['data'] as Map?)?['teamName'] as String?;

  Map<String, dynamic> toStored() => {
    ...payload,
    'operation': name,
    'timestamp': DateTime.now().toIso8601String(),
  };
}
