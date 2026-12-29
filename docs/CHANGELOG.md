# Changelog

## 2026-12-29 — v1.0 refactor task package

- Task package for ClawHunt problem 18902 (Flutter 移动端 · 重构迁移 · 中等).
- Starting workspace: the feature-complete "GymFlow" app (33 passing tests,
  `flutter analyze --fatal-infos` clean) with streak, exact tag/date filter,
  undo and filter chips working but all logic private to widgets.
- The task asks for a behavior-preserving refactor into public units:
  `StreakCalculator` (new file), `kTags`/`kAllTag` (new file), `AppState`
  filter ownership (`filterTag`, `visibleCheckIns`, `setFilterTag`), and public
  widgets `CheckInTab`, `HistoryTab`, `TagChips`, `CheckInTile`.
- Verifier: SHA-256 guard over the nine shipped test files, `flutter analyze
  --fatal-infos`, the 33 baseline tests, plus 4 case files (25 new tests;
  58 total on the reference). Reward written once.
- Docs: provenance, licenses, run logs, mutation matrix, test review,
  screenshots.
