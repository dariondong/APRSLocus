#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""转发成员护栏：AppContainer 里的纯转发成员（getter / setter / 转发调用）只许减不许增。

背景：`lib/app/app_container.dart` 的 AppContainer 是旧上帝类的收口对象，里面
大量成员只是 `=> 目标.xxx` 的门面。清理是渐进式的：新代码不得再往容器上加转发，
已有的只能按基线递减。

判据（只数单行箭头转发）：
  getter：  T get name => target.path;
  setter：  set name(T v) => target.path = v;
  转发调用：T name(...) => target.path(...);

基线：tool/forwarders_baseline.txt 里的整数（当前允许的最大转发成员数）。
每清理一批就把基线下调到当前值；超过基线即失败。

用法：python3 tool/check_forwarders.py [--write-baseline]
退出码 0 = 未超基线；1 = 新增了转发成员或基线文件异常。
"""

from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, 'lib', 'app', 'app_container.dart')
BASELINE = os.path.join(ROOT, 'tool', 'forwarders_baseline.txt')

GET_RE = re.compile(
    r'(?:@override\s+)?(?:static\s+)?[\w<>,\?\[\] ]+\s+get\s+(\w+)\s*=>\s*[\w\.]+(?:\(\))?\s*;$')
SET_RE = re.compile(
    r'(?:@override\s+)?set\s+(\w+)\s*\([^)]*\)\s*=>\s*[\w\.]+\s*=\s*[^;]+;$')
CALL_RE = re.compile(
    r'(?:@override\s+)?[\w<>,\?\[\] ]+\s+(\w+)\s*\([^)]*\)\s*=>\s*[\w\.]+\([^;]*\);$')


def collect():
    lines = open(TARGET, encoding='utf-8').read().split('\n')
    start = next(
        (i for i, l in enumerate(lines) if l.startswith('class AppContainer')),
        None)
    if start is None:
        return []
    end = len(lines)
    for j in range(start + 1, len(lines)):
        if re.match(r'(?:abstract\s+|final\s+|base\s+|sealed\s+)?class\s+\w+', lines[j]):
            end = j
            break
    found = []
    for i in range(start + 1, end):
        s = lines[i].strip()
        m = GET_RE.match(s)
        if m:
            found.append(('get', m.group(1), i + 1))
            continue
        m = SET_RE.match(s)
        if m:
            found.append(('set', m.group(1), i + 1))
            continue
        m = CALL_RE.match(s)
        if m:
            found.append(('call', m.group(1), i + 1))
    return found


def read_baseline():
    if not os.path.exists(BASELINE):
        return None
    for line in open(BASELINE, encoding='utf-8'):
        line = line.strip()
        if line and not line.startswith('#'):
            try:
                return int(line)
            except ValueError:
                return None
    return None


def main() -> int:
    found = collect()
    if '--write-baseline' in sys.argv:
        with open(BASELINE, 'w', encoding='utf-8') as handle:
            handle.write('# AppContainer 允许的最大转发成员数（只许减不许增）\n')
            handle.write(f'{len(found)}\n')
        print(f'已写入基线：{len(found)} 个转发成员')
        return 0
    base = read_baseline()
    if base is None:
        print(f'基线文件缺失或格式错误：{BASELINE}')
        return 1
    if len(found) > base:
        print(f'转发成员检查失败：当前 {len(found)} 个，超过基线 {base}（新增 {len(found) - base} 个）')
        for kind, name, ln in found:
            print(f'  {kind:4} {name}  (line {ln})')
        return 1
    print(f'转发成员检查通过：{len(found)} 个（基线 {base}，剩余额度 {base - len(found)}）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
