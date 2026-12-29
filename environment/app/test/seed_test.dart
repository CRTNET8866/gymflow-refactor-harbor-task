import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/services/attendance_stats.dart';

CheckIn _c(String id, DateTime date, {String tag = 'cardio', String name = 'Class'}) =>
    CheckIn(id: id, className: name, date: date, tag: tag);

void main() {
  group('seed / committed fixture (hard-coded answers must match)', () {
    // Committed synthetic seed from lib/src/data/seed.dart, by date:
    // 2026-11-25 (mobility), 2026-12-01 (cardio), 2026-12-09 (mobility),
    // 2026-12-16 (strength), 2026-12-21 (mobility), 2026-12-23 (cardio),
    // 2026-12-28 (strength).
    final seed = AttendanceStats([
      _c('s1', DateTime(2026, 11, 25), tag: 'mobility', name: 'Yoga'),
      _c('s2', DateTime(2026, 12, 1), tag: 'cardio', name: 'Spin'),
      _c('s3', DateTime(2026, 12, 9), tag: 'mobility', name: 'Yoga Flow'),
      _c('s4', DateTime(2026, 12, 16), tag: 'strength', name: 'HIIT'),
      _c('s5', DateTime(2026, 12, 21), tag: 'mobility', name: 'Yoga'),
      _c('s6', DateTime(2026, 12, 23), tag: 'cardio', name: 'Spin'),
      _c('s7', DateTime(2026, 12, 28), tag: 'strength', name: 'Boxing'),
    ]);

    test('streak counts the four consecutive active weeks ending 2026-12-28', () {
      // Weeks (Mon): Nov 23, Nov 30, Dec 7, Dec 14, Dec 21, Dec 28.
      // Active weeks: Nov 25, Dec 1, Dec 9, Dec 16, Dec 21, Dec 23, Dec 28 -> six.
      expect(seed.currentWeekStreak(referenceDate: DateTime(2026, 12, 28)), 6);
    });

    test('reference in an inactive week gives zero, not a skip back', () {
      expect(seed.currentWeekStreak(referenceDate: DateTime(2027, 1, 4)), 0);
    });

    test('tag filter is exact, not a substring match', () {
      expect(seed.filter(tag: 'cardio').map((e) => e.id), ['s2', 's6']);
      expect(seed.filter(tag: 'card').map((e) => e.id), isEmpty);
      expect(seed.filter(tag: 'mobility').length, 3);
    });

    test('date range compares calendar days inclusively', () {
      final out = seed.filter(from: DateTime(2026, 12, 9), to: DateTime(2026, 12, 21));
      expect(out.map((e) => e.id), ['s3', 's4', 's5']);
    });
  });
}
