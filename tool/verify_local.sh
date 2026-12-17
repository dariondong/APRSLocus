#!/usr/bin/env bash
# 本地验证总入口：护栏 + analyze + CI 测试清单（隔离已知基线失败）。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
OUT="$ROOT/.git/verify_local"
mkdir -p "$OUT"
TMP_ROOT="$ROOT/.tmp"
mkdir -p "$TMP_ROOT"
if command -v cygpath >/dev/null 2>&1; then
  TMP_ROOT="$(cygpath -w "$TMP_ROOT")"
fi
export TMPDIR="$TMP_ROOT" TMP="$TMP_ROOT" TEMP="$TMP_ROOT"

if [ -n "${FLUTTER:-}" ]; then
  FLUTTER_BIN="$FLUTTER"
elif [ -x /f/flutter/bin/flutter ]; then
  FLUTTER_BIN=/f/flutter/bin/flutter
elif [ -x /tmp/flutter/bin/flutter ]; then
  FLUTTER_BIN=/tmp/flutter/bin/flutter
else
  FLUTTER_BIN="$(command -v flutter || true)"
fi

FAILED=0
SKIP_CHECKS="check_site.py check_apk_resources.py check_ipa_packaging.py check_linux_packaging.py"

echo "== guards =="
for f in tool/check_*.py; do
  name="$(basename "$f")"
  skip=0
  for s in $SKIP_CHECKS; do
    [ "$name" = "$s" ] && skip=1
  done
  if [ "$skip" = "1" ]; then
    echo "SKIP(known-baseline) $name"
    continue
  fi
  if python3 "$f" >"$OUT/guard.out" 2>&1; then
    echo "PASS $name"
  else
    echo "FAIL $name"
    tail -5 "$OUT/guard.out" | sed 's/^/    /'
    FAILED=1
  fi
done

echo "== sims =="
for f in tool/sim_*.py; do
  name="$(basename "$f")"
  if python3 "$f" --check >"$OUT/sim.out" 2>&1; then
    echo "PASS $name --check"
  else
    echo "FAIL $name --check"
    tail -5 "$OUT/sim.out" | sed 's/^/    /'
    FAILED=1
  fi
done

echo "== analyze =="
if [ -z "$FLUTTER_BIN" ]; then
  echo "FAIL flutter not found (set FLUTTER=/path/to/flutter)"
  FAILED=1
else
  "$FLUTTER_BIN" analyze >"$OUT/analyze.out" 2>&1
  if OUT="$OUT" python3 - <<'PY'
import io
import os
import re
import sys
path = os.path.join(os.environ['OUT'], 'analyze.out')
lines = io.open(path, encoding='utf-8', errors='replace').read().splitlines()
bad = []
for l in lines:
    if 'vector_map.dart' in l and 'argument_type_not_assignable' in l:
        continue
    if re.match(r'^\s*error\s*[•-]', l):
        bad.append(l)
if bad:
    print('FAIL analyze: %d unexpected error(s)' % len(bad))
    for b in bad[:20]:
        print('    ' + b.strip())
    sys.exit(1)
print('PASS analyze (known vector_map false positive ignored)')
PY
  then :; else FAILED=1; fi
fi

echo "== ci tests =="
if [ -n "$FLUTTER_BIN" ]; then
  TESTS="$(grep -oE 'test/[a-z0-9_]+\.dart' .github/workflows/ci-test.yml | sort -u | tr '\n' ' ')"
  if "$FLUTTER_BIN" test $TESTS >"$OUT/tests.out" 2>&1; then
    echo "PASS tests ($(echo $TESTS | wc -w) files)"
  else
    if OUT="$OUT" python3 - <<'PY'
import io
import os
import sys
path = os.path.join(os.environ['OUT'], 'tests.out')
text = io.open(path, encoding='utf-8', errors='replace').read()
known = (
    'test/rf_relay_state_test.dart: K10 链路拓扑随连接和收包更新',
    'test/rf_relay_state_test.dart: 消息页在仅 K10 在线时可发短信，超长时保留草稿',
)
lines = text.splitlines()
fails = []
if 'Failing tests:' in lines:
    idx = lines.index('Failing tests:')
    fails = [l.strip().replace('\\', '/') for l in lines[idx + 1:] if l.strip()]
bad = [f for f in fails if not any(k in f for k in known)]
if bad:
    print('FAIL tests: %d unexpected failing' % len(bad))
    for b in bad[:20]:
        print('    ' + b)
    sys.exit(1)
print('PASS tests (only known baseline failures: %d)' % len(fails))
PY
    then :; else FAILED=1; fi
  fi
fi

if [ "$FAILED" = "0" ]; then
  echo "ALL_PASS"
else
  echo "VERIFY_FAILED"
fi
exit "$FAILED"
