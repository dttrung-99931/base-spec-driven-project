import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/shared/models/accept_criterion.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';

extension GoalItemModelExt on GoalItemModel {
  /// False when duration was left unspecified (draft / optional duration).
  bool get hasDuration => durationMinutes > 0;

  /// Scheduled first day (date-only), null when unparseable.
  DateTime? get startDateTime {
    final parsed = DateTime.tryParse(date);
    return parsed == null ? null : DateUtils.dateOnly(parsed);
  }

  /// Scheduled last day; single-day items fall back to [startDateTime].
  DateTime? get endDateTime {
    final parsed = DateTime.tryParse(endDate ?? date);
    return parsed == null ? startDateTime : DateUtils.dateOnly(parsed);
  }

  /// Inclusive number of calendar days the item covers on the day calendar.
  int get spanDays {
    final start = startDateTime;
    final end = endDateTime;
    if (start == null || end == null) return 1;
    final span = end.difference(start).inDays + 1;
    return span < 1 ? 1 : span;
  }

  /// Human duration (24h day unit). Prefer [durationLabelWith] on calendar UI.
  String get durationLabel => formatDurationMinutes(durationMinutes);

  /// Duration label using net working-day minutes as the "day" unit.
  String durationLabelWith({required int minutesPerWorkingDay}) =>
      formatDurationMinutes(
        durationMinutes,
        minutesPerWorkingDay: minutesPerWorkingDay,
      );

  /// Tasks use stored [status].
  /// Sub-goals with children are complete only when every child is.
  /// Empty sub-goals use stored [status] so the user can mark them done.
  bool isEffectivelyCompleted(List<GoalItemModel> allItems) {
    if (type == ItemType.task) return status == ItemStatus.completed;
    if (type != ItemType.subgoal) return status == ItemStatus.completed;
    final children = allItems.where((item) => item.parentId == id).toList();
    if (children.isEmpty) return status == ItemStatus.completed;
    return children.every((child) => child.isEffectivelyCompleted(allItems));
  }

  /// Non-empty task checklist with every row done.
  bool get allAcceptCriteriaDone {
    if (acceptCriteria.isEmpty) return status == ItemStatus.completed;
    return acceptCriteria.every((criterion) => criterion.completed);
  }

  /// Task checkbox: mirror [completed] onto every criterion + status.
  GoalItemModel withAllAcceptCriteria(bool completed) {
    return copyWith(
      acceptCriteria: [
        for (final criterion in acceptCriteria)
          criterion.copyWith(completed: completed),
      ],
      status: completed ? ItemStatus.completed : ItemStatus.pending,
      updatedAt: DateTime.now(),
    );
  }

  /// One criterion flipped; task status follows whether all are done.
  GoalItemModel withAcceptCriterionToggled(String criterionId) {
    final next = <AcceptCriterion>[
      for (final criterion in acceptCriteria)
        criterion.id == criterionId
            ? criterion.copyWith(completed: !criterion.completed)
            : criterion,
    ];
    final allDone =
        next.isNotEmpty && next.every((criterion) => criterion.completed);
    return copyWith(
      acceptCriteria: next,
      status: allDone ? ItemStatus.completed : ItemStatus.pending,
      updatedAt: DateTime.now(),
    );
  }
}

/// Persistable criteria: drop blank lines.
List<AcceptCriterion> sanitizeAcceptCriteria(List<AcceptCriterion> criteria) {
  return [
    for (final criterion in criteria)
      if (criterion.text.trim().isNotEmpty)
        criterion.copyWith(text: criterion.text.trim()),
  ];
}

/// Formats [minutes] as localized day/hour/minute parts.
///
/// [minutesPerWorkingDay] is the length of one "day" unit (default 24h).
/// Use net working-day minutes (work range − breaks) for planner items.
String formatDurationMinutes(
  int minutes, {
  int minutesPerWorkingDay = 24 * 60,
}) {
  final total = minutes < 0 ? 0 : minutes;
  final dayLen = minutesPerWorkingDay < 15 ? 24 * 60 : minutesPerWorkingDay;
  final days = total ~/ dayLen;
  final remainder = total % dayLen;
  final hours = remainder ~/ 60;
  final mins = remainder % 60;
  final parts = <String>[];
  if (days > 0) {
    parts.add(
      '$days ${days == 1 ? 'duration_day'.tr : 'duration_days'.tr}',
    );
  }
  if (hours > 0) {
    parts.add(
      '$hours ${hours == 1 ? 'duration_hour'.tr : 'duration_hours'.tr}',
    );
  }
  if (mins > 0 || parts.isEmpty) {
    parts.add(
      '$mins ${mins == 1 ? 'duration_minute'.tr : 'duration_minutes'.tr}',
    );
  }
  return parts.join(' ');
}

/// Compact clock duration (e.g. `4h`, `1h 30m`, `45m`). Max 2 units; omit 0m.
String formatDurationMinutesShort(int minutes) {
  final total = minutes < 0 ? 0 : minutes;
  final hours = total ~/ 60;
  final mins = total % 60;
  if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
  if (hours > 0) return '${hours}h';
  return '${mins}m';
}

/// Compact remaining/work time. Max 2 units: under one day `3h 30m`;
/// with days `1d 3h` (minutes ≥30 round into hours); 30 working days = `1mo`.
///
/// [minutes] is productive time (breaks already removed).
/// [minutesPerWorkingDay] is one working day with breaks excluded.
String formatRemainingMinutesFriendly(
  int minutes, {
  required int minutesPerWorkingDay,
}) {
  final total = minutes < 0 ? 0 : minutes;
  final dayLen = minutesPerWorkingDay < 15 ? 24 * 60 : minutesPerWorkingDay;
  if (total < dayLen) return formatDurationMinutesShort(total);

  final monthLen = 30 * dayLen;
  final months = total ~/ monthLen;
  var rest = total % monthLen;
  var days = rest ~/ dayLen;
  rest %= dayLen;

  // Months: only `mo` + days (drop hours/minutes).
  if (months > 0) {
    final dayUnit = 'days_short'.tr;
    if (days > 0) return '${months}mo $days$dayUnit';
    return '${months}mo';
  }

  // Days: at most `d` + hours (round minutes ≥30 up), or `d` + minutes if no hours.
  var hours = rest ~/ 60;
  final mins = rest % 60;
  if (hours > 0) {
    if (mins >= 30) hours += 1;
    if (hours * 60 >= dayLen) {
      days += 1;
      hours = 0;
    }
  }
  final dayUnit = 'days_short'.tr;
  if (hours > 0) return '$days$dayUnit ${hours}h';
  if (mins > 0 && rest ~/ 60 == 0) {
    // No hours before rounding — keep minutes as the second unit.
    return '$days$dayUnit ${mins}m';
  }
  return '$days$dayUnit';
}

/// Formats estimated working days (e.g. `1 ngày`, `0.5 ngày`).
String formatWorkingDaysEstimate(double days) {
  final text = _formatWorkingDaysNumber(days);
  final rounded = (days * 2).round() / 2;
  final unit = rounded == 1.0 ? 'duration_day'.tr : 'duration_days'.tr;
  return '$text $unit';
}

/// Compact working-days label (e.g. `2d`, `0.5d`).
String formatWorkingDaysShort(double days) {
  return '${_formatWorkingDaysNumber(days)}${'days_short'.tr}';
}

String _formatWorkingDaysNumber(double days) {
  final rounded = (days * 2).round() / 2;
  if (rounded == rounded.roundToDouble()) return '${rounded.round()}';
  return rounded.toStringAsFixed(1);
}
