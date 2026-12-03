import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/features/settings/screens/widgets/settings_dialog.dart';
import 'package:flutter_getx_base/shared/models/working_calendar_config_model.dart';

import '../../../shared/widget_test_app.dart';

void main() {
  setUp(() async {
    await openPlannerTestContext();
  });

  tearDown(() async {
    await closePlannerTestContext();
  });

  testWidgets('working hours label and order above break hours', (tester) async {
    final now = DateTime.now();
    final config = WorkingCalendarConfigModel(
      id: 'config-1',
      dayStartTime: '08:30',
      dayEndTime: '18:00',
      updatedAt: now,
    );

    await pumpFeatureScreen(
      tester,
      SettingsDialog(config: config),
      size: const Size(500, 900),
    );
    await settle(tester);

    expect(find.text('Total working hours: 9.5'), findsOneWidget);
    expect(find.text('Total break hours: 0'), findsOneWidget);

    final workingTop =
        tester.getTopLeft(find.text('Total working hours: 9.5')).dy;
    final breakTop = tester.getTopLeft(find.text('Total break hours: 0')).dy;
    expect(workingTop, lessThan(breakTop));
  });
}
