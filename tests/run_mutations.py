"""Mutation matrix for the GymFlow refactor task.

Each mutant starts from the pristine initial workspace plus solution/reference.patch,
then breaks one thing; the verifier cases must catch it.
"""
import json
import os
import shutil
import subprocess

PKG = r'C:\Users\w\clawhunt\products\flutter_refactor'
BASE = os.path.join(PKG, 'environment', 'app')
CASES = os.path.join(PKG, 'tests', 'cases')
PATCH = os.path.join(PKG, 'solution', 'reference.patch')
WORK = os.path.join(PKG, 'work', 'mutants')

ENV = dict(os.environ, PUB_HOSTED_URL='https://pub.dev',
           FLUTTER_STORAGE_BASE_URL='https://storage.googleapis.com')


def _onexc(func, path, exc):
    os.chmod(path, 0o666)
    try:
        func(path)
    except Exception:
        os.chmod(os.path.dirname(path), 0o777)
        func(path)


def prepare(name):
    d = os.path.join(WORK, name)
    if os.path.exists(d):
        shutil.rmtree(d, onexc=_onexc)
    shutil.copytree(BASE, d)
    for junk in ('.dart_tool', 'build'):
        j = os.path.join(d, junk)
        if os.path.exists(j):
            shutil.rmtree(j, onexc=_onexc)
    return d


def apply_patch(d):
    subprocess.run(['git', 'apply', '--whitespace=nowarn', PATCH], cwd=d, check=True)


def install_cases(d):
    os.makedirs(os.path.join(d, 'test', '_verify'), exist_ok=True)
    for f in os.listdir(CASES):
        if f.endswith('.dart'):
            shutil.copy(os.path.join(CASES, f), os.path.join(d, 'test', '_verify', f))


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, shell=True, env=ENV, timeout=600)
    out = p.stdout.decode('utf-8', 'replace') + p.stderr.decode('utf-8', 'replace')
    return p.returncode, out


def judge(d):
    rc1, o1 = run('flutter analyze --fatal-infos', d)
    rc2, o2 = run('flutter test --reporter expanded', d)
    fails = o2.count(' [E]')
    passed = (rc1 == 0 and rc2 == 0 and fails == 0)
    return passed, rc1, rc2, fails


def sub(d, rel, old, new):
    p = os.path.join(d, rel)
    t = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    old = old.replace('\r\n', '\n')
    new = new.replace('\r\n', '\n')
    if old not in t:
        raise AssertionError((rel, old[:60]))
    open(p, 'w', encoding='utf-8', newline='\n').write(t.replace(old, new, 1))


os.makedirs(WORK, exist_ok=True)
results = []

# 0 reference
d = prepare('reference')
apply_patch(d)
install_cases(d)
p, a, t, f = judge(d)
results.append(('reference refactor (expected PASS)', p, a, t, f))

# 1 baseline only, no refactor
d = prepare('no_refactor')
install_cases(d)
p, a, t, f = judge(d)
results.append(('no refactor / initial workspace (expected FAIL)', p, a, t, f))

# 2 filter stays in widget, AppState.visibleCheckIns ignores filterTag
d = prepare('filter_ignored')
apply_patch(d)
sub(d, 'lib/src/state/app_state.dart',
    'return AttendanceStats(checkIns).filter(tag: tag);',
    'return checkIns;')
install_cases(d)
p, a, t, f = judge(d)
results.append(('state filter ignored (expected FAIL)', p, a, t, f))

# 3 TagChips ignores selected
d = prepare('chips_selection')
apply_patch(d)
sub(d, 'lib/src/ui/home_screen.dart',
    'selected: selected == tag,',
    'selected: false,')
install_cases(d)
p, a, t, f = judge(d)
results.append(('TagChips ignores selected (expected FAIL)', p, a, t, f))

# 4 baseline test edited (guard)
d = prepare('test_edited')
apply_patch(d)
sub(d, 'test/stats_test.dart', 'expect(stats.total, sampleCheckIns.length);', 'expect(stats.total, 0);')
install_cases(d)
p, a, t, f = judge(d)
results.append(('baseline test edited: guard check (expected FAIL)', p, a, t, f))

print()
for name, p, a, t, f in results:
    print(f'{"PASS" if p else "FAIL"} analyze_rc={a} test_rc={t} fails={f} | {name}')
json.dump(results, open(os.path.join(WORK, 'mutation_results.json'), 'w'), indent=1)
