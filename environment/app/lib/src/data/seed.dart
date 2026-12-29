import '../models/check_in.dart';

/// Committed, synthetic seed data. No real member data is used.
///
/// Date ranges cover six calendar weeks (Monday-based), starting 2026-11-23.
final List<CheckIn> seedCheckIns = [
  CheckIn(id: 's1', className: 'Yoga', date: DateTime(2026, 11, 25), tag: 'mobility'),
  CheckIn(id: 's2', className: 'Spin', date: DateTime(2026, 12, 1), tag: 'cardio'),
  CheckIn(id: 's3', className: 'Yoga Flow', date: DateTime(2026, 12, 9), tag: 'mobility'),
  CheckIn(id: 's4', className: 'HIIT', date: DateTime(2026, 12, 16), tag: 'strength'),
  CheckIn(id: 's5', className: 'Yoga', date: DateTime(2026, 12, 21), tag: 'mobility'),
  CheckIn(id: 's6', className: 'Spin', date: DateTime(2026, 12, 23), tag: 'cardio'),
  CheckIn(id: 's7', className: 'Boxing', date: DateTime(2026, 12, 28), tag: 'strength'),
];
