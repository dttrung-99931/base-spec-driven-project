import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';

class WorkingCalendarConfigDto {
  final String id;
  final String? userId;
  final List<int> workingDays;
  final String dayStartTime;
  final String dayEndTime;
  final int breakBetweenTasksMinutes;
  final int defaultTaskEstimatedMinutes;
  final int defaultSubGoalEstimatedDays;
  final SoundMode soundMode;
  final bool notificationsEnabled;
  final bool allowTimeOverlap;
  final String updatedAt;
  final bool isDirty;

  const WorkingCalendarConfigDto({
    required this.id,
    this.userId,
    required this.workingDays,
    required this.dayStartTime,
    required this.dayEndTime,
    required this.breakBetweenTasksMinutes,
    required this.defaultTaskEstimatedMinutes,
    required this.defaultSubGoalEstimatedDays,
    required this.soundMode,
    required this.notificationsEnabled,
    required this.allowTimeOverlap,
    required this.updatedAt,
    required this.isDirty,
  });

  factory WorkingCalendarConfigDto.fromMap(Map<dynamic, dynamic> map) {
    return WorkingCalendarConfigDto(
      id: map['id'] as String,
      userId: map['userId'] as String?,
      workingDays:
          (map['workingDays'] as List<dynamic>).map((e) => e as int).toList(),
      dayStartTime: map['dayStartTime'] as String,
      dayEndTime: map['dayEndTime'] as String,
      breakBetweenTasksMinutes: map['breakBetweenTasksMinutes'] as int,
      defaultTaskEstimatedMinutes: map['defaultTaskEstimatedMinutes'] as int,
      defaultSubGoalEstimatedDays: map['defaultSubGoalEstimatedDays'] as int,
      soundMode: _parseSoundMode(map),
      notificationsEnabled: map['notificationsEnabled'] as bool,
      allowTimeOverlap: (map['allowTimeOverlap'] as bool?) ?? true,
      updatedAt: map['updatedAt'] as String,
      isDirty: (map['isDirty'] as bool?) ?? true,
    );
  }

  factory WorkingCalendarConfigDto.fromModel(WorkingCalendarConfigModel model) {
    return WorkingCalendarConfigDto(
      id: model.id,
      userId: model.userId,
      workingDays: model.workingDays,
      dayStartTime: model.dayStartTime,
      dayEndTime: model.dayEndTime,
      breakBetweenTasksMinutes: model.breakBetweenTasksMinutes,
      defaultTaskEstimatedMinutes: model.defaultTaskEstimatedMinutes,
      defaultSubGoalEstimatedDays: model.defaultSubGoalEstimatedDays,
      soundMode: model.soundMode,
      notificationsEnabled: model.notificationsEnabled,
      allowTimeOverlap: model.allowTimeOverlap,
      updatedAt: model.updatedAt.toIso8601String(),
      isDirty: model.isDirty,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'workingDays': workingDays,
      'dayStartTime': dayStartTime,
      'dayEndTime': dayEndTime,
      'breakBetweenTasksMinutes': breakBetweenTasksMinutes,
      'defaultTaskEstimatedMinutes': defaultTaskEstimatedMinutes,
      'defaultSubGoalEstimatedDays': defaultSubGoalEstimatedDays,
      'soundMode': soundMode.name,
      'notificationsEnabled': notificationsEnabled,
      'allowTimeOverlap': allowTimeOverlap,
      'updatedAt': updatedAt,
      'isDirty': isDirty,
    };
  }

  WorkingCalendarConfigModel toModel() {
    return WorkingCalendarConfigModel(
      id: id,
      userId: userId,
      workingDays: workingDays,
      dayStartTime: dayStartTime,
      dayEndTime: dayEndTime,
      breakBetweenTasksMinutes: breakBetweenTasksMinutes,
      defaultTaskEstimatedMinutes: defaultTaskEstimatedMinutes,
      defaultSubGoalEstimatedDays: defaultSubGoalEstimatedDays,
      soundMode: soundMode,
      notificationsEnabled: notificationsEnabled,
      allowTimeOverlap: allowTimeOverlap,
      updatedAt: DateTime.parse(updatedAt),
      isDirty: isDirty,
    );
  }

  /// Prefer [soundMode]; fall back to legacy [soundEnabled] bool.
  static SoundMode _parseSoundMode(Map<dynamic, dynamic> map) {
    final raw = map['soundMode'] as String?;
    if (raw != null) {
      return SoundMode.values.firstWhere(
        (value) => value.name == raw,
        orElse: () => SoundMode.sound,
      );
    }
    final legacyEnabled = map['soundEnabled'] as bool?;
    if (legacyEnabled == false) return SoundMode.silent;
    return SoundMode.sound;
  }
}
