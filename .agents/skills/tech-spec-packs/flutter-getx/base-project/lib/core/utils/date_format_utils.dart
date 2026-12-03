import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

bool _isVietnamese(Locale locale) =>
    locale.languageCode.toLowerCase() == 'vi';

/// Locale-aware short date.
///
/// Vietnamese uses zero-padded `dd/MM/yyyy`. Other locales keep intl day/month
/// order with a 2-digit year (e.g. `9/15/26`, `15/9/26`).
DateFormat localeShortDateFormat(Locale locale) {
  final localeName = locale.toString();
  if (_isVietnamese(locale)) {
    return DateFormat('dd/MM/yyyy', localeName);
  }
  final pattern = DateFormat.yMd(localeName).pattern ?? 'yMd';
  // Keep locale day/month order; force year to YY.
  final shortYearPattern = pattern.replaceAllMapped(
    RegExp(r'y+'),
    (_) => 'yy',
  );
  return DateFormat(shortYearPattern, localeName);
}

String formatLocaleShortDate(DateTime date, Locale locale) {
  return localeShortDateFormat(locale).format(date);
}

/// Month and day only.
///
/// Vietnamese uses zero-padded `dd/MM`. Other locales keep intl order
/// (e.g. `9/15`, `15/9`).
DateFormat localeMonthDayFormat(Locale locale) {
  final localeName = locale.toString();
  if (_isVietnamese(locale)) {
    return DateFormat('dd/MM', localeName);
  }
  final pattern = DateFormat.yMd(localeName).pattern ?? 'Md';
  final monthDay = pattern.replaceAll(RegExp(r'[^Md]*y+[^Md]*'), '');
  return DateFormat(monthDay.isEmpty ? 'Md' : monthDay, localeName);
}

String formatLocaleMonthDay(DateTime date, Locale locale) {
  return localeMonthDayFormat(locale).format(date);
}

/// Weekday + short numeric date (list headers).
///
/// Vietnamese: `Thứ x, dd/MM/yyyy` (custom weekday — intl `EEE` is `Th x`).
/// English-style: `EEE, M/d/yy`.
String formatLocaleWeekdayShortDate(DateTime date, Locale locale) {
  final localeName = locale.toString();
  if (_isVietnamese(locale)) {
    return '${formatLocaleWeekdayNarrow(date, locale)}, '
        '${formatLocaleShortDate(date, locale)}';
  }
  return DateFormat('EEE, M/d/yy', localeName).format(date);
}

/// Weekday + month-day chip (timeline badges / hour date navigator).
///
/// Vietnamese: `Thứ x, dd/MM` (custom weekday — intl `EEE`/`vi_VN` is `Th x`).
/// Other locales use intl `MMMEd` (e.g. `Thu, Mar 5`).
String formatLocaleWeekdayMonthDay(DateTime date, Locale locale) {
  final localeName = locale.toString();
  if (_isVietnamese(locale)) {
    return '${formatLocaleWeekdayNarrow(date, locale)}, '
        '${formatLocaleMonthDay(date, locale)}';
  }
  return DateFormat.MMMEd(localeName).format(date);
}

/// Compact weekday for day-Gantt / calendar axis headers.
///
/// Vietnamese uses `Thứ 2`…`Thứ 7` / `Chủ nhật`. Others use intl `E`
/// (e.g. `Thu`).
String formatLocaleWeekdayNarrow(DateTime date, Locale locale) {
  if (_isVietnamese(locale)) {
    const labels = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật',
    ];
    return labels[date.weekday - 1];
  }
  return DateFormat.E(locale.toString()).format(date);
}

/// Compact month for zoomed-out axis markers (1st-of-month).
///
/// Vietnamese: `Thg M`. Others: intl `MMM` (e.g. `Mar`).
String formatLocaleMonthNarrow(DateTime date, Locale locale) {
  if (_isVietnamese(locale)) {
    return 'Thg ${date.month}';
  }
  return DateFormat.MMM(locale.toString()).format(date);
}

/// Short range. The year is omitted when both dates are in the current year.
String formatLocaleShortDateRange(DateTime start, DateTime end, Locale locale) {
  final startDay = DateUtils.dateOnly(start);
  final endDay = DateUtils.dateOnly(end);
  final hideYear =
      startDay.year == endDay.year && startDay.year == DateTime.now().year;
  String label(DateTime date) => hideYear
      ? formatLocaleMonthDay(date, locale)
      : formatLocaleShortDate(date, locale);
  if (DateUtils.isSameDay(startDay, endDay)) return label(startDay);
  return '${label(startDay)} → ${label(endDay)}';
}
