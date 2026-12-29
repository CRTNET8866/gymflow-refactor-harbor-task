import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/services/attendance_stats.dart';

CheckIn _c(String id, int y, int m, int d, {String tag = 'cardio', String name = 'Class'}) =>
    CheckIn(id: id, className: name, date: DateTime(y, m, d), tag: tag);

/// Behaviour that must survive the refactor unchanged.
void main() {
  group('baseline API stays intact', () {
    final items = [
      _c('a', 2026, 12, 1, tag: 'cardio', name: 'Spin'),
      _c('b', 2026, 12, 5, tag: 'cardio', name: 'Spin'),
      _c('c', 2026, 12, 9, tag: 'strength', name: 'HIIT'),
      _c('d', 2026, 12, 12, tag: 'mobility', name: 'Yoga'),
      _c('e', 2026, 12, 15, tag: 'cardio', name: 'Spin'),
    ];
    final stats = AttendanceStats(items);

    test('total and byClass', () {
      expect(stats.total, 5);
      expect(stats.byClass['Spin'], 3);
      expect(stats.byClass['HIIT'], 1);
    });

    test('latest and filter still behave the same', () {
      expect(stats.latest?.id, 'e');
      expect(stats.filter(tag: 'cardio').map((e) => e.id), ['a', 'b', 'e']);
      expect(stats.filter(tag: 'card').map((e) => e.id), isEmpty);
      expect(stats.filter(tag: 'cardio').length, 3);
    });

    test('date range through filter is inclusive by day', () {
      final out = stats.filter(from: DateTime(2026, 12, 5), to: DateTime(2026, 12, 9));
      expect(out.map((e) => e.id), ['b', 'c']);
    });

    test('streak over this fixture is still computed', () {
      final s = AttendanceStats([
        _c('a', 2026, 12, 8),
        _c('b', 2026, 12, 14),
        _c('c', 2026, 12, 23),
      ]);
      expect(s.currentWeekStreak(referenceDate: DateTime(2026, 12, 23)), 3);
      expect(s.currentWeekStreak(referenceDate: DateTime(2027, 1, 4)), 0);
    });
  });
}
