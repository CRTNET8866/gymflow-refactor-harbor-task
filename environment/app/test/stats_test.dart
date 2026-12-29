import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/services/attendance_stats.dart';

import 'src/test_helpers.dart';

void main() {
  group('AttendanceStats baseline', () {
    test('counts all records', () {
      final stats = AttendanceStats(sampleCheckIns);
      expect(stats.total, sampleCheckIns.length);
    });

    test('groups by class name, preserving counts', () {
      final stats = AttendanceStats(sampleCheckIns);
      expect(stats.byClass['Yoga'], 2);
      expect(stats.byClass['Spin'], 2);
      expect(stats.byClass['HIIT'], 1);
    });

    test('latest picks the greatest date', () {
      final stats = AttendanceStats(sampleCheckIns);
      expect(stats.latest?.id, 's5');
    });

    test('latest is null for an empty list', () {
      const stats = AttendanceStats([]);
      expect(stats.total, 0);
      expect(stats.latest, isNull);
    });
  });
}
