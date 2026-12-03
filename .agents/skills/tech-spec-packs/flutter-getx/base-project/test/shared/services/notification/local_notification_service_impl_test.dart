import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/models/goal_item_model.dart';
import 'package:flutter_getx_base/shared/services/notification/local_notification_service_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalNotificationServiceImpl web / unsupported OS path', () {
    late LocalNotificationServiceImpl service;

    setUp(() {
      service = LocalNotificationServiceImpl(osNotificationsSupported: false);
    });

    test('requestPermission returns false without throwing', () async {
      expect(await service.requestPermission(), isFalse);
    });

    test('initialize is idempotent and does not throw', () async {
      await service.initialize();
      await service.initialize();
    });

    test('scheduleItem is a no-op when unsupported', () async {
      final item = GoalItemModel(
        id: 't1',
        goalId: 'g1',
        name: 'Task',
        type: ItemType.task,
        status: ItemStatus.pending,
        date: '2099-01-01',
        startTime: '10:00',
        durationMinutes: 30,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );
      await service.scheduleItem(item, soundMode: SoundMode.sound);
      await service.cancelItem(item.id);
    });
  });
}
