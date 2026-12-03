import 'package:freezed_annotation/freezed_annotation.dart';

part 'recurrence_rule.freezed.dart';

enum RecurrenceUnit { minute, hour, day }

enum RecurrenceDayScope { everyDay, workingDays, selectedWeekdays }

@freezed
abstract class RecurrenceRule with _$RecurrenceRule {
  const factory RecurrenceRule({
    @Default(1) int every,
    @Default(RecurrenceUnit.day) RecurrenceUnit unit,
    @Default(RecurrenceDayScope.everyDay) RecurrenceDayScope dayScope,
    /// Weekday numbers matching [DateTime.weekday] (1 = Mon … 7 = Sun).
    @Default([]) List<int> selectedWeekdays,
  }) = _RecurrenceRule;
}
