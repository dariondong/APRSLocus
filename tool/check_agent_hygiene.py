#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""子 Agent 合入门禁：Dart 源码禁手写注释、禁未来 AI 标记，并告警典型防御性写法。

硬失败：任何非指令注释（含 ai_comment_for_future_ai / TODO / FIXME / HACK）。
告警（不阻断）：空 catch、`?? null` 等兜底分支，数量受 tool/defensive_baseline.txt 约束；新增即失败。
"""
import bisect
import io
import os
import re
import sys

from check_dart_comments import DartScanner, is_allowed, skipped

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASELINE = os.path.join(ROOT, 'tool', 'defensive_baseline.txt')

MARKERS = ('ai_comment_for_future_ai',)
WORD_MARKERS = re.compile(r'\b(TODO|FIXME|HACK)\b')
DEFENSIVE = (
    (re.compile(r'catch\s*\([^)]*\)\s*\{\s*\}'), '空 catch 吞异常'),
    (re.compile(r'\?\?\s*null\b'), '?? null 掩盖缺失'),
)


def load_baseline():
    result = {}
    if not os.path.exists(BASELINE):
        return result
    for line in io.open(BASELINE, encoding='utf-8').read().splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        parts = line.split('|')
        if len(parts) == 3:
            try:
                result[(parts[0], parts[2])] = int(parts[1])
            except ValueError:
                continue
    return result


def main():
    hard = []
    warn = []
    files = []
    baseline = load_baseline()
    for top in ('lib', 'test', 'tool'):
        root = os.path.join(ROOT, top)
        for base, _dirs, names in os.walk(root):
            for name in sorted(names):
                if not name.endswith('.dart'):
                    continue
                path = os.path.join(base, name)
                rel = os.path.relpath(path, ROOT).replace(os.sep, '/')
                if skipped(rel):
                    continue
                files.append((rel, path))
    files.sort()

    for rel, path in files:
        text = io.open(path, encoding='utf-8').read()
        line_starts = [0]
        idx = text.find('\n')
        while idx != -1:
            line_starts.append(idx + 1)
            idx = text.find('\n', idx + 1)
        for offset, kind, content in DartScanner(text).scan():
            if is_allowed(content):
                continue
            line = bisect.bisect_right(line_starts, offset)
            snippet = content.strip()[:80]
            hard.append('%s:%d: 手写注释 // %s' % (rel, line, snippet))
        for marker in MARKERS:
            start = 0
            while True:
                pos = text.find(marker, start)
                if pos < 0:
                    break
                line = bisect.bisect_right(line_starts, pos)
                hard.append('%s:%d: 禁止标记 %s' % (rel, line, marker))
                start = pos + len(marker)
        for m in WORD_MARKERS.finditer(text):
            line = bisect.bisect_right(line_starts, m.start())
            hard.append('%s:%d: 禁止标记 %s' % (rel, line, m.group(1)))
        for pat, what in DEFENSIVE:
            for m in pat.finditer(text):
                line = bisect.bisect_right(line_starts, m.start())
                warn.append('%s:%d: %s' % (rel, line, what))

    counts = {}
    for item in warn:
        parts = item.split(':', 2)
        if len(parts) != 3:
            continue
        key = (parts[0], parts[2].strip())
        counts[key] = counts.get(key, 0) + 1
    for (rel, what), n in sorted(counts.items()):
        allowed = baseline.get((rel, what), 0)
        if n > allowed:
            hard.append('%s: 新增 %d 处%s（基线 %d）' % (rel, n - allowed, what, allowed))

    if hard:
        print('子 Agent 卫生检查失败：')
        for item in hard:
            print('  HARD  ' + item)
    if warn:
        print('防御性写法告警（人工审查是否真的需要兜底）：')
        for item in warn:
            print('  WARN  ' + item)
    if hard:
        return 1
    print('agent hygiene ok: 检查了 %d 个 Dart 文件，无注释/禁止标记，%d 条基线内防御性告警（新增 0）'
          % (len(files), len(warn)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
