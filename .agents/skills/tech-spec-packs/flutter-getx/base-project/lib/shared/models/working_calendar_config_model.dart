import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';

part 'working_calendar_config_model.freezed.dart';

@freezed
abstract class WorkingCalendarConfigModel with _$WorkingCalendarConfigModel {
  const factory WorkingCalendarConfigModel({
    required String id,
    String? userId,
    @Default([1, 2, 3, 4, 5]) List<int> workingDays,
    @Default('08:00') String dayStartTime,
    @Default('23:00') String dayEndTime,
    @Default(15) int breakBetweenTasksMinutes,
    @Default(45) int defaultTaskEstimatedMinutes,
    @Default(2) int defaultSubGoalEstimatedDays,
    @Default(SoundMode.sound) SoundMode soundMode,
    @Default(true) bool notificationsEnabled,
    /// When false, tasks/sub-goals on the same day cannot share overlapping time.
    @Default(true) bool allowTimeOverlap,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
  }) = _WorkingCalendarConfigModel;
}
