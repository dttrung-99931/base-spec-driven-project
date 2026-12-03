import 'package:flutter_getx_base/shared/models/break/resolved_break.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';

abstract class LocalNotificationService {
  Future<void> initialize();

  /// Notification + exact-alarm permission (Android 12+/13+).
  Future<bool> requestPermission();

  Future<void> scheduleItem(
    GoalItemModel item, {
    required SoundMode soundMode,
  });
  Future<void> scheduleItems(
    Iterable<GoalItemModel> items, {
    required SoundMode soundMode,
  });

  /// Cancel both start and end OS reminders for the item.
  Future<void> cancelItem(String itemId);

  /// Cancel only the start or end OS reminder for the item.
  Future<void> cancelItemCue(String itemId, {required bool end});

  Future<void> scheduleBreak(
    ResolvedBreak breakItem, {
    required SoundMode soundMode,
  });
  Future<void> scheduleBreaks(
    Iterable<ResolvedBreak> breaks, {
    required SoundMode soundMode,
  });

  /// Cancel all OS reminders for the break.
  Future<void> cancelBreak(String breakId, String date);

  /// Cancel only the start or end OS reminder for the break.
  Future<void> cancelBreakCue(
    String breakId,
    String date, {
    required bool end,
  });
  Future<void> cancelAllBreaks(Iterable<ResolvedBreak> breaks);
}
