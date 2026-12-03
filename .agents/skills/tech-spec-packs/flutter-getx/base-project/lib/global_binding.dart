import 'package:get/get.dart';
import 'package:flutter_getx_base/features/settings/controller.dart';
import 'package:flutter_getx_base/shared/services/hive_service.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service_impl.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service_impl.dart';
import 'package:flutter_getx_base/shared/services/storage_service.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service_impl.dart';

import 'global_controller.dart';
import 'core/utils/error_handler/error_report_service.dart';

class GlobalBinding extends Bindings {
  @override
  Future<void> dependencies() async {
    await HiveService.init();
    Get.lazyPut(() => Storage());
    Get.lazyPut(() => ErrorReportService());
    Get.lazyPut(() => GlobalController());
    Get.lazyPut(() => SettingController(storage: Get.find()));
    Get.lazyPut<WorkingCalendarService>(() => WorkingCalendarServiceImpl());
    Get.put<LocalNotificationService>(
      LocalNotificationServiceImpl(),
      permanent: true,
    );
    await Get.find<LocalNotificationService>().initialize();
    Get.lazyPut<SoundService>(() => SoundServiceImpl(), fenix: true);
  }
}
