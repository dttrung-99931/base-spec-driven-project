/// Stable Android/iOS local-notification ids for planner cues.
///
/// Older builds used [legacyTaskNotificationId]. Cancel both schemes so an
/// upgrade cannot leave a second start/end alarm for the same task.
abstract final class NotificationIds {
  static int task(String itemId, {required bool end}) =>
      Object.hash('task', itemId, end) & 0x7fffffff;

  /// Pre-break/channel-split id: `Object.hash(itemId, end)`.
  static int legacyTask(String itemId, {required bool end}) =>
      Object.hash(itemId, end) & 0x7fffffff;

  static int breakCue(
    String breakId,
    String date, {
    required bool end,
  }) =>
      Object.hash('break', breakId, date, end) & 0x7fffffff;

  /// Ids to cancel for one task edge (current + legacy).
  static List<int> taskCueCancelIds(String itemId, {required bool end}) => [
        task(itemId, end: end),
        legacyTask(itemId, end: end),
      ];

  /// Ids to cancel for both task edges (current + legacy).
  static List<int> taskCancelIds(String itemId) => [
        ...taskCueCancelIds(itemId, end: false),
        ...taskCueCancelIds(itemId, end: true),
      ];
}
