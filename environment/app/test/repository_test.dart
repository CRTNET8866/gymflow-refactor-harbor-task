import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';

void main() {
  group('CheckInRepository baseline', () {
    test('seeds seven records', () {
      final repo = CheckInRepository();
      expect(repo.all().length, 7);
    });

    test('add rejects duplicate ids', () {
      final repo = CheckInRepository(initial: [
        CheckIn(id: 'a', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
      ]);
      expect(
        () => repo.add(
          CheckIn(id: 'a', className: 'Spin', date: DateTime(2026, 12, 2), tag: 'cardio'),
        ),
        throwsArgumentError,
      );
    });

    test('removeById reports whether a record was removed', () {
      final repo = CheckInRepository(initial: [
        CheckIn(id: 'a', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
      ]);
      expect(repo.removeById('missing'), isFalse);
      expect(repo.removeById('a'), isTrue);
      expect(repo.all(), isEmpty);
    });
  });
}
