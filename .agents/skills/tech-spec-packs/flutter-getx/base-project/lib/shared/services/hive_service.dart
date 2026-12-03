import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:flutter_getx_base/core/constants/hive/hive_boxes.dart';
import 'package:flutter_getx_base/shared/dtos/working_calendar_config_dto.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(HiveBoxes.goals),
      Hive.openBox(HiveBoxes.goalItems),
      Hive.openBox(HiveBoxes.workingCalendarConfig),
      Hive.openBox(HiveBoxes.breaks),
      Hive.openBox(HiveBoxes.breakExceptions),
    ]);
    await _ensureDefaultConfig();
  }

  static Future<void> _ensureDefaultConfig() async {
    final box = Hive.box(HiveBoxes.workingCalendarConfig);
    if (box.containsKey(HiveBoxes.configKey)) return;

    final now = DateTime.now().toIso8601String();
    final dto = WorkingCalendarConfigDto(
      id: const Uuid().v4(),
      workingDays: const [1, 2, 3, 4, 5],
      dayStartTime: '08:00',
      dayEndTime: '23:00',
      breakBetweenTasksMinutes: 15,
      defaultTaskEstimatedMinutes: 45,
      defaultSubGoalEstimatedDays: 2,
      soundMode: SoundMode.sound,
      notificationsEnabled: true,
      updatedAt: now,
      isDirty: true,
      allowTimeOverlap: true,
    );
    await box.put(HiveBoxes.configKey, dto.toMap());
  }
}
