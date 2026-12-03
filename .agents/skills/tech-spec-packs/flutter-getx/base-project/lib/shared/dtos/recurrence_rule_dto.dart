import 'package:flutter_getx_base/shared/models/recurrence/recurrence_rule.dart';

class RecurrenceRuleDto {
  final int every;
  final String unit;
  final String dayScope;
  final List<int> selectedWeekdays;

  const RecurrenceRuleDto({
    required this.every,
    required this.unit,
    required this.dayScope,
    required this.selectedWeekdays,
  });

  factory RecurrenceRuleDto.fromMap(Map<dynamic, dynamic> map) {
    return RecurrenceRuleDto(
      every: (map['every'] as int?) ?? 1,
      unit: (map['unit'] as String?) ?? RecurrenceUnit.day.name,
      dayScope:
          (map['dayScope'] as String?) ?? RecurrenceDayScope.everyDay.name,
      selectedWeekdays: (map['selectedWeekdays'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
    );
  }

  factory RecurrenceRuleDto.fromModel(RecurrenceRule model) {
    return RecurrenceRuleDto(
      every: model.every,
      unit: model.unit.name,
      dayScope: model.dayScope.name,
      selectedWeekdays: model.selectedWeekdays,
    );
  }

  Map<String, dynamic> toMap() => {
        'every': every,
        'unit': unit,
        'dayScope': dayScope,
        'selectedWeekdays': selectedWeekdays,
      };

  RecurrenceRule toModel() => RecurrenceRule(
        every: every < 1 ? 1 : every,
        unit: RecurrenceUnit.values.firstWhere(
          (value) => value.name == unit,
          orElse: () => RecurrenceUnit.day,
        ),
        dayScope: RecurrenceDayScope.values.firstWhere(
          (value) => value.name == dayScope,
          orElse: () => RecurrenceDayScope.everyDay,
        ),
        selectedWeekdays: selectedWeekdays,
      );
}
