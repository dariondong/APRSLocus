#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""迁移期公共助手：把「钉在 lib/state.dart 单文件」的源码片段判据改成「在 lib/ 下某处」。

AppState 溶解后，逻辑会陆续搬到 lib/domain、lib/data、lib/ui 下的多个文件；
判据仍要求同一段代码存在，只是不再限定它必须留在 state.dart。
"""
import io
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

_TEXT = None


def lib_text():
    global _TEXT
    if _TEXT is None:
        parts = []
        for base, dirs, files in os.walk(os.path.join(ROOT, 'lib')):
            dirs.sort()
            for fn in sorted(files):
                if fn.endswith('.dart'):
                    parts.append(io.open(os.path.join(base, fn), encoding='utf-8').read())
        _TEXT = '\n'.join(parts)
    return _TEXT
