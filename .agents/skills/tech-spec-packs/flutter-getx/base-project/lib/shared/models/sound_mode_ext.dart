import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';

extension SoundModeEx on SoundMode {
  SoundMode get next => switch (this) {
        SoundMode.sound => SoundMode.vibrate,
        SoundMode.vibrate => SoundMode.silent,
        SoundMode.silent => SoundMode.sound,
      };

  IconData get icon => switch (this) {
        SoundMode.sound => LucideIcons.volume2,
        SoundMode.vibrate => LucideIcons.vibrate,
        SoundMode.silent => LucideIcons.volumeX,
      };

  String get title => switch (this) {
        SoundMode.sound => 'sound_mode_sound'.tr,
        SoundMode.vibrate => 'sound_mode_vibrate'.tr,
        SoundMode.silent => 'sound_mode_silent'.tr,
      };

  String get tooltip => switch (this) {
        SoundMode.sound => 'sound_mode_sound_tooltip'.tr,
        SoundMode.vibrate => 'sound_mode_vibrate_tooltip'.tr,
        SoundMode.silent => 'sound_mode_silent_tooltip'.tr,
      };

  bool get isMuted => this == SoundMode.silent;
}
