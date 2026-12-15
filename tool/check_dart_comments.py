#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""静态检查：lib/ 下手写 Dart 源码不允许出现普通注释。

只允许工具指令注释，且其去掉 `//` 与首尾空白后的内容必须以以下之一开头：

  ignore:
  ignore_for_file:
  @dart=
  coverage:ignore
  dart format

字符串字面量（单双引号、三引号、raw 字符串、插值里的嵌套表达式）与块注释里的
`//` 都不算行注释；块注释按 Dart 规则支持嵌套。生成的
`lib/l10n/app_localizations*.dart` 豁免。

用法：python3 tool/check_dart_comments.py
退出码 0 = 干净；1 = 发现不允许的注释（列出文件与行号）。
"""

import bisect
import io
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, 'lib')

ALLOWED_PREFIXES = (
    'ignore:',
    'ignore_for_file:',
    '@dart=',
    'coverage:ignore',
    'dart format',
)


def is_ident_start(ch):
    return ch.isalpha() or ch == '_' or ch == '$'


def is_ident_part(ch):
    return ch.isalnum() or ch == '_' or ch == '$'


class DartScanner:
    def __init__(self, source):
        self.s = source
        self.n = len(source)
        self.i = 0
        self.comments = []

    def scan(self):
        self._scan_code(end_on_brace=False)
        return self.comments

    def _scan_code(self, end_on_brace):
        s = self.s
        n = self.n
        depth = 0
        while self.i < n:
            c = s[self.i]
            nxt = s[self.i + 1] if self.i + 1 < n else ''

            if end_on_brace:
                if c == '{':
                    depth += 1
                    self.i += 1
                    continue
                if c == '}':
                    if depth == 0:
                        self.i += 1
                        return
                    depth -= 1
                    self.i += 1
                    continue

            if c == '/' and nxt == '/':
                start = self.i
                j = s.find('\n', self.i + 2)
                if j == -1:
                    j = n
                content = s[self.i + 2:j]
                self.comments.append((start, 'line', content))
                self.i = j
                continue

            if c == '/' and nxt == '*':
                start = self.i
                self.i += 2
                body_start = self.i
                nest = 1
                while self.i < n and nest > 0:
                    if s[self.i] == '/' and self.i + 1 < n and s[self.i + 1] == '*':
                        nest += 1
                        self.i += 2
                    elif s[self.i] == '*' and self.i + 1 < n and s[self.i + 1] == '/':
                        nest -= 1
                        self.i += 2
                    else:
                        self.i += 1
                body_end = self.i - 2 if nest == 0 else self.i
                content = s[body_start:body_end]
                self.comments.append((start, 'block', content))
                continue

            if c == 'r' or c == 'R':
                if (self.i + 1 < n and s[self.i + 1] in ('"', "'")
                        and (self.i == 0 or not is_ident_part(s[self.i - 1]))):
                    self.i += 1
                    self._scan_string(raw=True)
                    continue

            if c == '"' or c == "'":
                self._scan_string(raw=False)
                continue

            if is_ident_start(c):
                self.i += 1
                while self.i < n and is_ident_part(s[self.i]):
                    self.i += 1
                continue

            self.i += 1

    def _scan_string(self, raw):
        s = self.s
        n = self.n
        quote = s[self.i]
        triple = s[self.i:self.i + 3] == quote * 3
        delim = quote * 3 if triple else quote
        self.i += len(delim)
        while self.i < n:
            c = s[self.i]
            if not raw and c == '\\':
                self.i += 2
                continue
            if triple:
                if s.startswith(delim, self.i):
                    self.i += 3
                    return
            else:
                if c == quote:
                    self.i += 1
                    return
                if c == '\n':
                    return
            if not raw and c == '$':
                if self.i + 1 < n and s[self.i + 1] == '{':
                    self.i += 2
                    self._scan_code(end_on_brace=True)
                    continue
                if self.i + 1 < n and is_ident_start(s[self.i + 1]):
                    self.i += 2
                    while self.i < n and is_ident_part(s[self.i]):
                        self.i += 1
                    continue
            self.i += 1


def is_allowed(content):
    stripped = content.strip()
    return any(stripped.startswith(prefix) for prefix in ALLOWED_PREFIXES)


def skipped(rel):
    base = os.path.basename(rel)
    return rel.startswith('lib/l10n/') and base.startswith('app_localizations') and base.endswith('.dart')


def main():
    files = []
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

    violations = []
    directive_count = 0
    for rel, path in files:
        text = io.open(path, encoding='utf-8').read()
        line_starts = [0]
        idx = text.find('\n')
        while idx != -1:
            line_starts.append(idx + 1)
            idx = text.find('\n', idx + 1)
        for offset, kind, content in DartScanner(text).scan():
            if is_allowed(content):
                directive_count += 1
                continue
            line = bisect.bisect_right(line_starts, offset)
            snippet = content.strip()
            if len(snippet) > 80:
                snippet = snippet[:77] + '...'
            if kind == 'block':
                detail = '/* %s */' % snippet
            else:
                detail = '// %s' % snippet
            violations.append((rel, line, detail))

    if violations:
        print('发现手写 Dart 注释（只允许 ignore: / ignore_for_file: / @dart= / '
              'coverage:ignore / dart format 指令）：')
        for rel, line, detail in violations:
            print('  %s:%d: %s' % (rel, line, detail))
        print('共 %d 处。' % len(violations))
        return 1

    print('dart comments ok: 检查了 %d 个文件，%d 条允许的指令注释，无违规注释'
          % (len(files), directive_count))
    return 0


if __name__ == '__main__':
    sys.exit(main())
