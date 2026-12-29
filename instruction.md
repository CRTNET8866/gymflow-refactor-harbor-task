# GymFlow — refactor a feature-complete Flutter app

You are working on **GymFlow**, a small Flutter gym-class attendance app in `/app`.
It is feature complete: a check-in form, a history list with tag filters, undo,
weekly streaks and date filtering all work, `flutter analyze --fatal-infos` is
clean and the 33 tests in `/app/test` pass.

Your job is a **refactor**: the same behaviour, but with the logic moved into
reusable public units described below. Nothing the app does today may change.

Read `/app/lib` and `/app/test` first.

## Environment

- Flutter 3.27.3 / Dart 3.6.1 is installed in the image. The working copy is `/app`.
- Dependencies are already resolved and cached; run commands from `/app`.
- Commands used by the verifier:

```
cd /app
flutter pub get --offline
flutter analyze --fatal-infos
flutter test
```

There is no network access at test time and no GPU.

## What to do

### 1. Move the streak rules into their own class

Create `lib/src/services/streak_calculator.dart`:

```dart
class StreakCalculator {
  const StreakCalculator();

  /// The Monday 00:00 of the week containing [date].
  static DateTime weekStart(DateTime date);

  /// Consecutive active weeks ending with the week of [referenceDate]
  /// (default: today) that contain at least one check-in.
  int currentWeekStreak(List<CheckIn> items, {DateTime? referenceDate});
}
```

`AttendanceStats.currentWeekStreak({DateTime? referenceDate})` must keep its
current signature and behaviour and delegate to `StreakCalculator`.

### 2. One tag palette

Create `lib/src/tag_catalog.dart` with:

```dart
const List<String> kTags = ['cardio', 'strength', 'mobility'];
const String kAllTag = 'all';
```

Both the check-in form and the history filter chips use them.

### 3. Move the history filter out of the widget

`AppState` (`lib/src/state/app_state.dart`) must own the selected history filter:

```dart
/// The tag the history list is filtered by; [kAllTag] shows everything.
String get filterTag;

/// The records that match the current history filter, in original order.
List<CheckIn> get visibleCheckIns;

/// Sets the history filter to [tag] and notifies listeners.
void setFilterTag(String tag);
```

`filterTag` starts as `kAllTag`. The History screen must read `filterTag` and
`visibleCheckIns` and call `setFilterTag` — it must not keep a selection field
of its own.

### 4. Public screen widgets

In `lib/src/ui/home_screen.dart` make these public (they exist today as private
widgets or inline code):

```dart
class CheckInTab extends StatefulWidget  { const CheckInTab({super.key, required this.state}); final AppState state; ... }
class HistoryTab extends StatelessWidget { const HistoryTab({super.key, required this.state}); final AppState state; ... }
class TagChips   extends StatelessWidget { const TagChips({super.key, required this.tags, required this.selected, required this.onSelected}); ... }
class CheckInTile extends StatelessWidget { const CheckInTile({super.key, required this.checkIn}); ... }
```

- `TagChips` renders one `ChoiceChip` per entry of `tags`, highlights
  `selected`, and calls `onSelected(tag)` when a chip is tapped.
- `CheckInTile` renders one history row: class name as title, and the tag and
  `yyyy-MM-dd` date in the subtitle.
- `HomeScreen` keeps the two-tab shell and uses `CheckInTab` / `HistoryTab`.

### 5. No behaviour change

Everything the app does today must work exactly as before:

- Checking in: total updates, the field clears, a snack bar shows `Logged <name>`.
- Undo removes the most recently added record, returns `false` on an empty store,
  and the `Undo` button is disabled when `canUndo` is false.
- History: `all` / `cardio` / `strength` / `mobility` chips filter the list; `all`
  shows every record; the list shows `No check-ins yet` when empty.
- `AttendanceStats.total`, `byClass`, `latest`, `currentWeekStreak`, `filter`.
- `CheckInRepository` (`add` rejects duplicate ids, `removeById` returns whether a
  record was removed) and the seven seeded records.
- `flutter analyze --fatal-infos` clean.

### 6. Do not change the tests

The eight files in `/app/test` and `/app/test/src/test_helpers.dart` are the
contract. The verifier checks their SHA-256 before running anything; a changed,
shortened or deleted test file fails the delivery. You may add your own tests in
new files.

## How the work is judged

The verifier runs, in order:

1. a SHA-256 check of the baseline test files;
2. `flutter analyze --fatal-infos`;
3. the unchanged 33 baseline tests;
4. its own cases under `tests/cases` that exercise the new public API
   (`StreakCalculator`, `kTags`, `kAllTag`, `AppState.filterTag`,
   `visibleCheckIns`, `setFilterTag`, `TagChips`, `CheckInTile`, `CheckInTab`,
   `HistoryTab`) and the rendered screens.

Tests check behaviour through public APIs and the rendered widget tree only;
any correct internal representation is accepted. Deliver the modified `/app`
tree.
