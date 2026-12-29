import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/services/attendance_stats.dart';

CheckIn _c(String id, int y, int m, int d, {String tag = 'cardio', String name = 'Class'}) =>
    CheckIn(id: id, className: name, date: DateTime(y, m, d), tag: tag);

void main() {
  group('filter', () {
    final items = [
      _c('a', 2026, 12, 1, tag: 'cardio'),
      _c('b', 2026, 12, 5, tag: 'cardio'),
      _c('c', 2026, 12, 9, tag: 'strength'),
      _c('d', 2026, 12, 12, tag: 'mobility'),
      _c('e', 2026, 12, 15, tag: 'cardio'),
    ];
    final stats = AttendanceStats(items);

    test('no arguments returns everything in order', () {
      expect(stats.filter().map((e) => e.id), ['a', 'b', 'c', 'd', 'e']);
    });

    test('tag alone is exact and case-sensitive', () {
      expect(stats.filter(tag: 'cardio').map((e) => e.id), ['a', 'b', 'e']);
      expect(stats.filter(tag: 'Cardio'), isEmpty);
      expect(stats.filter(tag: 'card'), isEmpty);
    });

    test('from only', () {
      expect(stats.filter(from: DateTime(2026, 12, 9)).map((e) => e.id), ['c', 'd', 'e']);
    });

    test('to only', () {
      expect(stats.filter(to: DateTime(2026, 12, 5)).map((e) => e.id), ['a', 'b']);
    });

    test('from and to are inclusive and ignore time of day', () {
      final out = stats.filter(
        from: DateTime(2026, 12, 5, 23, 59),
        to: DateTime(2026, 12, 9, 0, 1),
      );
      expect(out.map((e) => e.id), ['b', 'c']);
    });

    test('tag plus range', () {
      final out = stats.filter(
        tag: 'cardio',
        from: DateTime(2026, 12, 2),
        to: DateTime(2026, 12, 14),
      );
      expect(out.map((e) => e.id), ['b']);
    });

    test('empty list gives empty result', () {
      const empty = AttendanceStats([]);
      expect(empty.filter(tag: 'cardio'), isEmpty);
      expect(empty.filter(from: DateTime(2026)), isEmpty);
    });
  });
}
