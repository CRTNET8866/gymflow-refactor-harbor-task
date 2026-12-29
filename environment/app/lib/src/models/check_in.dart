/// One gym class attendance record.
///
/// [date] is normalised to the local calendar day by [day]; the app never
/// stores time-of-day for attendance.
class CheckIn {
  const CheckIn({
    required this.id,
    required this.className,
    required this.date,
    required this.tag,
  });

  final String id;
  final String className;
  final DateTime date;
  final String tag;

  /// The calendar day of [date] at local midnight.
  DateTime get day => DateTime(date.year, date.month, date.day);

  CheckIn copyWith({
    String? id,
    String? className,
    DateTime? date,
    String? tag,
  }) {
    return CheckIn(
      id: id ?? this.id,
      className: className ?? this.className,
      date: date ?? this.date,
      tag: tag ?? this.tag,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckIn &&
        other.id == id &&
        other.className == className &&
        other.date == date &&
        other.tag == tag;
  }

  @override
  int get hashCode => Object.hash(id, className, date, tag);

  @override
  String toString() => 'CheckIn(id: $id, className: $className, date: $date, tag: $tag)';
}
