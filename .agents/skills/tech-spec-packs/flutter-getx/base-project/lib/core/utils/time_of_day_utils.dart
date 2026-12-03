/// Shared HH:mm helpers (kept out of feature controllers for the base pack).
class TimeOfDayUtils {
  TimeOfDayUtils._();

  static int timeToMinutes(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return 9 * 60;
    return (int.tryParse(parts[0]) ?? 9) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  static String minutesToTime(int minutes) {
    final value = minutes.clamp(0, 23 * 60 + 59);
    final hour = value ~/ 60;
    final minute = value % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}
