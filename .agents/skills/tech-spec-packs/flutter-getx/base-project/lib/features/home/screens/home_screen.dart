import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/features/home/home_controller.dart';
import 'package:flutter_getx_base/features/settings/screens/widgets/settings_dialog.dart';
import 'package:flutter_getx_base/shared/widgets/button/app_button.dart';

/// Minimal shell that opens the Settings template feature.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        title: Text('app_name'.tr),
        actions: [
          TextButton(
            onPressed: () => _openSettings(context),
            child: Text('settings'.tr),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'settings_template_hint'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.slate700,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                onPressed: () => _openSettings(context),
                child: Text('settings'.tr),
              ),
              const SizedBox(height: 16),
              Obx(() {
                final config = controller.config;
                if (config == null) {
                  return const Text('…');
                }
                return Text(
                  '${config.dayStartTime} – ${config.dayEndTime}',
                  style: const TextStyle(
                    color: AppColors.slate800,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSettings(BuildContext context) async {
    final config = controller.config;
    if (config == null) return;
    final updated = await SettingsDialog.show(context, config);
    if (updated != null) {
      await controller.saveConfig(updated);
    }
  }
}
