import 'package:flutter/foundation.dart';

import '../data/check_in_repository.dart';
import '../models/check_in.dart';

/// Application state shared by the screens.
class AppState extends ChangeNotifier {
  AppState({required CheckInRepository repository}) : _repository = repository;

  final CheckInRepository _repository;

  List<CheckIn> get checkIns => _repository.all();

  int get count => checkIns.length;

  /// Whether [undoLastCheckIn] would remove a record.
  bool get canUndo => _repository.all().isNotEmpty;

  /// Logs a new check-in for today with a generated id.
  void logCheckIn({required String className, required String tag}) {
    final now = DateTime.now();
    final id = 'c${DateTime.now().microsecondsSinceEpoch}';
    _repository.add(
      CheckIn(
        id: id,
        className: className,
        date: DateTime(now.year, now.month, now.day),
        tag: tag,
      ),
    );
    notifyListeners();
  }

  /// Removes the most recently logged check-in.
  bool undoLastCheckIn() {
    final items = _repository.all();
    if (items.isEmpty) {
      return false;
    }
    _repository.removeById(items.last.id);
    notifyListeners();
    return true;
  }
}
