import 'package:gymflow/src/models/check_in.dart';

/// Fixed records used across the baseline tests. These are synthetic.
final List<CheckIn> sampleCheckIns = [
  CheckIn(id: 's1', className: 'Yoga', date: DateTime(2026, 11, 25), tag: 'mobility'),
  CheckIn(id: 's2', className: 'Spin', date: DateTime(2026, 12, 1), tag: 'cardio'),
  CheckIn(id: 's3', className: 'Spin', date: DateTime(2026, 12, 8), tag: 'cardio'),
  CheckIn(id: 's4', className: 'HIIT', date: DateTime(2026, 12, 9), tag: 'strength'),
  CheckIn(id: 's5', className: 'Yoga', date: DateTime(2026, 12, 15), tag: 'mobility'),
];
