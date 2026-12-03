import 'package:flutter_getx_base/shared/models/enums.dart';

enum PlannerSound { start, complete, pause }

abstract class SoundService {
  /// Plays chime or haptic based on [mode]. No-op for [SoundMode.silent].
  Future<void> notify(PlannerSound sound, SoundMode mode);
  Future<void> dispose();
}
