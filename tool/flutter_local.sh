#!/usr/bin/env bash
# 所有本地 flutter 调用的统一入口：每次调用使用独立临时目录（仓库内 F: 盘 .tmp），退出即清理，避免产物落 C 盘或残留。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP_BASE="$ROOT/.tmp"
mkdir -p "$TMP_BASE"
RUN_TMP="$(mktemp -d "$TMP_BASE/run.XXXXXX")"
cleanup() {
  rm -rf "$RUN_TMP" 2>/dev/null || {
    sleep 0.3
    rm -rf "$RUN_TMP" 2>/dev/null || true
  }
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
if [ -z "$FLUTTER_BIN" ]; then
  echo "flutter not found (set FLUTTER=/path/to/flutter)" >&2
  exit 127
fi
rc=0
"$FLUTTER_BIN" "$@" || rc=$?
exit "$rc"
