import 'package:flutter/material.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/core/translation/app_translation.dart';
import 'package:flutter_getx_base/design/design_home_screen.dart';
import 'package:get/get.dart';

/// Standalone UI experiment entry. No product App, Hive, or routes.
///
/// Uses [GetMaterialApp] only so shared `.tr` labels resolve. No GlobalBinding.
///
/// ```sh
/// fvm flutter run -t lib/design/main.dart -d <device-id>
/// ```
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DesignApp());
}

class DesignApp extends StatelessWidget {
  const DesignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Design sandbox',
      translations: AppTranslation(),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.slate50,
        colorScheme: ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          surface: AppColors.white,
          onSurface: AppColors.slate900,
          outline: AppColors.slate200,
        ),
        dividerColor: AppColors.slate200,
      ),
      home: const DesignHomeScreen(),
    );
  }
}
