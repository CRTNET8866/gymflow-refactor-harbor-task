# Test review (independent engineer checklist) — refactor task

Reviewer: WorkBuddy Agent (task author), checked against the customer brief's
acceptance criteria. Date: 2026-12-29.

| # | Question | Verdict | Evidence / fix |
| --- | --- | --- | --- |
| 1 | Do cases test the requested refactor through public API and rendered widgets only? | PASS | Cases import `StreakCalculator`, `tag_catalog.dart`, `AppState`, `CheckInTab` / `HistoryTab` / `TagChips` / `CheckInTile`; no private field is read (`_filterTag`, `_classController` are never touched). |
| 2 | Is the verifier deterministic (no RNG, no wall clock)? | PASS | All dates are literals; `referenceDate` is always passed explicitly; the seven seed records are committed. |
| 3 | Is the baseline contract guarded both ways? | PASS | `test.sh` SHA-256-checks the nine shipped test files (edited → `GUARD_FAIL`, reward 0); the 33 baseline tests still run. |
| 4 | Does the initial workspace fail until the refactor is done? | PASS | Baseline: `analyze_rc=1`, 3 failing cases (missing `StreakCalculator`, `kTags`, `filterTag`, public widgets). See `docs/run_logs/baseline_detail.log`. |
| 5 | Does the reference refactor pass everything? | PASS | `reward=1.0`, `analyze_rc=0`, `test_rc=0`, 58 tests (`+58: All tests passed!`). See `docs/run_logs/reference_detail.log`. |
| 6 | Do incomplete or gaming changes fail? | PASS | Mutation matrix: state filter ignored (5 failing), TagChips ignores `selected` (1), baseline test edited (guard), no refactor (3). |
| 7 | Is behaviour preserved, not just new API added? | PASS | `baseline_contract_test.dart` re-asserts `total`, `byClass`, `latest`, `filter`, streak numbers, and the widget cases re-run logging, undo, and history filtering through `HomeScreen`. |
| 8 | Does the instruction avoid leaking the implementation? | PASS | `instruction.md` gives signatures, file locations and behaviour rules only; no method bodies. |
| 9 | Any hidden dependency, network call, or GPU need at test time? | PASS | Flutter SDK only; `flutter test` on the bundled `flutter_tester` (CPU); no sockets. |
| 10 | Is `reward.txt` / `reward.json` written exactly once? | PASS | `tests/test.sh` writes both once at the end; ENV_ERROR path exits before writing. |

## Notes

- The 33 baseline tests (9 files incl. helper) are part of the contract and are
  SHA-256 pinned; a solver may add new test files but not edit these.
- The reference patch adds `lib/src/services/streak_calculator.dart` and
  `lib/src/tag_catalog.dart`, moves filter ownership into `AppState`, and makes
  `CheckInTab` / `HistoryTab` / `TagChips` / `CheckInTile` public.

## Fixes made during review

- `baseline_contract_test.dart` first used a fixture of five records all named
  `Class`, so `byClass['cardio']` was null; the fixture now uses `Spin`/`HIIT`/
  `Yoga` and asserts `byClass['Spin']`.
- The `CheckInTab` / `HistoryTab` widget cases were pumped bare (no listener), so
  the state change did not rebuild them; they now wrap the tab in
  `ListenableBuilder` like `HomeScreen` does.
