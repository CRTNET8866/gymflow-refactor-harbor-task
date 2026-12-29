import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/services/attendance_stats.dart';
import 'package:gymflow/src/services/streak_calculator.dart';

CheckIn _c(String id, int y, int m, int d) =>
    CheckIn(id: id, className: 'Class', date: DateTime(y, m, d), tag: 'cardio');

void main() {
  const calc = StreakCalculator();

  group('StreakCalculator.weekStart', () {
    test('a Monday is its own week start', () {
      expect(StreakCalculator.weekStart(DateTime(2026, 12, 28)), DateTime(2026, 12, 28));
    });

    test('a Sunday maps back to the previous Monday', () {
      expect(StreakCalculator.weekStart(DateTime(2026, 12, 27)), DateTime(2026, 12, 21));
    });

    test('time of day is ignored', () {
      expect(StreakCalculator.weekStart(DateTime(2026, 12, 23, 23, 59)), DateTime(2026, 12, 21));
    });
  });

  group('StreakCalculator.currentWeekStreak', () {
    test('empty list is zero', () {
      expect(calc.currentWeekStreak(const [], referenceDate: DateTime(2026, 12, 28)), 0);
    });

    test('several records in one week count once', () {
      final items = [_c('a', 2026, 12, 21), _c('b', 2026, 12, 23), _c('c', 2026, 12, 27)];
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 27)), 1);
    });

    test('counts back over consecutive weeks', () {
      final items = [_c('a', 2026, 12, 8), _c('b', 2026, 12, 14), _c('c', 2026, 12, 23)];
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 23)), 3);
    });

    test('a gap stops the count', () {
      final items = [_c('a', 2026, 12, 1), _c('b', 2026, 12, 15), _c('c', 2026, 12, 22)];
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 23)), 2);
    });

    test('Sunday and Monday are different weeks', () {
      final items = [_c('sun', 2026, 12, 27), _c('mon', 2026, 12, 28)];
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 28)), 2);
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 27)), 1);
    });

    test('an inactive reference week is zero, not skipped', () {
      final items = [_c('a', 2026, 12, 1), _c('b', 2026, 12, 8)];
      expect(calc.currentWeekStreak(items, referenceDate: DateTime(2026, 12, 22)), 0);
    });
  });

  group('AttendanceStats still delegates', () {
    test('same numbers through AttendanceStats', () {
      final items = [_c('a', 2026, 12, 8), _c('b', 2026, 12, 14), _c('c', 2026, 12, 23)];
      final stats = AttendanceStats(items);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2026, 12, 23)), 3);
      expect(stats.currentWeekStreak(referenceDate: DateTime(2027, 1, 4)), 0);
    });
  });
}
