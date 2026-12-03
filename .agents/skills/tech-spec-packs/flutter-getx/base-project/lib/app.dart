// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_getx_base/config/routes.dart';
import 'package:flutter_getx_base/core/base/base_get_widget.dart';
import 'package:flutter_getx_base/core/constants/themes.dart';
import 'package:flutter_getx_base/core/translation/app_translation.dart';
import 'package:flutter_getx_base/core/utils/error_handler/exception_handler.dart';
import 'package:flutter_getx_base/features/settings/controller.dart';
import 'package:flutter_getx_base/global_binding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_skill/flutter_skill.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'features/home/home_route.dart';

// Start app
Future<void> startApp() async {
  await setup();
  runApp(const App());
}

Future<void> setup() async {
  if (kDebugMode) {
    FlutterSkillBinding.ensureInitialized();
  }

  // Setup async error handler
  PlatformDispatcher.instance.onError = (error, stacktrace) {
    ExceptionHandler.handleAsyncError(error, stacktrace);
    return true;
  };
  // Setup sync error handler (UI render error, ...)
  FlutterError.onError = ExceptionHandler.handleSyncError;
  // Setup error ui builder that builds ui to notify errors to users
  ErrorWidget.builder = ExceptionHandler.errorWidgetBuilder;
  await GetStorage.init();
  await Future.wait([
    for (final locale in AppTranslation.supportedLocales)
      initializeDateFormatting(locale.toString()),
  ]);
  await GlobalBinding().dependencies();
  await Get.find<SettingController>().onInit();
}

class App extends BaseGetWidget<SettingController> {
  final String initialRoute;
  final bool isResponsiveEnabled;
  const App({
    super.key,
    this.initialRoute = Routes.home,
    this.isResponsiveEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: ShadApp.custom(
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: ThemeMode.light,
        appBuilder: (context) {
          return GetMaterialApp(
            initialRoute: initialRoute,
            getPages: [
              homeRoute,
            ],
            defaultTransition: Transition.cupertino,
            transitionDuration: const Duration(milliseconds: 800),
            debugShowCheckedModeBanner: false,
            theme: Theme.of(context),
            translations: AppTranslation(),
            locale: controller.currentLocale,
            localizationsDelegates: const [
              GlobalShadLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            builder: (context, child) {
              final app = isResponsiveEnabled
                  ? ResponsiveBreakpoints.builder(
                      child: ShadAppBuilder(child: child!),
                      breakpoints: [
                        const Breakpoint(start: 0, end: 599, name: MOBILE),
                        const Breakpoint(start: 600, end: 1023, name: TABLET),
                        const Breakpoint(
                          start: 1024,
                          end: double.infinity,
                          name: DESKTOP,
                        ),
                      ],
                    )
                  : ShadAppBuilder(child: child!);
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: app,
              );
            },
          );
        },
      ),
    );
  }
}
