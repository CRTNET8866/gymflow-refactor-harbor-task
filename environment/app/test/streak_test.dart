import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/services/attendance_stats.dart';

CheckIn _c(String id, int y, int m, int d, {String tag = 'cardio', String name = 'Class'}) =>
    CheckIn(id: id, className: name, date: DateTime(y, m, d), tag: tag);

void main() {
  group('weekly streak', () {
    test('empty list has no streak', () {
      const stats = AttendanceStats([]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 28)), 0);
    });

    test('multiple check-ins in one week count once', () {
      final stats = AttendanceStats([
        _c('a', 2026, 12, 21),
        _c('b', 2026, 12, 23),
        _c('c', 2026, 12, 27),
      ]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 27)), 1);
    });

    test('counts back across several weeks', () {
      final stats = AttendanceStats([
        _c('a', 2026, 12, 8), // week Dec 7
        _c('b', 2026, 12, 14), // week Dec 14
        _c('c', 2026, 12, 23), // week Dec 21
      ]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 23)), 3);
    });

    test('a gap stops the count', () {
      final stats = AttendanceStats([
        _c('a', 2026, 12, 1), // week Nov 30
        _c('b', 2026, 12, 15), // week Dec 14
        _c('c', 2026, 12, 22), // week Dec 21
      ]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 23)), 2);
    });

    test('Sunday and Monday belong to different weeks', () {
      // 2026-12-27 is a Sunday (week of Dec 21); 2026-12-28 is Monday (week of Dec 28).
      final stats = AttendanceStats([
        _c('sun', 2026, 12, 27),
        _c('mon', 2026, 12, 28),
      ]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 28)), 2);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 27)), 1);
    });

    test('a reference inside an inactive week returns zero', () {
      final stats = AttendanceStats([
        _c('a', 2026, 12, 1),
        _c('b', 2026, 12, 8),
      ]);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 22)), 0);
    });
  });
}
