#!/usr/bin/env bash
# Verifier for the GymFlow refactor task.
# 1) SHA-256 guard of the baseline tests, 2) flutter analyze, 3) baseline tests,
# 4) verifier cases, 5) one reward.txt / reward.json.
set -uo pipefail

ROOT="${GYMFLOW_ROOT:-/app}"
CASES_DIR="${GYMFLOW_CASES_DIR:-/tests/cases}"
OUT_DIR="${GYMFLOW_OUT_DIR:-/logs/verifier}"

cd "$ROOT" || { echo "ENV_ERROR: workspace $ROOT missing"; exit 1; }

mkdir -p "$OUT_DIR"
LOG="$OUT_DIR/test.log"
: > "$LOG"

# Guard: the eight baseline test files must be byte-identical to what shipped.
declare -A EXPECTED=(
  [test/filter_test.dart]=b48dfcbff07926349140b4701899f9ebc6b97d1723847cac86f0a71d482d69ff
  [test/home_screen_test.dart]=2ef1261004f92bd63eadf16eb4e919af6208e91d13bd68d4fc6044912aed8fe1
  [test/repository_test.dart]=3dc1417d8a3dba795453ce1b963938f7e8e848c78464cbc95aea300e6493a9ff
  [test/seed_test.dart]=547ecd336f019525d2f8b42f79219a808fcf4ceeb6ad7cba18d5a5cd7fada911
  [test/src/test_helpers.dart]=c417b0f14ea4b45b9ce1fc8a79a6a9440621be6775101d4afd0deb120ac69ed6
  [test/stats_test.dart]=b8009b4474fe1163331d35b28c7269b4ea1acfd61d9345e76dbb6f1fe8446736
  [test/streak_test.dart]=6c56b6a9d4973fbf666146f3c1a0f19978f1a51fd89c4b7cfa1338348886d5d8
  [test/undo_test.dart]=459ee913ee027457380905fc25315f99ba4c57d7ec4fcebe758431c9c44207bb
  [test/widget_test.dart]=3a7b3756418874d93e18afeb86f4a6accdda9a88897adf001eb7db50bf4c60f7
)

baseline_ok=1
for f in "${!EXPECTED[@]}"; do
  if [ ! -s "$f" ]; then
    echo "GUARD_FAIL: $f missing or empty" | tee -a "$LOG"
    baseline_ok=0
    continue
  fi
  got=$(sha256sum "$f" | cut -d' ' -f1)
  if [ "$got" != "${EXPECTED[$f]}" ]; then
    echo "GUARD_FAIL: $f was modified (sha256 $got)" | tee -a "$LOG"
    baseline_ok=0
  fi
done

# Copy the verifier cases into the project test tree.
mkdir -p test/_verify
cp "$CASES_DIR"/*.dart test/_verify/ 2>>"$LOG"

echo "== flutter analyze ==" | tee -a "$LOG"
flutter analyze --fatal-infos >>"$LOG" 2>&1
analyze_rc=$?

echo "== flutter test ==" | tee -a "$LOG"
flutter test --reporter expanded >>"$LOG" 2>&1
test_rc=$?

fails=$(grep -c " \[E\]" "$LOG" || true)

score=0.0
if [ "$baseline_ok" -eq 1 ] && [ "$analyze_rc" -eq 0 ] && [ "$test_rc" -eq 0 ] && [ "$fails" -eq 0 ]; then
  score=1.0
fi

echo "analyze_rc=$analyze_rc test_rc=$test_rc fails=$fails baseline_ok=$baseline_ok" >> "$LOG"
echo "$score" > "$OUT_DIR/reward.txt"
printf '{"reward": %s, "analyze_rc": %s, "test_rc": %s, "failing_tests": %s, "baseline_ok": %s}\n' \
  "$score" "$analyze_rc" "$test_rc" "$fails" "$baseline_ok" > "$OUT_DIR/reward.json"
echo "reward=$score (written once to $OUT_DIR/reward.txt and $OUT_DIR/reward.json)"
exit 0
