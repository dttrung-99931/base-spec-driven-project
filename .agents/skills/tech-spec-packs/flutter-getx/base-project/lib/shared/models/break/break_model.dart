import 'package:freezed_annotation/freezed_annotation.dart';

part 'break_model.freezed.dart';

/// Default fill — same slate as the hour-calendar past band (rendered translucent).
const kDefaultBreakColor = '#f4f5f710';

@freezed
abstract class BreakModel with _$BreakModel {
  const factory BreakModel({
    required String id,
    required String name,
    @Default('') String description,
    required String startTime,
    required int durationMinutes,
    @Default(kDefaultBreakColor) String color,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BreakModel;
}
