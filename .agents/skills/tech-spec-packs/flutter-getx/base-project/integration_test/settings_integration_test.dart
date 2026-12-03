import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_getx_base/core/translation/app_translation.dart';
import 'package:flutter_getx_base/features/home/home_controller.dart';
import 'package:flutter_getx_base/features/settings/controller.dart';

import '../test/shared/widget_test_app.dart';

Future<void> _pumpSettingsApp(WidgetTester tester) async {
  await prepareIntegrationServices();
  await pumpIntegrationApp(tester);
  Get.find<SettingController>().changeLanguage(AppTranslation.langeCodeEn);
  await tester.pumpAndSettle();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  tearDown(() async {
    if (Get.isRegistered<SettingController>()) {
      Get.find<SettingController>().changeLanguage(AppTranslation.langeCodeEn);
    }
    await closePlannerTestContext();
  });

  testWidgets('saving day start/end updates working calendar config',
      (tester) async {
    await _pumpSettingsApp(tester);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Total working hours:'), findsOneWidget);

    final home = Get.find<HomeController>();
    await home.saveConfig(
      home.config!.copyWith(
        dayStartTime: '09:00',
        dayEndTime: '17:00',
        updatedAt: DateTime.now(),
      ),
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(home.config?.dayStartTime, '09:00');
    expect(home.config?.dayEndTime, '17:00');
  });

  testWidgets('push notifications are on by default in settings',
      (tester) async {
    await _pumpSettingsApp(tester);

    final home = Get.find<HomeController>();
    expect(home.config?.notificationsEnabled, isTrue);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();

    expect(find.text('Push Notifications'), findsOneWidget);
    final tileRow = find.ancestor(
      of: find.text('Push Notifications'),
      matching: find.byType(Row),
    );
    final materialSwitch = find.descendant(
      of: tileRow,
      matching: find.byType(Switch),
    );
    if (materialSwitch.evaluate().isNotEmpty) {
      expect(tester.widget<Switch>(materialSwitch).value, isTrue);
      return;
    }
    final cupertinoSwitch = find.descendant(
      of: tileRow,
      matching: find.byType(CupertinoSwitch),
    );
    expect(cupertinoSwitch, findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(cupertinoSwitch).value, isTrue);
  });

  testWidgets('time overlap setting is hidden and enabled by default',
      (tester) async {
    await _pumpSettingsApp(tester);

    final home = Get.find<HomeController>();
    expect(home.config?.allowTimeOverlap, isTrue);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Allow overlapping time'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await home.saveConfig(
      home.config!.copyWith(allowTimeOverlap: true, updatedAt: DateTime.now()),
    );
    expect(home.config?.allowTimeOverlap, isTrue);
  });
}
