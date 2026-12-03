import 'package:flutter_getx_base/shared/models/break/break_model.dart';

class BreakDto {
  final String id;
  final String name;
  final String description;
  final String startTime;
  final int durationMinutes;
  final String color;
  final String createdAt;
  final String updatedAt;

  const BreakDto({
    required this.id,
    required this.name,
    required this.description,
    required this.startTime,
    required this.durationMinutes,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BreakDto.fromMap(Map<dynamic, dynamic> map) {
    return BreakDto(
      id: map['id'] as String,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      startTime: map['startTime'] as String,
      durationMinutes: map['durationMinutes'] as int,
      color: (map['color'] as String?) ?? kDefaultBreakColor,
      createdAt: map['createdAt'] as String,
      updatedAt: map['updatedAt'] as String,
    );
  }

  factory BreakDto.fromModel(BreakModel model) {
    return BreakDto(
      id: model.id,
      name: model.name,
      description: model.description,
      startTime: model.startTime,
      durationMinutes: model.durationMinutes,
      color: model.color,
      createdAt: model.createdAt.toIso8601String(),
      updatedAt: model.updatedAt.toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'startTime': startTime,
        'durationMinutes': durationMinutes,
        'color': color,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  BreakModel toModel() => BreakModel(
        id: id,
        name: name,
        description: description,
        startTime: startTime,
        durationMinutes: durationMinutes,
        color: color,
        createdAt: DateTime.parse(createdAt),
        updatedAt: DateTime.parse(updatedAt),
      );
}
