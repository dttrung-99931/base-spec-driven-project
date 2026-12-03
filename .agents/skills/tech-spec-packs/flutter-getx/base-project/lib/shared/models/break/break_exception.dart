import 'package:freezed_annotation/freezed_annotation.dart';

part 'break_exception.freezed.dart';

/// Per-day override of a [BreakModel] template.
@freezed
abstract class BreakException with _$BreakException {
  const factory BreakException({
    required String id,
    required String breakId,
    /// YYYY-MM-DD
    required String date,
    @Default(false) bool deleted,
    String? name,
    String? description,
    String? startTime,
    int? durationMinutes,
    String? color,
    required DateTime updatedAt,
  }) = _BreakException;
}
