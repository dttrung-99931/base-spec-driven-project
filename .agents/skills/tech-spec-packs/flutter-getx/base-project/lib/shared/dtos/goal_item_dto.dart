import 'package:flutter_getx_base/shared/dtos/accept_criterion_dto.dart';
import 'package:flutter_getx_base/shared/dtos/recurrence_rule_dto.dart';
import 'package:flutter_getx_base/shared/models/accept_criterion.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';
import 'package:flutter_getx_base/shared/models/recurrence/recurrence_rule.dart';

class GoalItemDto {
  final String id;
  final String goalId;
  final String? parentId;
  final String type;
  final String name;
  final String description;
  final List<Map<String, dynamic>> acceptCriteria;
  final String status;
  final String date;
  final String? endDate;
  final String startTime;
  final int durationMinutes;
  final int elapsedSeconds;
  final String? startedAt;
  final String? color;
  final String? seriesId;
  final Map<String, dynamic>? recurrenceRule;
  final String createdAt;
  final String updatedAt;
  final bool isDirty;
  final int draftStartOffsetMinutes;

  const GoalItemDto({
    required this.id,
    required this.goalId,
    this.parentId,
    required this.type,
    required this.name,
    required this.description,
    this.acceptCriteria = const [],
    required this.status,
    required this.date,
    this.endDate,
    required this.startTime,
    required this.durationMinutes,
    required this.elapsedSeconds,
    this.startedAt,
    this.color,
    this.seriesId,
    this.recurrenceRule,
    required this.createdAt,
    required this.updatedAt,
    required this.isDirty,
    this.draftStartOffsetMinutes = 0,
  });

  static List<Map<String, dynamic>> _criteriaFromRaw(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          AcceptCriterionDto.fromMap(entry).toMap(),
    ];
  }

  factory GoalItemDto.fromMap(Map<dynamic, dynamic> map) {
    final ruleRaw = map['recurrenceRule'];
    return GoalItemDto(
      id: map['id'] as String,
      goalId: map['goalId'] as String,
      parentId: map['parentId'] as String?,
      type: map['type'] as String,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      acceptCriteria: _criteriaFromRaw(map['acceptCriteria']),
      status: map['status'] as String,
      date: map['date'] as String,
      endDate: map['endDate'] as String?,
      startTime: map['startTime'] as String,
      durationMinutes: map['durationMinutes'] as int,
      elapsedSeconds: (map['elapsedSeconds'] as int?) ?? 0,
      startedAt: map['startedAt'] as String?,
      color: map['color'] as String?,
      seriesId: map['seriesId'] as String?,
      recurrenceRule: ruleRaw is Map
          ? Map<String, dynamic>.from(ruleRaw)
          : null,
      createdAt: map['createdAt'] as String,
      updatedAt: map['updatedAt'] as String,
      isDirty: (map['isDirty'] as bool?) ?? true,
      draftStartOffsetMinutes: (map['draftStartOffsetMinutes'] as int?) ?? 0,
    );
  }

  factory GoalItemDto.fromModel(GoalItemModel model) {
    return GoalItemDto(
      id: model.id,
      goalId: model.goalId,
      parentId: model.parentId,
      type: model.type.name,
      name: model.name,
      description: model.description,
      acceptCriteria: [
        for (final criterion in model.acceptCriteria)
          AcceptCriterionDto.fromModel(criterion).toMap(),
      ],
      status: model.status.name,
      date: model.date,
      endDate: model.endDate,
      startTime: model.startTime,
      durationMinutes: model.durationMinutes,
      elapsedSeconds: model.elapsedSeconds,
      startedAt: model.startedAt?.toIso8601String(),
      color: model.color,
      seriesId: model.seriesId,
      recurrenceRule: model.recurrenceRule == null
          ? null
          : RecurrenceRuleDto.fromModel(model.recurrenceRule!).toMap(),
      createdAt: model.createdAt.toIso8601String(),
      updatedAt: model.updatedAt.toIso8601String(),
      isDirty: model.isDirty,
      draftStartOffsetMinutes: model.draftStartOffsetMinutes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goalId': goalId,
      'parentId': parentId,
      'type': type,
      'name': name,
      'description': description,
      'acceptCriteria': acceptCriteria,
      'status': status,
      'date': date,
      'endDate': endDate,
      'startTime': startTime,
      'durationMinutes': durationMinutes,
      'elapsedSeconds': elapsedSeconds,
      'startedAt': startedAt,
      'color': color,
      'seriesId': seriesId,
      'recurrenceRule': recurrenceRule,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isDirty': isDirty,
      'draftStartOffsetMinutes': draftStartOffsetMinutes,
    };
  }

  GoalItemModel toModel() {
    RecurrenceRule? rule;
    if (recurrenceRule != null) {
      rule = RecurrenceRuleDto.fromMap(recurrenceRule!).toModel();
    }
    final criteria = <AcceptCriterion>[
      for (final entry in acceptCriteria)
        AcceptCriterionDto.fromMap(entry).toModel(),
    ];
    return GoalItemModel(
      id: id,
      goalId: goalId,
      parentId: parentId,
      type: ItemType.values.byName(type),
      name: name,
      description: description,
      acceptCriteria: criteria,
      status: ItemStatus.values.byName(status),
      date: date,
      endDate: endDate,
      startTime: startTime,
      durationMinutes: durationMinutes,
      elapsedSeconds: elapsedSeconds,
      startedAt: startedAt != null ? DateTime.parse(startedAt!) : null,
      color: color,
      seriesId: seriesId,
      recurrenceRule: rule,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      isDirty: isDirty,
      draftStartOffsetMinutes: draftStartOffsetMinutes,
    );
  }
}
