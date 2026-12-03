import 'package:freezed_annotation/freezed_annotation.dart';

part 'accept_criterion.freezed.dart';

@freezed
abstract class AcceptCriterion with _$AcceptCriterion {
  const factory AcceptCriterion({
    required String id,
    @Default('') String text,
    @Default(false) bool completed,
  }) = _AcceptCriterion;
}
