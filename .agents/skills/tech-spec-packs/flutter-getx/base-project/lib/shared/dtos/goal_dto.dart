import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_model.dart';

class GoalDto {
  final String id;
  final String? userId;
  final String name;
  final String description;
  final String status;
  final String estimationType;
  final int? estimatedDays;
  final int? estimatedHours;
  final int? estimatedMinutes;
  final String? startDate;
  final String? endDate;
  final String startTime;
  final String endTime;
  final String color;
  final String category;
  final String createdAt;
  final String updatedAt;
  final bool isDirty;
  final bool isDrafting;
  final bool isDaily;

  const GoalDto({
    required this.id,
    this.userId,
    required this.name,
    required this.description,
    required this.status,
    required this.estimationType,
    this.estimatedDays,
    this.estimatedHours,
    this.estimatedMinutes,
    this.startDate,
    this.endDate,
    this.startTime = '08:00',
    this.endTime = '23:00',
    required this.color,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.isDirty,
    this.isDrafting = false,
    this.isDaily = false,
  });

  factory GoalDto.fromMap(Map<dynamic, dynamic> map) {
    return GoalDto(
      id: map['id'] as String,
      userId: map['userId'] as String?,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      status: map['status'] as String,
      estimationType: map['estimationType'] as String,
      estimatedDays: map['estimatedDays'] as int?,
      estimatedHours: map['estimatedHours'] as int?,
      estimatedMinutes: map['estimatedMinutes'] as int?,
      startDate: map['startDate'] as String?,
      endDate: map['endDate'] as String?,
      startTime: (map['startTime'] as String?) ?? '08:00',
      endTime: (map['endTime'] as String?) ?? '23:00',
      color: (map['color'] as String?) ?? '#6366f1',
      category: (map['category'] as String?) ?? 'General',
      createdAt: map['createdAt'] as String,
      updatedAt: map['updatedAt'] as String,
      isDirty: (map['isDirty'] as bool?) ?? true,
      isDrafting: (map['isDrafting'] as bool?) ?? false,
      isDaily: (map['isDaily'] as bool?) ?? false,
    );
  }

  factory GoalDto.fromModel(GoalModel model) {
    return GoalDto(
      id: model.id,
      userId: model.userId,
      name: model.name,
      description: model.description,
      status: model.status.name,
      estimationType: model.estimationType.name,
      estimatedDays: model.estimatedDays,
      estimatedHours: model.estimatedHours,
      estimatedMinutes: model.estimatedMinutes,
      startDate: model.startDate,
      endDate: model.endDate,
      startTime: model.startTime,
      endTime: model.endTime,
      color: model.color,
      category: model.category,
      createdAt: model.createdAt.toIso8601String(),
      updatedAt: model.updatedAt.toIso8601String(),
      isDirty: model.isDirty,
      isDrafting: model.isDrafting,
      isDaily: model.isDaily,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'status': status,
      'estimationType': estimationType,
      'estimatedDays': estimatedDays,
      'estimatedHours': estimatedHours,
      'estimatedMinutes': estimatedMinutes,
      'startDate': startDate,
      'endDate': endDate,
      'startTime': startTime,
      'endTime': endTime,
      'color': color,
      'category': category,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isDirty': isDirty,
      'isDrafting': isDrafting,
      'isDaily': isDaily,
    };
  }

  GoalModel toModel() {
    return GoalModel(
      id: id,
      userId: userId,
      name: name,
      description: description,
      status: _statusFromRaw(status),
      estimationType: EstimationType.values.byName(estimationType),
      estimatedDays: estimatedDays,
      estimatedHours: estimatedHours,
      estimatedMinutes: estimatedMinutes,
      startDate: startDate,
      endDate: endDate,
      startTime: startTime,
      endTime: endTime,
      color: color,
      category: category,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      isDirty: isDirty,
      isDrafting: isDrafting,
      isDaily: isDaily,
    );
  }

  /// Maps legacy Hive status strings onto the new enum.
  static GoalStatus _statusFromRaw(String raw) {
    switch (raw) {
      case 'active':
        return GoalStatus.active;
      case 'inactive':
      case 'cancelled':
        return GoalStatus.inactive;
      case 'completed':
      case 'doing':
      case 'ready':
      case 'draft':
        return GoalStatus.active;
      default:
        return GoalStatus.active;
    }
  }
}
