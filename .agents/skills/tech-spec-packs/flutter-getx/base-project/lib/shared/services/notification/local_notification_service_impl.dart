import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/shared/models/break/resolved_break.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service.dart';
import 'package:flutter_getx_base/shared/services/notification/notification_ids.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

class LocalNotificationServiceImpl implements LocalNotificationService {
  LocalNotificationServiceImpl({
    bool? osNotificationsSupported,
  }) : _osNotificationsSupported = osNotificationsSupported ?? !kIsWeb;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final bool _osNotificationsSupported;
  var _initialized = false;
  var _canExactAlarms = true;

  /// Raw resource / iOS bundle names (no path). Start → task_start, end → task_complete.
  static const _startSoundName = 'task_start';
  static const _endSoundName = 'task_complete';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    if (!_osNotificationsSupported) {
      _initialized = true;
      return;
    }
    timezone_data.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      if (localTimezone.localizedName != null) {
        timezone.setLocalLocation(
            timezone.getLocation(localTimezone.localizedName!.name));
      }
    } catch (_) {
      // Keep timezone.local fallback when a platform cannot report its zone.
    }
    const darwinInit = DarwinInitializationSettings(
      // Suppress tray banners while the app is in the foreground (toasts own that).
      defaultPresentAlert: false,
      defaultPresentSound: false,
      defaultPresentBadge: false,
    );
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: darwinInit,
      macOS: darwinInit,
    );
    await _plugin.initialize(settings);
    await _ensureAndroidChannels();
    await _refreshExactAlarmCapability();
    _initialized = true;
  }

  /// Android 8+ locks sound on the channel — one channel per (kind × edge × mode).
  Future<void> _ensureAndroidChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    for (final isBreak in const [false, true]) {
      for (final end in const [false, true]) {
        for (final mode in SoundMode.values) {
          final soundName = end ? _endSoundName : _startSoundName;
          await android.createNotificationChannel(
            _androidChannel(
              isBreak: isBreak,
              end: end,
              soundMode: mode,
              soundName: soundName,
            ),
          );
        }
      }
    }
  }

  AndroidNotificationChannel _androidChannel({
    required bool isBreak,
    required bool end,
    required SoundMode soundMode,
    required String soundName,
  }) {
    final id = _channelId(isBreak: isBreak, end: end, soundMode: soundMode);
    final label = isBreak ? 'Planner breaks' : 'Planner tasks';
    final edge = end ? 'end' : 'start';
    switch (soundMode) {
      case SoundMode.sound:
        return AndroidNotificationChannel(
          id,
          '$label ($edge)',
          description: '$label $edge reminders',
          importance: Importance.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(soundName),
          enableVibration: true,
        );
      case SoundMode.vibrate:
        return AndroidNotificationChannel(
          id,
          '$label ($edge, vibrate)',
          description: '$label $edge reminders (vibrate)',
          importance: Importance.high,
          playSound: false,
          enableVibration: true,
        );
      case SoundMode.silent:
        return AndroidNotificationChannel(
          id,
          '$label ($edge, silent)',
          description: '$label $edge reminders (silent)',
          importance: Importance.high,
          playSound: false,
          enableVibration: false,
        );
    }
  }

  String _channelId({
    required bool isBreak,
    required bool end,
    required SoundMode soundMode,
  }) {
    final kind = isBreak ? 'breaks' : 'tasks';
    final edge = end ? 'end' : 'start';
    return 'planner_${kind}_${edge}_${soundMode.name}';
  }

  Future<void> _refreshExactAlarmCapability() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      _canExactAlarms = true;
      return;
    }
    _canExactAlarms = await android.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (!_osNotificationsSupported) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final macOS = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();

    // Only platforms that exist on this device participate; missing ones are ignored.
    var granted = true;
    var askedAny = false;

    if (android != null) {
      askedAny = true;
      // null = permission API not applicable on this Android version → treat granted.
      granted =
          (await android.requestNotificationsPermission() ?? true) && granted;
      // Opens system settings when exact alarms are restricted (Android 12+).
      await android.requestExactAlarmsPermission();
      await _refreshExactAlarmCapability();
    }
    if (ios != null) {
      askedAny = true;
      granted = (await ios.requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              ) ??
              true) &&
          granted;
    }
    if (macOS != null) {
      askedAny = true;
      granted = (await macOS.requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              ) ??
              true) &&
          granted;
    }

    // No platform plugin (unexpected) — treat as unsupported.
    return askedAny && granted;
  }

  @override
  Future<void> scheduleItems(
    Iterable<GoalItemModel> items, {
    required SoundMode soundMode,
  }) async {
    for (final item in items) {
      await scheduleItem(item, soundMode: soundMode);
    }
  }

  @override
  Future<void> scheduleItem(
    GoalItemModel item, {
    required SoundMode soundMode,
  }) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    await cancelItem(item.id);
    final start = _taskStartDate(item);
    if (start == null) return;
    final end = start.add(Duration(minutes: item.durationMinutes));
    final now = DateTime.now();
    final body = _taskNotificationBody(item);
    if (start.isAfter(now)) {
      await _schedule(
        id: NotificationIds.task(item.id, end: false),
        title: 'task_starting_notification'.trParams({'name': item.name}),
        body: body,
        date: start,
        payload: 'task:${item.id}:start',
        isBreak: false,
        end: false,
        soundMode: soundMode,
      );
    }
    if (end.isAfter(now)) {
      await _schedule(
        id: NotificationIds.task(item.id, end: true),
        title: 'task_ending_notification'.trParams({'name': item.name}),
        body: body,
        date: end,
        payload: 'task:${item.id}:end',
        isBreak: false,
        end: true,
        soundMode: soundMode,
      );
    }
  }

  @override
  Future<void> cancelItem(String itemId) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    // Current + legacy ids — upgrades must not leave a second start alarm.
    for (final id in NotificationIds.taskCancelIds(itemId)) {
      await _plugin.cancel(id);
    }
  }

  @override
  Future<void> cancelItemCue(String itemId, {required bool end}) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    for (final id in NotificationIds.taskCueCancelIds(itemId, end: end)) {
      await _plugin.cancel(id);
    }
  }

  @override
  Future<void> scheduleBreaks(
    Iterable<ResolvedBreak> breaks, {
    required SoundMode soundMode,
  }) async {
    for (final item in breaks) {
      await scheduleBreak(item, soundMode: soundMode);
    }
  }

  @override
  Future<void> scheduleBreak(
    ResolvedBreak breakItem, {
    required SoundMode soundMode,
  }) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    await cancelBreak(breakItem.breakId, breakItem.date);
    final start = _breakStartDate(breakItem);
    if (start == null) return;
    final end = start.add(Duration(minutes: breakItem.durationMinutes));
    final now = DateTime.now();
    final body = _compactDurationMinutes(breakItem.durationMinutes);
    if (start.isAfter(now)) {
      await _schedule(
        id: NotificationIds.breakCue(
          breakItem.breakId,
          breakItem.date,
          end: false,
        ),
        title: 'break_starting_notification'.trParams({
          'name': breakItem.name,
        }),
        body: body,
        date: start,
        payload: 'break:${breakItem.breakId}:${breakItem.date}:start',
        isBreak: true,
        end: false,
        soundMode: soundMode,
      );
    }
    if (end.isAfter(now)) {
      await _schedule(
        id: NotificationIds.breakCue(
          breakItem.breakId,
          breakItem.date,
          end: true,
        ),
        title: 'break_ending_notification'.trParams({
          'name': breakItem.name,
        }),
        body: body,
        date: end,
        payload: 'break:${breakItem.breakId}:${breakItem.date}:end',
        isBreak: true,
        end: true,
        soundMode: soundMode,
      );
    }
  }

  @override
  Future<void> cancelBreak(String breakId, String date) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    await _plugin.cancel(
      NotificationIds.breakCue(breakId, date, end: false),
    );
    await _plugin.cancel(
      NotificationIds.breakCue(breakId, date, end: true),
    );
  }

  @override
  Future<void> cancelBreakCue(
    String breakId,
    String date, {
    required bool end,
  }) async {
    await initialize();
    if (!_osNotificationsSupported) return;
    await _plugin.cancel(
      NotificationIds.breakCue(breakId, date, end: end),
    );
  }

  @override
  Future<void> cancelAllBreaks(Iterable<ResolvedBreak> breaks) async {
    for (final item in breaks) {
      await cancelBreak(item.breakId, item.date);
    }
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required DateTime date,
    required String payload,
    required bool isBreak,
    required bool end,
    required SoundMode soundMode,
  }) async {
    final scheduleMode = _canExactAlarms
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final details = _notificationDetails(
      isBreak: isBreak,
      end: end,
      soundMode: soundMode,
    );
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        timezone.TZDateTime.from(date, timezone.local),
        details,
        androidScheduleMode: scheduleMode,
        payload: payload,
      );
    } catch (_) {
      // Exact mode can throw when permission is revoked mid-session — fall back.
      if (scheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
        _canExactAlarms = false;
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          timezone.TZDateTime.from(date, timezone.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    }
  }

  NotificationDetails _notificationDetails({
    required bool isBreak,
    required bool end,
    required SoundMode soundMode,
  }) {
    final channelId = _channelId(
      isBreak: isBreak,
      end: end,
      soundMode: soundMode,
    );
    final label = isBreak ? 'Planner breaks' : 'Planner tasks';
    final soundName = end ? _endSoundName : _startSoundName;
    final playSound = soundMode == SoundMode.sound;
    final vibrate = soundMode != SoundMode.silent;
    final darwin = DarwinNotificationDetails(
      presentSound: playSound,
      sound: playSound ? '$soundName.wav' : null,
      // Empty interruption for silent; vibrate uses default banner without sound.
      interruptionLevel: soundMode == SoundMode.silent
          ? InterruptionLevel.passive
          : InterruptionLevel.timeSensitive,
    );

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        label,
        icon: 'ic_notification',
        channelDescription: '$label reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: playSound,
        enableVibration: vibrate,
        sound:
            playSound ? RawResourceAndroidNotificationSound(soundName) : null,
      ),
      // Foreground presentation follows DarwinInitializationSettings (off);
      // background/terminated still shows via the system.
      iOS: darwin,
      macOS: darwin,
    );
  }

  DateTime? _taskStartDate(GoalItemModel item) {
    final date = DateTime.tryParse(item.date);
    final time = item.startTime.split(':');
    if (date == null || time.length < 2) return null;
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(time[0]) ?? 0,
      int.tryParse(time[1]) ?? 0,
    );
  }

  DateTime? _breakStartDate(ResolvedBreak breakItem) {
    final date = DateTime.tryParse(breakItem.date);
    final time = breakItem.startTime.split(':');
    if (date == null || time.length < 2) return null;
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(time[0]) ?? 0,
      int.tryParse(time[1]) ?? 0,
    );
  }

  /// Compact duration for notification body: `2h15m`, `2h`, `15m`.
  static String _compactDurationMinutes(int minutes) {
    final total = minutes < 0 ? 0 : minutes;
    final hours = total ~/ 60;
    final mins = total % 60;
    if (hours > 0 && mins > 0) return '${hours}h${mins}m';
    if (hours > 0) return '${hours}h';
    return '${mins}m';
  }

  /// Duration, plus description when present.
  static String _taskNotificationBody(GoalItemModel item) {
    final duration = _compactDurationMinutes(item.durationMinutes);
    final description = item.description.trim();
    if (description.isEmpty) return duration;
    return '$duration · $description';
  }
}
