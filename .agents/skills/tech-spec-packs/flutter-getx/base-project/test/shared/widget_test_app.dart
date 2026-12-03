import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_getx_base/app.dart';
import 'package:flutter_getx_base/config/app_config.dart';
import 'package:flutter_getx_base/config/routes.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/core/constants/themes.dart';
import 'package:flutter_getx_base/core/translation/app_translation.dart';
import 'package:flutter_getx_base/features/home/home_controller.dart';
import 'package:flutter_getx_base/features/home/home_route.dart';
import 'package:flutter_getx_base/features/settings/controller.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service_impl.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service_impl.dart';
import 'package:flutter_getx_base/shared/services/storage_service.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service_impl.dart';

Directory? _hiveDir;

/// Shad + Get shell for one screen.
Future<void> pumpFeatureScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(900, 1400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (!Get.isRegistered<SettingController>()) {
    Get.put(
      SettingController(storage: Get.put(Storage(), permanent: true)),
      permanent: true,
    );
  }

  await tester.pumpWidget(
    ShadApp.custom(
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.light,
      appBuilder: (context) {
        return GetMaterialApp(
          translations: AppTranslation(),
          locale: const Locale('en', 'US'),
          fallbackLocale: const Locale('en', 'US'),
          localizationsDelegates: const [
            GlobalShadLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppTranslation.supportedLocales,
          getPages: [
            GetPage(name: Routes.home, page: () => screen),
          ],
          builder: (context, child) => ShadAppBuilder(child: child!),
        );
      },
    ),
  );
  await tester.pump();
}

Future<void> settle(WidgetTester tester) {
  return tester.pumpAndSettle(
    const Duration(milliseconds: 50),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 2),
  );
}

Future<void> openPlannerTestContext() async {
  // Do not Get.put SettingController here — changeLanguage/updateLocale must run
  // inside testWidgets. pumpFeatureScreen / prepareIntegrationServices register it.
  AppConfig.set(apiUrl: '', flavor: AppFlavor.dev);
  Get.testMode = true;
}

Future<void> closePlannerTestContext() async {
  await Get.deleteAll(force: true);
}

Future<void> prepareIntegrationServices() async {
  await _ensureHiveBoxes();
  await openPlannerTestContext();
  if (!Get.isRegistered<WorkingCalendarService>()) {
    Get.put<WorkingCalendarService>(
      WorkingCalendarServiceImpl(),
      permanent: true,
    );
  }
  if (!Get.isRegistered<LocalNotificationService>()) {
    Get.put<LocalNotificationService>(
      LocalNotificationServiceImpl(),
      permanent: true,
    );
  }
  if (!Get.isRegistered<SoundService>()) {
    Get.put<SoundService>(SoundServiceImpl(), permanent: true);
  }
  if (!Get.isRegistered<HomeController>()) {
    Get.put(
      HomeController(workingCalendarService: Get.find()),
      permanent: true,
    );
  }
  await Get.find<HomeController>().loadConfig();
}

Future<void> pumpIntegrationApp(WidgetTester tester) async {
  await initializeDateFormatting('en');
  await initializeDateFormatting('vi');
  await tester.pumpWidget(const App(isResponsiveEnabled: false));
  if (!Get.isRegistered<HomeController>()) {
    homeRoute.binding?.dependencies();
  }
  await tester.pumpAndSettle();
}

Future<void> _ensureHiveBoxes() async {
  if (Hive.isBoxOpen(HiveBoxes.workingCalendarConfig)) {
    await _ensureDefaultConfig();
    return;
  }
  _hiveDir ??= await Directory.systemTemp.createTemp('flutter_getx_base_hive_');
  Hive.init(_hiveDir!.path);
  for (final name in [
    HiveBoxes.goals,
    HiveBoxes.goalItems,
    HiveBoxes.workingCalendarConfig,
    HiveBoxes.breaks,
    HiveBoxes.breakExceptions,
  ]) {
    if (!Hive.isBoxOpen(name)) {
      await Hive.openBox(name);
    }
  }
  await _ensureDefaultConfig();
}

Future<void> _ensureDefaultConfig() async {
  final box = Hive.box(HiveBoxes.workingCalendarConfig);
  if (box.containsKey(HiveBoxes.configKey)) return;
  final now = DateTime.now().toIso8601String();
  await box.put(HiveBoxes.configKey, {
    'id': 'test-config',
    'workingDays': [1, 2, 3, 4, 5],
    'dayStartTime': '08:00',
    'dayEndTime': '23:00',
    'breakBetweenTasksMinutes': 15,
    'defaultTaskEstimatedMinutes': 45,
    'defaultSubGoalEstimatedDays': 2,
    'soundMode': 'sound',
    'notificationsEnabled': true,
    'allowTimeOverlap': true,
    'updatedAt': now,
    'isDirty': true,
  });
}
