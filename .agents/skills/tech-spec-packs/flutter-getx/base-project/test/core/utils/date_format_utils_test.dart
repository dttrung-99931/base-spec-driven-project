import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_getx_base/core/utils/date_format_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('vi_VN');
    await initializeDateFormatting('en_US');
  });

  final sample = DateTime(2026, 3, 5);

  group('Vietnamese numeric dates', () {
    test('month-day is zero-padded dd/MM', () {
      expect(formatLocaleMonthDay(sample, const Locale('vi')), '05/03');
      expect(formatLocaleMonthDay(sample, const Locale('vi', 'VN')), '05/03');
    });

    test('short date is zero-padded dd/MM/yyyy', () {
      expect(formatLocaleShortDate(sample, const Locale('vi')), '05/03/2026');
      expect(
        formatLocaleShortDate(sample, const Locale('vi', 'VN')),
        '05/03/2026',
      );
    });

    test('same-year range uses dd/MM → dd/MM', () {
      final start = DateTime(DateTime.now().year, 3, 5);
      final end = DateTime(DateTime.now().year, 3, 15);
      expect(
        formatLocaleShortDateRange(start, end, const Locale('vi')),
        '05/03 → 15/03',
      );
    });
  });

  group('English keeps locale order', () {
    test('month-day stays M/d without forcing dd/MM', () {
      expect(formatLocaleMonthDay(sample, const Locale('en', 'US')), '3/5');
    });

    test('short date keeps US order with 2-digit year', () {
      expect(formatLocaleShortDate(sample, const Locale('en', 'US')), '3/5/26');
    });
  });

  group('weekday labels', () {
    test('vi uses Thứ x + numeric dd/MM(/yyyy), not intl Th x', () {
      expect(
        formatLocaleWeekdayMonthDay(sample, const Locale('vi')),
        'Thứ 5, 05/03',
      );
      expect(
        formatLocaleWeekdayMonthDay(sample, const Locale('vi', 'VN')),
        'Thứ 5, 05/03',
      );
      expect(
        formatLocaleWeekdayMonthDay(sample, const Locale('vi', 'VN')),
        isNot(contains('Th 5')),
      );
      expect(
        formatLocaleWeekdayShortDate(sample, const Locale('vi')),
        'Thứ 5, 05/03/2026',
      );
      expect(
        formatLocaleWeekdayShortDate(sample, const Locale('vi', 'VN')),
        'Thứ 5, 05/03/2026',
      );
    });

    test('en_US keeps MMMEd / EEE M/d/yy style', () {
      expect(
        formatLocaleWeekdayMonthDay(sample, const Locale('en', 'US')),
        'Thu, Mar 5',
      );
      expect(
        formatLocaleWeekdayShortDate(sample, const Locale('en', 'US')),
        'Thu, 3/5/26',
      );
    });
  });

  group('gantt axis narrow labels', () {
    test('vi weekday narrow is Thứ x / Chủ nhật, not English Mon–Sun', () {
      // Thursday 2026-03-05
      expect(
        formatLocaleWeekdayNarrow(sample, const Locale('vi')),
        'Thứ 5',
      );
      expect(
        formatLocaleWeekdayNarrow(sample, const Locale('vi')),
        isNot('Thu'),
      );
      expect(
        formatLocaleWeekdayNarrow(sample, const Locale('vi')),
        isNot('Mon'),
      );
      // Sunday 2026-03-01
      expect(
        formatLocaleWeekdayNarrow(DateTime(2026, 3, 1), const Locale('vi')),
        'Chủ nhật',
      );
    });

    test('en_US weekday narrow stays English short weekday', () {
      expect(
        formatLocaleWeekdayNarrow(sample, const Locale('en', 'US')),
        'Thu',
      );
    });

    test('vi month narrow is not English Jan–Dec', () {
      expect(
        formatLocaleMonthNarrow(sample, const Locale('vi')),
        'Thg 3',
      );
      expect(
        formatLocaleMonthNarrow(sample, const Locale('vi')),
        isNot('Mar'),
      );
      expect(
        formatLocaleMonthNarrow(sample, const Locale('en', 'US')),
        'Mar',
      );
    });
  });
}
