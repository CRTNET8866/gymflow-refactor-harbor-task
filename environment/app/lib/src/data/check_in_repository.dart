import '../models/check_in.dart';
import 'seed.dart';

/// In-memory store for attendance records.
///
/// The baseline app keeps everything in memory; the feature work must not
/// change this class's public surface.
class CheckInRepository {
  CheckInRepository({List<CheckIn>? initial})
      : _items = List<CheckIn>.of(initial ?? seedCheckIns);

  final List<CheckIn> _items;

  /// All records, in insertion order.
  List<CheckIn> all() => List<CheckIn>.unmodifiable(_items);

  /// Adds [checkIn]; an existing record with the same id is rejected.
  void add(CheckIn checkIn) {
    if (_items.any((item) => item.id == checkIn.id)) {
      throw ArgumentError('Duplicate check-in id: ${checkIn.id}');
    }
    _items.add(checkIn);
  }

  /// Removes the record with [id]; returns true when one was removed.
  bool removeById(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    return _items.length != before;
  }

  /// Replaces the whole store (used by tests only).
  void replaceAll(List<CheckIn> items) {
    _items
      ..clear()
      ..addAll(items);
  }
}
