import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';

part 'goal_model.freezed.dart';

@freezed
abstract class GoalModel with _$GoalModel {
  const factory GoalModel({
    required String id,
    String? userId,
    required String name,
    @Default('') String description,
    required GoalStatus status,
    required EstimationType estimationType,
    int? estimatedDays,
    int? estimatedHours,
    int? estimatedMinutes,
    String? startDate,
    String? endDate,
    /// Clock time on [startDate], e.g. `08:00` (matches default day start).
    @Default('08:00') String startTime,
    /// Clock time on [endDate], e.g. `23:00` (matches default day end).
    @Default('23:00') String endTime,
    @Default('#6366f1') String color,
    @Default('General') String category,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
    /// True while the user is structuring the plan before Create schedule.
    @Default(false) bool isDrafting,
    /// Singleton container for standalone day-scoped tasks/sub-goals.
    @Default(false) bool isDaily,
  }) = _GoalModel;
}
