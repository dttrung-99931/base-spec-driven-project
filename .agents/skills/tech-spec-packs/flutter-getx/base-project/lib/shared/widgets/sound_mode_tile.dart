import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/sound_mode_ext.dart';

/// Three-way picker for task start/end alert mode (sound / vibrate / silent).
class SoundModeTile extends StatelessWidget {
  const SoundModeTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final SoundMode value;
  final ValueChanged<SoundMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.slate300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(value.icon, size: 14, color: AppColors.slate500),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'audio_chimes'.tr,
                  style: const TextStyle(
                    color: AppColors.slate800,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final mode in SoundMode.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: mode == SoundMode.silent ? 0 : 6,
                    ),
                    child: Material(
                      color: mode == value
                          ? AppColors.black80
                          : AppColors.slate50,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () => onChanged(mode),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: mode == value
                                  ? AppColors.black80
                                  : AppColors.slate200,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                mode.icon,
                                size: 12,
                                color: mode == value
                                    ? AppColors.white
                                    : AppColors.slate600,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  mode.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: mode == value
                                        ? AppColors.white
                                        : AppColors.slate700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
