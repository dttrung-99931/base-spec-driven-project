import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/core/utils/dialog_utils.dart';

/// Soft ceiling for goal / work-item spans that make day calendars lag.
abstract final class DurationLimits {
  static const softMaxYears = 5;
  static const softMaxDays = 365 * softMaxYears;

  /// Inclusive calendar days from [start] through [end].
  static int inclusiveDaySpan(DateTime start, DateTime end) {
    final rangeStart = DateUtils.dateOnly(start);
    var rangeEnd = DateUtils.dateOnly(end);
    if (rangeEnd.isBefore(rangeStart)) rangeEnd = rangeStart;
    return rangeEnd.difference(rangeStart).inDays + 1;
  }

  static bool exceedsSoftMaxDays(int days) => days > softMaxDays;

  static bool exceedsSoftMaxDateRange(DateTime start, DateTime end) =>
      exceedsSoftMaxDays(inclusiveDaySpan(start, end));

  /// Wall-clock minutes spanning more than [softMaxDays] calendar days.
  static bool exceedsSoftMaxMinutes(int minutes) =>
      minutes > softMaxDays * 24 * 60;
}

/// Returns `true` when the duration is fine or the user confirms keeping it.
Future<bool> confirmLongDurationIfNeeded(
  BuildContext? context, {
  required int spanDays,
}) async {
  if (!DurationLimits.exceedsSoftMaxDays(spanDays)) return true;
  final ctx = context ?? Get.overlayContext ?? Get.context;
  if (ctx == null || !ctx.mounted) {
    // No dialog host — do not silently save multi-year spans.
    return Get.testMode;
  }
  return showConfirmDialog(
    context: ctx,
    title: 'long_duration_warning_title'.tr,
    message: 'long_duration_warning_message'.trParams({
      'years': '${DurationLimits.softMaxYears}',
    }),
    confirmLabel: 'long_duration_warning_confirm'.tr,
  );
}

Future<bool> confirmLongDurationForDateRangeIfNeeded(
  BuildContext? context, {
  required DateTime start,
  required DateTime end,
}) {
  return confirmLongDurationIfNeeded(
    context,
    spanDays: DurationLimits.inclusiveDaySpan(start, end),
  );
}

Future<bool> confirmLongDurationForMinutesIfNeeded(
  BuildContext? context, {
  required int durationMinutes,
}) {
  if (!DurationLimits.exceedsSoftMaxMinutes(durationMinutes)) {
    return Future.value(true);
  }
  final spanDays = (durationMinutes / (24 * 60)).ceil().clamp(1, 99999);
  return confirmLongDurationIfNeeded(context, spanDays: spanDays);
}
