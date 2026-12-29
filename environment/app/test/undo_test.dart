import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';

void main() {
  group('undoLastCheckIn', () {
    test('removes the most recently added record, not the greatest date', () {
      final repo = CheckInRepository(initial: [
        CheckIn(id: 'old', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
        CheckIn(id: 'new', className: 'Spin', date: DateTime(2026, 11, 1), tag: 'cardio'),
      ]);
      final state = AppState(repository: repo);
      expect(state.canUndo, isTrue);

      expect(state.undoLastCheckIn(), isTrue);
      expect(state.checkIns.map((e) => e.id), ['old']);
    });

    test('returns false on an empty store and leaves canUndo false', () {
      final state = AppState(repository: CheckInRepository(initial: const []));
      expect(state.canUndo, isFalse);
      expect(state.undoLastCheckIn(), isFalse);
      expect(state.checkIns, isEmpty);
    });

    test('undo twice then empty', () {
      final state = AppState(repository: CheckInRepository(initial: [
        CheckIn(id: 'a', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
      ]));
      expect(state.undoLastCheckIn(), isTrue);
      expect(state.canUndo, isFalse);
      expect(state.undoLastCheckIn(), isFalse);
    });

    test('notifies listeners when a record is removed', () {
      final state = AppState(repository: CheckInRepository(initial: [
        CheckIn(id: 'a', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
      ]));
      var notified = 0;
      state.addListener(() => notified += 1);
      state.undoLastCheckIn();
      expect(notified, 1);
    });
  });
}
