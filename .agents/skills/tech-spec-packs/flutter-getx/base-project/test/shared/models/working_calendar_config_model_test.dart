import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';

void main() {
  test('default working day is 08:00–23:00', () {
    final config = WorkingCalendarConfigModel(
      id: 'config-1',
      updatedAt: DateTime(2026, 1, 1),
    );

    expect(config.dayEndTime, '23:00');
    expect(config.dayStartTime, '08:00');
  });
}
