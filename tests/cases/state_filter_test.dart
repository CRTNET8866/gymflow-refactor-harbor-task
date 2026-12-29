import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/tag_catalog.dart';

void main() {
  group('tag catalog', () {
    test('the three tags and the all value', () {
      expect(kTags, ['cardio', 'strength', 'mobility']);
      expect(kAllTag, 'all');
    });
  });

  group('AppState filter', () {
    test('starts on all and exposes every record', () {
      final state = AppState(repository: CheckInRepository());
      expect(state.filterTag, kAllTag);
      expect(state.visibleCheckIns.map((e) => e.id), state.checkIns.map((e) => e.id));
    });

    test('setFilterTag narrows the visible records', () {
      final state = AppState(repository: CheckInRepository());
      state.setFilterTag('strength');
      expect(state.filterTag, 'strength');
      expect(state.visibleCheckIns.map((e) => e.id), ['s4', 's7']);
    });

    test('an unknown tag shows nothing and all restores everything', () {
      final state = AppState(repository: CheckInRepository());
      state.setFilterTag('cardio');
      expect(state.visibleCheckIns.map((e) => e.id), ['s2', 's6']);
      state.setFilterTag('nothing-like-it');
      expect(state.visibleCheckIns, isEmpty);
      state.setFilterTag(kAllTag);
      expect(state.visibleCheckIns.length, 7);
    });

    test('changing the filter notifies listeners', () {
      final state = AppState(repository: CheckInRepository());
      var notified = 0;
      state.addListener(() => notified += 1);
      state.setFilterTag('mobility');
      expect(notified, 1);
    });

    test('filter is exact and case-sensitive', () {
      final state = AppState(repository: CheckInRepository(initial: [
        CheckIn(id: 'a', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'cardio'),
        CheckIn(id: 'b', className: 'Spin', date: DateTime(2026, 12, 2), tag: 'cardio-boxing'),
      ]));
      state.setFilterTag('cardio');
      expect(state.visibleCheckIns.map((e) => e.id), ['a']);
      state.setFilterTag('Cardio');
      expect(state.visibleCheckIns, isEmpty);
    });
  });
}
