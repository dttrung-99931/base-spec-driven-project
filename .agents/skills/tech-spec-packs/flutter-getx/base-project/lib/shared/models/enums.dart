enum GoalStatus {
  /// Persisted: goal is live; display may show upcoming / doing / completed.
  active,

  /// Persisted: parked — items hidden from working calendar.
  inactive,

  /// Derived only (never written): all tasks completed.
  completed,
}

enum EstimationType {
  days,
  time,
}

enum ItemType {
  task,
  subgoal,
}

enum ItemStatus {
  pending,
  inProgress,
  completed,
  paused,
  cancelled,
}

/// Alert feedback when a task starts / ends.
enum SoundMode {
  sound,
  vibrate,
  silent,
}
