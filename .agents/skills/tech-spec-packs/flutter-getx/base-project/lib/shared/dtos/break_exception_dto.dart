import 'package:flutter_getx_base/shared/models/break/break_exception.dart';

class BreakExceptionDto {
  final String id;
  final String breakId;
  final String date;
  final bool deleted;
  final String? name;
  final String? description;
  final String? startTime;
  final int? durationMinutes;
  final String? color;
  final String updatedAt;

  const BreakExceptionDto({
    required this.id,
    required this.breakId,
    required this.date,
    required this.deleted,
    this.name,
    this.description,
    this.startTime,
    this.durationMinutes,
    this.color,
    required this.updatedAt,
  });

  factory BreakExceptionDto.fromMap(Map<dynamic, dynamic> map) {
    return BreakExceptionDto(
      id: map['id'] as String,
      breakId: map['breakId'] as String,
      date: map['date'] as String,
      deleted: (map['deleted'] as bool?) ?? false,
      name: map['name'] as String?,
      description: map['description'] as String?,
      startTime: map['startTime'] as String?,
      durationMinutes: map['durationMinutes'] as int?,
      color: map['color'] as String?,
      updatedAt: map['updatedAt'] as String,
    );
  }

  factory BreakExceptionDto.fromModel(BreakException model) {
    return BreakExceptionDto(
      id: model.id,
      breakId: model.breakId,
      date: model.date,
      deleted: model.deleted,
      name: model.name,
      description: model.description,
      startTime: model.startTime,
      durationMinutes: model.durationMinutes,
      color: model.color,
      updatedAt: model.updatedAt.toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'breakId': breakId,
        'date': date,
        'deleted': deleted,
        'name': name,
        'description': description,
        'startTime': startTime,
        'durationMinutes': durationMinutes,
        'color': color,
        'updatedAt': updatedAt,
      };

  BreakException toModel() => BreakException(
        id: id,
        breakId: breakId,
        date: date,
        deleted: deleted,
        name: name,
        description: description,
        startTime: startTime,
        durationMinutes: durationMinutes,
        color: color,
        updatedAt: DateTime.parse(updatedAt),
      );
}
