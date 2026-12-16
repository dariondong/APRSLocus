#!/usr/bin/env python3
"""层依赖护栏：UI 层与 domain 层不得直接依赖 AppState（lib/state.dart）。

背景：AppState 是全局上帝对象，UI 层与 domain 层直接 import 它会让"删掉
AppState"这件事无法收口。本脚本把这条约束变成机器可检的规则。

白名单：tool/layer_rules_allow.txt，每行一条 "<rule> <相对路径>"，形如
    ui lib/ui/scenes/map/map_page.dart
白名单只用于迁移期的渐进收紧 —— 迁完一个文件就从白名单里删掉它，
白名单清空后本规则即成为全量门禁。
"""

from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ALLOW_FILE = os.path.join(ROOT, "tool", "layer_rules_allow.txt")

RULES = {
    "ui": os.path.join(ROOT, "lib", "ui"),
    "domain": os.path.join(ROOT, "lib", "domain"),
}

TARGET = "lib/state.dart"
IMPORT_RE = re.compile(r"""import\s+'([^']*state\.dart)'""")
PACKAGE_PREFIX = "package:aprslocus/"


def allowed() -> dict:
    table: dict = {name: set() for name in RULES}
    if not os.path.exists(ALLOW_FILE):
        return table
    with open(ALLOW_FILE, encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if len(parts) != 2:
                continue
            rule, path = parts
            if rule in table:
                table[rule].add(path.replace("\\", "/"))
    return table


def imports_state(file_path: str) -> bool:
    with open(file_path, encoding="utf-8") as handle:
        text = handle.read()
    for match in IMPORT_RE.finditer(text):
        target = match.group(1)
        if target.startswith(PACKAGE_PREFIX):
            if target[len(PACKAGE_PREFIX):].replace("\\", "/") == TARGET:
                return True
            continue
        base = os.path.dirname(file_path)
        resolved = os.path.normpath(os.path.join(base, target)).replace("\\", "/")
        if resolved.endswith(TARGET):
            return True
    return False


def collect_violations() -> list:
    found = []
    for rule, folder in RULES.items():
        if not os.path.isdir(folder):
            continue
        for dirpath, _dirnames, filenames in os.walk(folder):
            for name in filenames:
                if not name.endswith(".dart"):
                    continue
                full = os.path.join(dirpath, name)
                if not imports_state(full):
                    continue
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                found.append((rule, rel))
    return found


def write_allow() -> int:
    entries = sorted(collect_violations())
    lines = [
        "# 层依赖迁移期白名单：允许这些文件暂时直接 import lib/state.dart。",
        "# 每迁移完一个文件就删掉它对应的一行；白名单清空即为全量门禁。",
        "# 格式：<rule> <相对路径>   （rule 取值 ui / domain）",
        "",
    ]
    lines.extend(f"{rule} {rel}" for rule, rel in entries)
    with open(ALLOW_FILE, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    print(f"已写入白名单 {ALLOW_FILE}：{len(entries)} 条")
    return 0


def main() -> int:
    if "--write-allow" in sys.argv:
        return write_allow()
    allow = allowed()
    violations = []
    exempted = 0
    for rule, folder in RULES.items():
        if not os.path.isdir(folder):
            continue
        for dirpath, _dirnames, filenames in os.walk(folder):
            for name in filenames:
                if not name.endswith(".dart"):
                    continue
                full = os.path.join(dirpath, name)
                if not imports_state(full):
                    continue
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                if rel in allow[rule]:
                    exempted += 1
                    continue
                violations.append((rule, rel))
    if violations:
        print("层依赖检查失败：以下文件仍直接依赖 AppState（lib/state.dart）")
        for rule, rel in sorted(violations):
            print(f"  VIOLATION  {rule:6}  {rel}")
        print("迁移完成后请把它们从 tool/layer_rules_allow.txt 白名单里移除。")
        return 1
    print("层依赖检查通过：UI 层与 domain 层均未直接依赖 lib/state.dart。")
    print(f"  迁移期白名单剩余豁免：{exempted} 条（白名单清空后即为全量门禁）")
    return 0


if __name__ == "__main__":
    sys.exit(main())
