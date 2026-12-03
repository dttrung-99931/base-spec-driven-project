import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/shared/models/goal_model.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/sound_mode_ext.dart';

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavbar({
    super.key,
    required this.currentDoingGoal,
    required this.soundMode,
    required this.onOpenNewGoal,
    required this.onCycleSoundMode,
    required this.onOpenGoalCalendar,
  });

  final GoalModel? currentDoingGoal;
  final SoundMode soundMode;
  final VoidCallback onOpenNewGoal;
  final VoidCallback onCycleSoundMode;
  final ValueChanged<String> onOpenGoalCalendar;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Material(
      color: AppColors.white.withValues(alpha: 0.95),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: preferredSize.height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.slate200)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'app_name'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.violet600,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                    if (wide)
                      Text(
                        'app_tagline'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (currentDoingGoal != null && wide)
                _NavAction(
                  tooltip: 'open_calendar'.tr,
                  onTap: () => onOpenGoalCalendar(currentDoingGoal!.id),
                  child: const Icon(
                    LucideIcons.calendarDays,
                    size: 13,
                    color: AppColors.slate800,
                  ),
                ),
              _NavAction(
                tooltip: soundMode.tooltip,
                onTap: onCycleSoundMode,
                child: Icon(
                  soundMode.icon,
                  size: 13,
                  color: soundMode.isMuted
                      ? AppColors.slate400
                      : AppColors.slate800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavAction extends StatelessWidget {
  const _NavAction({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.filled = false,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: filled ? AppColors.black80 : AppColors.slate100,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: filled ? null : Border.all(color: AppColors.slate200),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
