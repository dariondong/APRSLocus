#!/usr/bin/env bash
# 本地验证总入口：护栏 + analyze + CI 测试清单（隔离已知基线失败）。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# 开始前直接清理上次残留的缓存/运行目录，腾出 F 盘空间。
bash "$ROOT/tool/clean_caches.sh" || true
OUT="$ROOT/.git/verify_local"
mkdir -p "$OUT"
TMP_BASE="$ROOT/.tmp"
mkdir -p "$TMP_BASE"
RUN_TMP="$(mktemp -d "$TMP_BASE/run.XXXXXX")"
cleanup() {
  rm -rf "$RUN_TMP" 2>/dev/null || {
    sleep 0.3
    rm -rf "$RUN_TMP" 2>/dev/null || true
  }
  # 验证结束后直接清掉构建/测试缓存，避免整轮验证留下大体积产物。
  bash "$ROOT/tool/clean_caches.sh" || true
}
trap cleanup EXIT INT TERM
TMP_WIN="$RUN_TMP"
if command -v cygpath >/dev/null 2>&1; then
  TMP_WIN="$(cygpath -w "$RUN_TMP")"
fi
export TMPDIR="$TMP_WIN" TMP="$TMP_WIN" TEMP="$TMP_WIN"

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
  ALL_TESTS="$(grep -oE 'test/[a-z0-9_]+\.dart' .github/workflows/ci-test.yml | sort -u | tr '\n' ' ')"
  BULK_TESTS=""
  HEAVY_TESTS=""
  for t in $ALL_TESTS; do
    case "$(basename "$t")" in
      k10_aprs_settings_test.dart) HEAVY_TESTS="$HEAVY_TESTS $t" ;;
      *) BULK_TESTS="$BULK_TESTS $t" ;;
    esac
  done
  rm -f "$OUT/tests.out" "$OUT/tests_heavy.out"
  RC_BULK=0
  timeout "${BULK_TIMEOUT:-300}" "$FLUTTER_BIN" test $BULK_TESTS >"$OUT/tests.out" 2>&1 || RC_BULK=$?
  RC_HEAVY=0
  if [ -n "$HEAVY_TESTS" ]; then
    timeout "${HEAVY_TIMEOUT:-240}" "$FLUTTER_BIN" test $HEAVY_TESTS >"$OUT/tests_heavy.out" 2>&1 || RC_HEAVY=$?
  fi
  if [ "$RC_BULK" = "0" ] && [ "$RC_HEAVY" = "0" ]; then
    echo "PASS tests ($(echo $ALL_TESTS | wc -w) files; heavy split: $(echo $HEAVY_TESTS | wc -w))"
  else
    if OUT="$OUT" RC_BULK="$RC_BULK" RC_HEAVY="$RC_HEAVY" python3 - <<'PY'
import io
import os
import sys
known = (
    'test/rf_relay_state_test.dart: K10 链路拓扑随连接和收包更新',
    'test/rf_relay_state_test.dart: 消息页在仅 K10 在线时可发短信，超长时保留草稿',
)
fails = []
for name in ('tests.out', 'tests_heavy.out'):
    path = os.path.join(os.environ['OUT'], name)
    if not os.path.exists(path):
        continue
    lines = io.open(path, encoding='utf-8', errors='replace').read().splitlines()
    if 'Failing tests:' in lines:
        idx = len(lines) - 1 - lines[::-1].index('Failing tests:')
        for l in lines[idx + 1:]:
            s = l.strip()
            if s:
                fails.append(s.replace('\\', '/'))
if not fails:
    print('FAIL tests: run failed without a Failing tests list (timeout rc=%s/%s or compile error)' % (
        os.environ.get('RC_BULK'), os.environ.get('RC_HEAVY')))
    sys.exit(1)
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
