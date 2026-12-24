import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/enums/task_status.dart';
import '../../core/enums/task_priority.dart';
import '../../core/enums/task_category.dart';
import '../../core/utils/json_map.dart';

part 'task_model.g.dart';

/// Marks a copyWith argument that wasn't passed, as opposed to passed as null.
const Object _unset = Object();

GeoPoint _geoFromJson(dynamic value) => switch (value) {
  final GeoPoint point => point,
  final Map map => GeoPoint(
    (map['latitude'] as num).toDouble(),
    (map['longitude'] as num).toDouble(),
  ),
  _ => const GeoPoint(0, 0),
};

Map<String, double> _geoToJson(GeoPoint point) => {
  'latitude': point.latitude,
  'longitude': point.longitude,
};

TaskStatus _statusFromJson(dynamic v) =>
    TaskStatus.fromString(v as String? ?? 'pending');
String _statusToJson(TaskStatus v) => v.value;

TaskPriority _priorityFromJson(dynamic v) =>
    TaskPriority.fromString(v as String? ?? 'medium');
String _priorityToJson(TaskPriority v) => v.value;

TaskCategory _categoryFromJson(dynamic v) =>
    TaskCategory.fromString(v as String? ?? 'other');
String _categoryToJson(TaskCategory v) => v.value;

@JsonSerializable()
class TaskModel {
  final String id;
  final String title; // Required, max 100 chars
  final String? description; // Optional, max 500 chars
  final String createdBy; // userId of creator
  final String? assignedTo; // userId or null for unassigned
  final String teamId; // Required, foreign key to team
  @JsonKey(fromJson: _geoFromJson, toJson: _geoToJson)
  final GeoPoint geoLocation; // Required, latitude and longitude
  final String? address; // Human-readable address, auto-reverse-geocoded
  @JsonKey(fromJson: _statusFromJson, toJson: _statusToJson)
  final TaskStatus status; // Enum: Pending, InProgress, Completed
  @JsonKey(fromJson: _priorityFromJson, toJson: _priorityToJson)
  final TaskPriority priority; // Enum: Low, Medium, High
  @JsonKey(fromJson: _categoryFromJson, toJson: _categoryToJson)
  final TaskCategory category; // Enum: Medical, Engineering, etc.
  final DateTime? dueDate; // Optional
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt; // Nullable, set when status becomes Completed
  final List<Map<String, dynamic>> statusHistory; // Status change history

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.createdBy,
    this.assignedTo,
    required this.teamId,
    required this.geoLocation,
    this.address,
    required this.status,
    required this.priority,
    this.category = TaskCategory.other,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.statusHistory = const [],
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(deepCastMap(json));

  Map<String, dynamic> toJson() => _$TaskModelToJson(this);

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    GeoPoint geoPoint;
    if (data['geoLocation'] is GeoPoint) {
      geoPoint = data['geoLocation'] as GeoPoint;
    } else if (data['geoLocation'] is Map) {
      final geo = data['geoLocation'] as Map;
      geoPoint = GeoPoint(
        (geo['latitude'] as num).toDouble(),
        (geo['longitude'] as num).toDouble(),
      );
    } else {
      // Fallback to latitude/longitude fields for backward compatibility
      geoPoint = GeoPoint(
        (data['latitude'] as num?)?.toDouble() ?? 0.0,
        (data['longitude'] as num?)?.toDouble() ?? 0.0,
      );
    }

    return TaskModel(
      id: doc.id,
      title: data['title'] as String? ?? (data['taskName'] as String?) ?? '',
      description:
          data['description'] as String? ??
          (data['taskDescription'] as String?),
      createdBy: data['createdBy'] as String? ?? '',
      assignedTo: data['assignedTo'] as String?,
      teamId: data['teamId'] as String? ?? '',
      geoLocation: geoPoint,
      address: data['address'] as String?,
      status: TaskStatus.fromString(data['status'] as String? ?? 'pending'),
      priority: TaskPriority.fromString(
        data['priority'] as String? ?? 'medium',
      ),
      category: TaskCategory.fromString(data['category'] as String? ?? 'other'),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      statusHistory:
          (data['statusHistory'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      if (description != null) 'description': description,
      'createdBy': createdBy,
      if (assignedTo != null) 'assignedTo': assignedTo,
      'teamId': teamId,
      'geoLocation': geoLocation,
      if (address != null) 'address': address,
      'status': status.value,
      'priority': priority.value,
      'category': category.value,
      if (dueDate != null) 'dueDate': Timestamp.fromDate(dueDate!),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      'statusHistory': statusHistory,
    };
  }

  /// Fields to write when updating an existing document. Unlike [toFirestore],
  /// cleared fields are deleted (update() leaves omitted fields unchanged),
  /// and fields that never change after creation are left out.
  Map<String, dynamic> toFirestoreUpdate() {
    return {
      'title': title,
      'description': description ?? FieldValue.delete(),
      'assignedTo': assignedTo ?? FieldValue.delete(),
      'geoLocation': geoLocation,
      'address': address ?? FieldValue.delete(),
      'status': status.value,
      'priority': priority.value,
      'category': category.value,
      'dueDate': dueDate != null
          ? Timestamp.fromDate(dueDate!)
          : FieldValue.delete(),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : FieldValue.delete(),
      'statusHistory': statusHistory,
    };
  }

  /// Omitted fields keep their value; nullable fields can be cleared by
  /// passing null.
  TaskModel copyWith({
    String? id,
    String? title,
    Object? description = _unset,
    String? createdBy,
    Object? assignedTo = _unset,
    String? teamId,
    GeoPoint? geoLocation,
    Object? address = _unset,
    TaskStatus? status,
    TaskPriority? priority,
    TaskCategory? category,
    Object? dueDate = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? completedAt = _unset,
    List<Map<String, dynamic>>? statusHistory,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: identical(assignedTo, _unset)
          ? this.assignedTo
          : assignedTo as String?,
      teamId: teamId ?? this.teamId,
      geoLocation: geoLocation ?? this.geoLocation,
      address: identical(address, _unset) ? this.address : address as String?,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      dueDate: identical(dueDate, _unset) ? this.dueDate : dueDate as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  /// Get latitude from geoLocation
  double get latitude => geoLocation.latitude;

  /// Get longitude from geoLocation
  double get longitude => geoLocation.longitude;

  /// Check if task is overdue
  bool get isOverdue {
    if (dueDate == null || status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskModel &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.createdBy == createdBy &&
        other.assignedTo == assignedTo &&
        other.teamId == teamId &&
        other.geoLocation == geoLocation &&
        other.address == address &&
        other.status == status &&
        other.priority == priority &&
        other.category == category &&
        other.dueDate == dueDate &&
        other.updatedAt == updatedAt &&
        other.completedAt == completedAt &&
        other.statusHistory.length == statusHistory.length;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    assignedTo,
    teamId,
    status,
    priority,
    category,
    dueDate,
    updatedAt,
  );

  @override
  String toString() {
    return 'TaskModel(id: $id, title: $title, status: ${status.value}, priority: ${priority.value}, teamId: $teamId)';
  }
}
