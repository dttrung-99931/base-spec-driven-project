import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/shared/services/notification/notification_ids.dart';

void main() {
  test('current and legacy task ids differ so both can be cancelled', () {
    const itemId = 'task-1';
    expect(
      NotificationIds.task(itemId, end: false),
      isNot(NotificationIds.legacyTask(itemId, end: false)),
    );
    expect(
      NotificationIds.task(itemId, end: true),
      isNot(NotificationIds.legacyTask(itemId, end: true)),
    );
  });

  test('taskCancelIds includes current and legacy start and end', () {
    const itemId = 'task-1';
    final ids = NotificationIds.taskCancelIds(itemId);
    expect(ids, hasLength(4));
    expect(ids.toSet(), hasLength(4));
    expect(
      ids,
      containsAll([
        NotificationIds.task(itemId, end: false),
        NotificationIds.task(itemId, end: true),
        NotificationIds.legacyTask(itemId, end: false),
        NotificationIds.legacyTask(itemId, end: true),
      ]),
    );
  });

  test('taskCueCancelIds cancels both schemes for one edge', () {
    const itemId = 'task-1';
    final startIds = NotificationIds.taskCueCancelIds(itemId, end: false);
    expect(
      startIds,
      [
        NotificationIds.task(itemId, end: false),
        NotificationIds.legacyTask(itemId, end: false),
      ],
    );
  });
}
