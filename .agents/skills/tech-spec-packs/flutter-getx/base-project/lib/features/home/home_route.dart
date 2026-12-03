import 'package:get/get.dart';
import 'package:flutter_getx_base/config/routes.dart';
import 'package:flutter_getx_base/features/home/home_controller.dart';
import 'package:flutter_getx_base/features/home/screens/home_screen.dart';
import 'package:flutter_getx_base/shared/services/working_calendar/working_calendar_service.dart';

final homeRoute = GetPage(
  name: Routes.home,
  page: () => const HomeScreen(),
  binding: BindingsBuilder(() {
    Get.lazyPut(
      () => HomeController(
        workingCalendarService: Get.find<WorkingCalendarService>(),
      ),
    );
  }),
);
