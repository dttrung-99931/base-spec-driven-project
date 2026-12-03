import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_getx_base/shared/models/accept_criterion.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/recurrence/recurrence_rule.dart';

part 'goal_item_model.freezed.dart';

@freezed
abstract class GoalItemModel with _$GoalItemModel {
  const factory GoalItemModel({
    required String id,
    required String goalId,
    String? parentId,
    required ItemType type,
    required String name,
    @Default('') String description,
    /// Checklist under a task. Ignored for sub-goals.
    @Default([]) List<AcceptCriterion> acceptCriteria,
    required ItemStatus status,
    required String date,
    String? endDate,
    required String startTime,
    required int durationMinutes,
    @Default(0) int elapsedSeconds,
    DateTime? startedAt,
    String? color,
    /// Shared id for recurring task copies; null = non-recurring.
    String? seriesId,
    RecurrenceRule? recurrenceRule,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
    /// Relative start on the plan-draft day/hour axis (minutes from origin).
    @Default(0) int draftStartOffsetMinutes,
  }) = _GoalItemModel;
}
