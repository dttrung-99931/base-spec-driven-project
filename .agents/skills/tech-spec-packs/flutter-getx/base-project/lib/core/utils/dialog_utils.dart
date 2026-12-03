import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/shared/widgets/button/app_button.dart';

/// Returns `true` when the user confirms.
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  String? message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.slate900,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: message == null
            ? null
            : Text(
                message,
                style: const TextStyle(
                  color: AppColors.slate600,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              cancelLabel ?? 'cancel'.tr,
              style: const TextStyle(
                color: AppColors.slate600,
                fontSize: 13,
              ),
            ),
          ),
          if (isDestructive)
            ShadButton.destructive(
              size: ShadButtonSize.sm,
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel ?? 'confirm'.tr),
            )
          else
            AppButton(
              size: ShadButtonSize.sm,
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel ?? 'confirm'.tr),
            ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Confirm before parking a goal as inactive (leaves working calendar).
Future<bool> confirmPauseGoal(BuildContext context) {
  return showConfirmDialog(
    context: context,
    title: 'confirm_pause_goal'.tr,
    message: 'confirm_pause_goal_message'.tr,
    confirmLabel: 'confirm_pause_goal_confirm'.tr,
  );
}
