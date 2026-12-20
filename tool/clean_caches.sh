#!/usr/bin/env bash
# 直接删除（不经回收站）仓库内可再生的缓存与临时运行目录，立即回收 F 盘空间。
# 保留 .dart_tool/hooks_runner（内含 sqlite3 原生资源缓存，删除后会触发联网重新下载）
# 与 build/native_assets（永不清除）。
# 用法: clean_caches.sh [--tmp-only] [--keep <abs-path>]...
#   --tmp-only  只清理 .tmp/run.*（供 flutter_local 启动前清理其他残留运行目录）
#   --keep      保留指定绝对路径（如本次运行自己的 RUN_TMP）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -f "$ROOT/pubspec.yaml" ]; then
  echo "clean_caches: unexpected root $ROOT (no pubspec.yaml)" >&2
  exit 1
fi

TMP_ONLY=0
KEEP_PATHS=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --tmp-only) TMP_ONLY=1 ;;
    --keep)
      shift
      [ "$#" -gt 0 ] || { echo "clean_caches: --keep needs a path" >&2; exit 2; }
      KEEP_PATHS+=("$1")
      ;;
    *) echo "clean_caches: unknown argument $1" >&2; exit 2 ;;
  esac
  shift
done

RC=0
REMOVED=0

is_kept() {
  local abs="$1" keep
  for keep in "${KEEP_PATHS[@]:-}"; do
    [ -n "$keep" ] && [ "$abs" = "$keep" ] && return 0
  done
  return 1
}

remove_rel() {
  local rel="$1"
  local abs="$ROOT/$rel"
  local protected="$ROOT/build/native_assets"
  case "$abs" in
    "$protected"|"$protected"/*)
      return 0
      ;;
  esac
  if [ -e "$abs" ] || [ -L "$abs" ]; then
    if is_kept "$abs"; then
      return 0
    fi
    if rm -rf -- "$abs" 2>/dev/null; then
      echo "removed $rel"
      REMOVED=$((REMOVED + 1))
    else
      echo "WARN failed to remove $rel" >&2
      RC=1
    fi
  fi
}

# 残留的验证/测试临时运行目录（只匹配 .tmp/run.*，不碰 .tmp 下其它内容）
shopt -s nullglob
for p in "$ROOT"/.tmp/run.*; do
  remove_rel ".tmp/$(basename "$p")"
done
shopt -u nullglob

if [ "$TMP_ONLY" != "1" ]; then
  remove_rel "build/test_cache"
  remove_rel "build/unit_test_assets"
  remove_rel ".dart_tool/flutter_build"
  if [ -d "$ROOT/build" ]; then
    while IFS= read -r -d '' f; do
      remove_rel "${f#"$ROOT"/}"
    done < <(find "$ROOT/build" -type f -name '*.dill' -print0 2>/dev/null || true)
  fi
fi

if command -v df >/dev/null 2>&1; then
  FREE_KB="$(df -Pk "$ROOT" 2>/dev/null | awk 'NR==2 {print $4}' || true)"
  if [ -n "${FREE_KB:-}" ]; then
    awk -v kb="$FREE_KB" 'BEGIN { printf "free space: %.2f GB\n", kb / 1048576 }'
  fi
fi

if [ "$TMP_ONLY" != "1" ] && [ "$REMOVED" = "0" ]; then
  echo "no caches to remove"
fi
exit "$RC"
