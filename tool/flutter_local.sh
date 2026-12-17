#!/usr/bin/env bash
# 所有本地 flutter 调用的统一入口：把 TMP/TEMP 指向仓库内 F: 盘的 .tmp，避免测试产物落到 C 盘。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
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
if [ -z "$FLUTTER_BIN" ]; then
  echo "flutter not found (set FLUTTER=/path/to/flutter)" >&2
  exit 127
fi
exec "$FLUTTER_BIN" "$@"
