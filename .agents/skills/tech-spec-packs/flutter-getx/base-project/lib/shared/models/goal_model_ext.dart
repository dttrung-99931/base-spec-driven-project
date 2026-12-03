import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model_ext.dart';
import 'package:flutter_getx_base/shared/models/goal_model.dart';

/// Cell tone for the Daily goal row on the Goals day calendar.
enum DailyGoalCellTone {
  complete,
  incomplete,
  current,
  future,
}

extension GoalModelExt on GoalModel {
  /// Parsed start including [startTime] when available.
  DateTime get startDateTime {
    final parsed = _parseDate(startDate);
    final date = parsed != null
        ? DateUtils.dateOnly(parsed)
        : DateUtils.dateOnly(createdAt);
    final parts = startTime.split(':');
    if (parts.length >= 2) {
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      return date.add(Duration(hours: hour, minutes: minute));
    }
    return date;
  }

  bool get hasStarted => !DateTime.now().isBefore(startDateTime);

  /// True when any item under this goal covers [day] (date-only).
  /// Used so Overview can show a not-yet-started goal that already has
  /// today's work (goals day calendar may paint it from child dates).
  bool hasScheduledWorkOn(DateTime day, List<GoalItemModel> items) {
    final target = DateUtils.dateOnly(day);
    for (final item in items) {
      if (item.goalId != id) continue;
      final start = item.startDateTime;
      if (start == null) continue;
      final end = item.endDateTime ?? start;
      if (!target.isBefore(start) && !target.isAfter(end)) return true;
    }
    return false;
  }

  /// Tab / badge status. Only [GoalStatus.inactive] is taken from persistence;
  /// [GoalStatus.completed] is derived from root children (tasks + sub-goals).
  /// Empty sub-goals must be completed explicitly and are not ignored.
  GoalStatus effectiveStatus(List<GoalItemModel> items) {
    if (status == GoalStatus.inactive) return GoalStatus.inactive;
    final rootChildren = items
        .where((item) => item.goalId == id && item.parentId == null)
        .toList();
    if (rootChildren.isEmpty) return GoalStatus.active;
    if (rootChildren.every((item) => item.isEffectivelyCompleted(items))) {
      return GoalStatus.completed;
    }
    return GoalStatus.active;
  }

  /// Human label for the status badge.
  String statusLabel(List<GoalItemModel> items) {
    if (isDaily) return 'daily_goal_chip'.tr;
    if (isDrafting) return 'draft'.tr;
    final effective = effectiveStatus(items);
    if (effective == GoalStatus.inactive) return 'inactive'.tr;
    if (effective == GoalStatus.completed) return 'completed'.tr;
    if (!hasStarted) {
      return 'starts_in'.trParams({'time': startsInDurationLabel});
    }
    return 'doing'.tr;
  }

  /// Carousel title for the Daily goal on [day] (`Today` when [day] is today).
  String dailyCarouselTitle(DateTime day,
      {required String Function(DateTime) formatDate}) {
    final target = DateUtils.dateOnly(day);
    final today = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(target, today)) {
      return 'daily_goal_on_today'.tr;
    }
    return 'daily_goal_on_date'.trParams({'date': formatDate(target)});
  }

  /// Inclusive display span for Daily: first item day → max(today, last end).
  ({DateTime start, DateTime end}) dailyDisplayRange(
      List<GoalItemModel> items) {
    final today = DateUtils.dateOnly(DateTime.now());
    DateTime? first;
    DateTime? last;
    for (final item in items) {
      if (item.goalId != id) continue;
      final itemStart = _parseDate(item.date);
      if (itemStart == null) continue;
      final itemEnd = _parseDate(item.endDate) ?? itemStart;
      final startDay = DateUtils.dateOnly(itemStart);
      final endDay = DateUtils.dateOnly(itemEnd);
      if (first == null || startDay.isBefore(first)) first = startDay;
      if (last == null || endDay.isAfter(last)) last = endDay;
    }
    final start = first ?? today;
    var end = last ?? today;
    if (today.isAfter(end)) end = today;
    if (end.isBefore(start)) end = start;
    return (start: start, end: end);
  }

  /// Work items whose span ends on [day] (date-only).
  List<GoalItemModel> dailyWorkEndingOn(
      DateTime day, List<GoalItemModel> items) {
    final target = DateUtils.dateOnly(day);
    return items.where((item) {
      if (item.goalId != id) return false;
      final start = _parseDate(item.date);
      if (start == null) return false;
      final end = DateUtils.dateOnly(_parseDate(item.endDate) ?? start);
      return DateUtils.isSameDay(end, target);
    }).toList();
  }

  /// True when every work item ending on [day] is effectively completed.
  /// Empty days are not complete (no green cell for vacant today/past).
  bool isDailyWorkCompleteOn(DateTime day, List<GoalItemModel> items) {
    final ending = dailyWorkEndingOn(day, items);
    if (ending.isEmpty) return false;
    return ending.every((item) => item.isEffectivelyCompleted(items));
  }

  /// Cell color for Goals day view.
  ///
  /// Empty days stay neutral (today = current, other = future), never green.
  /// Today is red only after [dayEndMinutes] when work is still incomplete;
  /// before day-end, incomplete today uses [DailyGoalCellTone.current].
  DailyGoalCellTone dailyCellTone(
    DateTime day,
    List<GoalItemModel> items, {
    int dayEndMinutes = 23 * 60,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final target = DateUtils.dateOnly(day);
    final today = DateUtils.dateOnly(clock);
    if (target.isAfter(today)) return DailyGoalCellTone.future;
    final ending = dailyWorkEndingOn(target, items);
    if (ending.isEmpty) {
      if (DateUtils.isSameDay(target, today)) return DailyGoalCellTone.current;
      return DailyGoalCellTone.future;
    }
    final complete = ending.every((item) => item.isEffectivelyCompleted(items));
    if (complete) return DailyGoalCellTone.complete;
    if (DateUtils.isSameDay(target, today)) {
      final nowMinutes = clock.hour * 60 + clock.minute;
      if (nowMinutes < dayEndMinutes) return DailyGoalCellTone.current;
      return DailyGoalCellTone.incomplete;
    }
    return DailyGoalCellTone.incomplete;
  }

  /// Relative start countdown for upcoming goals (`3d`, `5h`).
  String get startsInDurationLabel {
    final daysUntil =
        startDateTime.difference(DateUtils.dateOnly(DateTime.now())).inDays;
    if (daysUntil >= 1) return '$daysUntil${'days_short'.tr}';
    return '${startDateTime.difference(DateTime.now()).inHours.clamp(1, 23)}h';
  }

  /// Elapsed vs total estimate for the time-progress bar.
  ({double passed, double total, String label}) timeProgressFor(
    List<GoalItemModel> items,
  ) {
    if (estimationType == EstimationType.days) {
      final total = (estimatedDays ?? 10).toDouble();
      final passed = _passedForTotal(total, items);
      return (
        passed: passed,
        total: total,
        label: '${_formatAmount(passed)} / ${total.round()} days',
      );
    }
    final totalHours = (estimatedHours ?? 0) + (estimatedMinutes ?? 0) / 60.0;
    final total = totalHours > 0 ? totalHours : 10.0;
    final passed = _passedForTotal(total, items);
    return (
      passed: passed,
      total: total,
      label: '${_formatAmount(passed)} / ${_formatAmount(total)} hrs',
    );
  }

  /// Backward-compatible getter (uses empty items → clock-only for active).
  ({double passed, double total, String label}) get timeProgress =>
      timeProgressFor(const []);

  /// Progress scales continuously with clock time (not whole days), so the
  /// bar moves within the same calendar day as hours pass.
  double _passedForTotal(double total, List<GoalItemModel> items) {
    final effective = effectiveStatus(items);
    if (effective == GoalStatus.completed) return total;
    if (effective == GoalStatus.inactive) return 0;
    if (!hasStarted) return 0;

    final range = dateRange;
    final start = range.start;
    // Inclusive end day → count through the end of that calendar day.
    final endExclusive =
        DateUtils.dateOnly(range.end).add(const Duration(days: 1));
    final spanMs = endExclusive.difference(start).inMilliseconds;
    if (spanMs <= 0) return 0;

    final elapsedMs = DateTime.now().difference(start).inMilliseconds;
    if (elapsedMs <= 0) return 0;
    final ratio = (elapsedMs / spanMs).clamp(0.0, 1.0);
    return total * ratio;
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  String _formatAmount(double value) {
    if (value == value.roundToDouble()) return '${value.round()}';
    return value.toStringAsFixed(1);
  }

  /// Inclusive calendar span used when explicit dates are missing.
  /// No estimate and no end date → a single day (duration comes from children).
  ({DateTime start, DateTime end}) get dateRange {
    final start = startDateTime;
    final parsedEnd = _parseDate(endDate);
    if (parsedEnd != null) {
      return (
        start: start,
        end: parsedEnd.isBefore(start) ? start : parsedEnd,
      );
    }
    final int durationDays;
    if (estimationType == EstimationType.days) {
      durationDays = (estimatedDays ?? 1).clamp(1, 9999);
    } else {
      final totalHours = (estimatedHours ?? 0) + (estimatedMinutes ?? 0) / 60.0;
      durationDays = totalHours <= 0 ? 1 : totalHours.ceil().clamp(1, 9999);
    }
    return (
      start: start,
      end: start.add(Duration(days: durationDays - 1)),
    );
  }

  /// Prefer explicit end / estimate; otherwise span from child item dates.
  ({DateTime start, DateTime end}) dateRangeWithItems(
    List<GoalItemModel> items,
  ) {
    if (endDate != null && endDate!.isNotEmpty) return dateRange;
    final hasDayEstimate =
        estimationType == EstimationType.days && estimatedDays != null;
    final hasTimeEstimate = estimationType == EstimationType.time &&
        ((estimatedHours ?? 0) > 0 || (estimatedMinutes ?? 0) > 0);
    if (hasDayEstimate || hasTimeEstimate) return dateRange;

    DateTime? first;
    DateTime? last;
    for (final item in items) {
      if (item.goalId != id) continue;
      final itemStart = _parseDate(item.date);
      if (itemStart == null) continue;
      final itemEnd = _parseDate(item.endDate) ?? itemStart;
      final startDay = DateUtils.dateOnly(itemStart);
      final endDay = DateUtils.dateOnly(itemEnd);
      if (first == null || startDay.isBefore(first)) first = startDay;
      if (last == null || endDay.isAfter(last)) last = endDay;
    }
    final goalStart = DateUtils.dateOnly(startDateTime);
    if (first == null) return (start: goalStart, end: goalStart);
    final start = goalStart.isBefore(first) ? goalStart : first;
    final end = last!.isBefore(start) ? start : last;
    return (start: start, end: end);
  }

  /// Short duration label for goal list cards (e.g. `14d`, `8h 30m`).
  String get durationLabel {
    if (estimationType == EstimationType.days) {
      final days = estimatedDays ??
          (dateRange.end.difference(dateRange.start).inDays + 1);
      return '$days${'days_short'.tr}';
    }
    final hours = estimatedHours ?? 0;
    final minutes = estimatedMinutes ?? 0;
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    if (minutes > 0) return '${minutes}m';
    final days = dateRange.end.difference(dateRange.start).inDays + 1;
    return '$days${'days_short'.tr}';
  }

  /// Leaf work minutes under this goal (parents with children are skipped).
  int workMinutes(
    List<GoalItemModel> items, {
    bool incompleteOnly = false,
  }) {
    final scoped = items.where((item) => item.goalId == id).toList();
    final parentsWithChildren = {
      for (final item in scoped)
        if (item.parentId != null) item.parentId!,
    };
    var total = 0;
    for (final item in scoped) {
      if (parentsWithChildren.contains(item.id)) continue;
      if (incompleteOnly && item.isEffectivelyCompleted(items)) continue;
      final minutes = item.durationMinutes;
      if (minutes > 0) total += minutes;
    }
    return total;
  }

  /// Compact work duration from leaf items (e.g. `2d 45m`, max 2 units), else [durationLabel].
  String workDurationLabel(
    List<GoalItemModel> items, {
    required int minutesPerWorkingDay,
  }) {
    final minutes = workMinutes(items);
    if (minutes <= 0) return durationLabel;
    return formatRemainingMinutesFriendly(
      minutes,
      minutesPerWorkingDay: minutesPerWorkingDay,
    );
  }

  /// Completed leaf work minutes (total − incomplete).
  int workSpentMinutes(List<GoalItemModel> items) {
    final total = workMinutes(items);
    if (total <= 0) return 0;
    final remaining = workMinutes(items, incompleteOnly: true);
    final spent = total - remaining;
    return spent < 0 ? 0 : spent;
  }

  /// Day-bar / card meta: total before start; `spent / total` after (e.g. `0 / 2d 11h`).
  String workProgressMetaLabel(
    List<GoalItemModel> items, {
    required int minutesPerWorkingDay,
  }) {
    final total = workDurationLabel(
      items,
      minutesPerWorkingDay: minutesPerWorkingDay,
    );
    if (!hasStarted) return total;

    final spentMinutes = workSpentMinutes(items);
    final spent = spentMinutes <= 0
        ? '0'
        : formatRemainingMinutesFriendly(
            spentMinutes,
            minutesPerWorkingDay: minutesPerWorkingDay,
          );
    return '$spent / $total';
  }

  /// Daily Gantt cell meta for work ending on [day]: `spent / working day`, or `0` if empty.
  String dailyDayWorkProgressMetaLabel(
    DateTime day,
    List<GoalItemModel> items, {
    required int minutesPerWorkingDay,
  }) {
    final ending = dailyWorkEndingOn(day, items);
    final parentsWithChildren = {
      for (final item in items)
        if (item.goalId == id && item.parentId != null) item.parentId!,
    };
    var hasTimedWork = false;
    var spentMinutes = 0;
    for (final item in ending) {
      if (parentsWithChildren.contains(item.id)) continue;
      final minutes = item.durationMinutes;
      if (minutes <= 0) continue;
      hasTimedWork = true;
      if (item.isEffectivelyCompleted(items)) spentMinutes += minutes;
    }
    if (!hasTimedWork || minutesPerWorkingDay <= 0) return '0';
    // Clock length of one working day (not `1d` — that hides the day budget).
    final total = formatDurationMinutesShort(minutesPerWorkingDay);
    final spent = spentMinutes <= 0
        ? '0'
        : formatRemainingMinutesFriendly(
            spentMinutes,
            minutesPerWorkingDay: minutesPerWorkingDay,
          );
    return '$spent / $total';
  }

  /// Calendar days left until [dateRange] end (`0` if today or past).
  int get remainingDays {
    final today = DateUtils.dateOnly(DateTime.now());
    final end = DateUtils.dateOnly(dateRange.end);
    if (!end.isAfter(today)) return 0;
    return end.difference(today).inDays;
  }

  /// Compact remaining label (e.g. `3d left`).
  String get remainingDaysLabel =>
      'remaining_short'.trParams({'time': '$remainingDays${'days_short'.tr}'});

  /// Remaining leaf work (e.g. `2d 45m left`, max 2 units), else calendar [remainingDaysLabel].
  String workRemainingLabel(
    List<GoalItemModel> items, {
    required int minutesPerWorkingDay,
  }) {
    final minutes = workMinutes(items, incompleteOnly: true);
    if (minutes <= 0 && workMinutes(items) <= 0) return remainingDaysLabel;
    return 'remaining_short'.trParams({
      'time': formatRemainingMinutesFriendly(
        minutes,
        minutesPerWorkingDay: minutesPerWorkingDay,
      ),
    });
  }
}

int clockMinutes(String time) {
  final parts = time.split(':');
  if (parts.length < 2) return 0;
  final hour = int.tryParse(parts[0]) ?? 0;
  final minute = int.tryParse(parts[1]) ?? 0;
  return hour * 60 + minute;
}

String formatClockMinutes(int minutes) {
  final safe = minutes < 0 ? 0 : minutes;
  final hour = (safe ~/ 60) % 24;
  final minute = safe % 60;
  return '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';
}

/// Passed and total minutes inside each day's [openMinutes, closeMinutes)
/// from [startDay] through [endDay]. Time outside that window does not count.
({int passedMinutes, int totalMinutes}) workingWindowMinutes({
  required DateTime startDay,
  required DateTime endDay,
  required int openMinutes,
  required int closeMinutes,
  required DateTime at,
}) {
  final open = openMinutes.clamp(0, 24 * 60);
  var close = closeMinutes.clamp(0, 24 * 60);
  if (close <= open) close = (open + 9 * 60 + 30).clamp(open + 15, 24 * 60);
  final dayLength = close - open;
  final first = DateUtils.dateOnly(startDay);
  var last = DateUtils.dateOnly(endDay);
  if (last.isBefore(first)) last = first;

  var total = 0;
  var passed = 0;
  for (var day = first;
      !day.isAfter(last);
      day = day.add(const Duration(days: 1))) {
    final windowStart =
        DateTime(day.year, day.month, day.day, open ~/ 60, open % 60);
    final windowEnd = windowStart.add(Duration(minutes: dayLength));
    total += dayLength;
    if (!at.isAfter(windowStart)) continue;
    if (!at.isBefore(windowEnd)) {
      passed += dayLength;
    } else {
      passed += at.difference(windowStart).inMinutes;
    }
  }
  return (passedMinutes: passed, totalMinutes: total);
}

/// Same-day item uses its own start and duration. A longer span uses the
/// working window on each covered day.
({int passedMinutes, int totalMinutes}) scheduledWindowMinutes({
  required DateTime startDay,
  required DateTime endDay,
  required int startMinutes,
  required int durationMinutes,
  required int openMinutes,
  required int closeMinutes,
  required DateTime at,
}) {
  final first = DateUtils.dateOnly(startDay);
  final last = DateUtils.dateOnly(endDay);
  final duration = durationMinutes < 1 ? 1 : durationMinutes;
  if (DateUtils.isSameDay(first, last)) {
    final start = DateTime(
      first.year,
      first.month,
      first.day,
      startMinutes ~/ 60,
      startMinutes % 60,
    );
    final elapsed = at.difference(start).inMinutes;
    final passed = elapsed.clamp(0, duration);
    return (passedMinutes: passed, totalMinutes: duration);
  }
  return workingWindowMinutes(
    startDay: first,
    endDay: last,
    openMinutes: openMinutes,
    closeMinutes: closeMinutes,
    at: at,
  );
}

/// `0.5` passed of `2` → `1.5`.
String formatRemainingAmount(double passed, double total) {
  final safeTotal = total.isNegative ? 0.0 : total;
  final remaining = (safeTotal - passed).clamp(0.0, safeTotal);
  final text = remaining.toStringAsFixed(1);
  if (text.endsWith('.0')) return text.substring(0, text.length - 2);
  return text;
}

/// Elapsed progress kept as a ratio; the caption is what is left.
String remainingProgressLabel({
  required double passed,
  required double total,
  required bool hours,
}) {
  final count = formatRemainingAmount(passed, total);
  return hours
      ? 'hours_remaining'.trParams({'count': count})
      : 'days_remaining'.trParams({'count': count});
}

/// True when the schedule window has ended and the work is still open.
bool isWindowPastDue({
  required bool finished,
  required int passedMinutes,
  required int totalMinutes,
}) {
  return !finished && totalMinutes > 0 && passedMinutes >= totalMinutes;
}

/// Elapsed window caption: compact `spent / total` (e.g. `2h / 10h`, `2d 2h / 5d`).
String remainingWindowLabel({
  required int passedMinutes,
  required int totalMinutes,
  required int workingDayMinutes,
}) {
  final safeTotal = totalMinutes < 0 ? 0 : totalMinutes;
  final passed = passedMinutes.clamp(0, safeTotal);
  final day = workingDayMinutes < 15 ? 9 * 60 + 30 : workingDayMinutes;
  // Under one working day: clock units only (`20m / 50m`, `2h / 8h`).
  // Multi-day windows: day-aware friendly units (`2d 2h / 5d`).
  String format(int minutes) {
    if (minutes <= 0) return '0';
    if (safeTotal < day) return formatDurationMinutesShort(minutes);
    return formatRemainingMinutesFriendly(
      minutes,
      minutesPerWorkingDay: day,
    );
  }

  return '${format(passed)} / ${format(safeTotal)}';
}

/// Share of the window that has already passed. The carousel bar uses this,
/// not the remaining share.
double elapsedWindowFraction({
  required int passedMinutes,
  required int totalMinutes,
}) {
  if (totalMinutes <= 0) return 0;
  final passed = passedMinutes.clamp(0, totalMinutes);
  return passed / totalMinutes;
}
