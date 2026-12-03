import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_getx_base/shared/models/break/break_model.dart';

part 'resolved_break.freezed.dart';

/// A break as it appears on a specific calendar day (template ± exception).
@freezed
abstract class ResolvedBreak with _$ResolvedBreak {
  const factory ResolvedBreak({
    required String breakId,
    required String date,
    required String name,
    required String description,
    required String startTime,
    required int durationMinutes,
    required String color,
    /// True when this day has an exception (edit or delete).
    @Default(false) bool hasException,
  }) = _ResolvedBreak;

  factory ResolvedBreak.fromTemplate(BreakModel template, String date) {
    return ResolvedBreak(
      breakId: template.id,
      date: date,
      name: template.name,
      description: template.description,
      startTime: template.startTime,
      durationMinutes: template.durationMinutes,
      color: template.color,
    );
  }
}
