import 'package:flutter_getx_base/shared/models/accept_criterion.dart';

class AcceptCriterionDto {
  final String id;
  final String text;
  final bool completed;

  const AcceptCriterionDto({
    required this.id,
    required this.text,
    required this.completed,
  });

  factory AcceptCriterionDto.fromMap(Map<dynamic, dynamic> map) {
    return AcceptCriterionDto(
      id: map['id'] as String? ?? '',
      text: (map['text'] as String?) ?? '',
      completed: (map['completed'] as bool?) ?? false,
    );
  }

  factory AcceptCriterionDto.fromModel(AcceptCriterion model) {
    return AcceptCriterionDto(
      id: model.id,
      text: model.text,
      completed: model.completed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'completed': completed,
    };
  }

  AcceptCriterion toModel() {
    return AcceptCriterion(
      id: id,
      text: text,
      completed: completed,
    );
  }
}
