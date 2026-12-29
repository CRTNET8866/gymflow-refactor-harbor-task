# GymFlow — Harbor task package (Flutter refactor / migration)

A complete, offline, deterministically verifiable benchmark task for the
ClawHunt brief **"B5 重构迁移·Flutter 移动端·中等·#09889"** (problem 18902).

## What is in the box

| Customer requirement | Where it lives |
| --- | --- |
| 一道完整的「Flutter 移动端·重构迁移」题 | `instruction.md`, `task.toml` |
| 任务说明 | `instruction.md` (five refactor goals with exact signatures, no method bodies) |
| 初始 workspace | `environment/app/` — feature-complete GymFlow app, 33 passing tests, `flutter analyze --fatal-infos` clean |
| 参考解 | `solution/reference.patch` + `solution/solve.sh` |
| verifier | `tests/test.sh` + `tests/cases/*.dart` (25 new cases; 58 total with the 33 baseline) |
| 独立复核 | `tests/test_review.md` |
| 来源与授权 | `docs/provenance.md`, `docs/licenses.md` |
| 实跑日志 / 变异 / 截图 | `docs/run_logs/`, `tests/run_mutations.py`, `docs/screenshots/` |

## The task

The solver starts from the **feature-complete** GymFlow app — streak, exact tag
and date filter, undo, and filter chips all work — but all the logic is private
to widgets. The refactor must keep behaviour identical and produce public units:

1. `lib/src/services/streak_calculator.dart`: `StreakCalculator` with
   `static DateTime weekStart(DateTime)` and
   `int currentWeekStreak(List<CheckIn>, {DateTime? referenceDate})`;
   `AttendanceStats.currentWeekStreak` delegates to it.
2. `lib/src/tag_catalog.dart`: `kTags`, `kAllTag`.
3. `AppState`: `filterTag`, `visibleCheckIns`, `setFilterTag(String)` — the
   History screen reads them instead of holding its own selection.
4. Public widgets in `home_screen.dart`: `CheckInTab`, `HistoryTab`,
   `TagChips`, `CheckInTile`.
5. No behaviour change; the nine shipped test files must stay byte-identical.

## Verified locally (Windows, Flutter 3.27.3, Dart 3.6.1)

- Baseline (no refactor): `analyze_rc=1`, 3 verifier cases fail
  (`docs/run_logs/baseline_detail.log`, `reward=0.0`).
- Reference refactor: `analyze_rc=0`, `test_rc=0`, `+58: All tests passed!`,
  `reward=1.0` (`docs/run_logs/reference_detail.log`).
- Mutation matrix (`docs/run_logs/mutation_results.json`): no refactor (3
  failing), state filter ignored (5), TagChips ignores `selected` (1), baseline
  test edited (SHA-256 guard, `baseline_ok=0`) — all fail.
- SHA guard verified directly: editing `test/stats_test.dart` yields
  `GUARD_FAIL: test/stats_test.dart was modified`, `reward=0.0`.

## Verifier

```
bash tests/test.sh    # GYMFLOW_ROOT=/app GYMFLOW_CASES_DIR=/tests/cases GYMFLOW_OUT_DIR=/logs/verifier
```

1. SHA-256 of the nine shipped test files (any change → `baseline_ok=0`).
2. `flutter analyze --fatal-infos`.
3. `flutter test --reporter expanded` over the 33 baseline + 25 new cases.
4. One `reward.txt` / `reward.json` write; `ENV_ERROR` and no score if the
   workspace is missing.

## Applying the reference solution

```
bash solution/solve.sh
# or, from a clone of this repository (run from the repository root: the
# paths in reference.patch are relative to the repository root):
git apply --directory=environment/app solution/reference.patch
cp tests/cases/*.dart environment/app/test/_verify/
cd environment/app && flutter test
```

Inside the image `/app` is not a git worktree, so `solution/solve.sh` can
`cd /app && git apply solution/reference.patch` directly.

## Environment

`environment/Dockerfile` uses `ghcr.io/cirruslabs/flutter:3.27.3` (pinned),
git + python3, `COPY app/ /app`, `flutter pub get` + warm-up at build time; no
network, no GPU at test time; Flutter SDK dependencies only.

## Provenance

All code, fixtures and tests written for this task (WorkBuddy Agent), MIT;
`instruction.md`/`docs` CC BY 4.0. Seed data is synthetic. No customer data,
credentials, PII or paid third-party media. See `docs/provenance.md`.

Delivery commit: see the `main` branch HEAD of this repository.
