import '../models/check_in.dart';

/// Read-only statistics over attendance records.
///
/// Feature work extends this service; [total], [byClass] and [latest] keep
/// their baseline meaning.
class AttendanceStats {
  const AttendanceStats(this.items);

  final List<CheckIn> items;

  /// Number of records.
  int get total => items.length;

  /// Number of records for each class name.
  Map<String, int> get byClass {
    final result = <String, int>{};
    for (final item in items) {
      result[item.className] = (result[item.className] ?? 0) + 1;
    }
    return result;
  }

  /// The most recent record by date, or null when empty.
  CheckIn? get latest {
    if (items.isEmpty) {
      return null;
    }
    var best = items.first;
    for (final item in items.skip(1)) {
      if (item.date.isAfter(best.date)) {
        best = item;
      }
    }
    return best;
  }

  /// The Monday 00:00 of the week containing [date].
  static DateTime _weekStart(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  /// Number of consecutive weeks, ending with the week of [referenceDate]
  /// (default: today), that contain at least one check-in.
  int currentWeekStreak({DateTime? referenceDate}) {
    if (items.isEmpty) {
      return 0;
    }
    final activeWeeks = <DateTime>{};
    for (final item in items) {
      activeWeeks.add(_weekStart(item.date));
    }
    var cursor = _weekStart(referenceDate ?? DateTime.now());
    var streak = 0;
    while (activeWeeks.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 7));
    }
    return streak;
  }

  /// Records whose tag equals [tag] exactly (when given) and whose calendar
  /// day lies between [from] and [to] inclusive (both optional), preserving
  /// the original order.
  List<CheckIn> filter({String? tag, DateTime? from, DateTime? to}) {
    final fromDay = from == null ? null : DateTime(from.year, from.month, from.day);
    final toDay = to == null ? null : DateTime(to.year, to.month, to.day);
    return items.where((item) {
      if (tag != null && item.tag != tag) {
        return false;
      }
      final day = item.day;
      if (fromDay != null && day.isBefore(fromDay)) {
        return false;
      }
      if (toDay != null && day.isAfter(toDay)) {
        return false;
      }
      return true;
    }).toList();
  }
}
