// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskModel _$TaskModelFromJson(Map<String, dynamic> json) => TaskModel(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  createdBy: json['createdBy'] as String,
  assignedTo: json['assignedTo'] as String?,
  teamId: json['teamId'] as String,
  geoLocation: _geoFromJson(json['geoLocation']),
  address: json['address'] as String?,
  status: _statusFromJson(json['status']),
  priority: _priorityFromJson(json['priority']),
  category: json['category'] == null
      ? TaskCategory.other
      : _categoryFromJson(json['category']),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  statusHistory:
      (json['statusHistory'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
      const [],
);

Map<String, dynamic> _$TaskModelToJson(TaskModel instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'createdBy': instance.createdBy,
  'assignedTo': instance.assignedTo,
  'teamId': instance.teamId,
  'geoLocation': _geoToJson(instance.geoLocation),
  'address': instance.address,
  'status': _statusToJson(instance.status),
  'priority': _priorityToJson(instance.priority),
  'category': _categoryToJson(instance.category),
  'dueDate': instance.dueDate?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'statusHistory': instance.statusHistory,
};
