#!/usr/bin/env python3
"""层依赖护栏：
1. 全仓（lib/ 与 test/）不得直接依赖已删除的 AppState（lib/state.dart）。
2. 零容忍反向依赖：
   - lib/domain/ 不得依赖 lib/data/、lib/ui/ 或 lib/app/
   - lib/data/ 不得依赖 lib/ui/ 或 lib/app/
   - lib/ui/ 不得依赖 lib/app/
3. 只减不增白名单（tool/layer_edge_allow.txt）：
   - lib/ui/ -> lib/data/
   - lib/model/ -> lib/domain/
"""

from __future__ import annotations

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ALLOW_FILE = os.path.join(ROOT, "tool", "layer_rules_allow.txt")
EDGE_ALLOW_FILE = os.path.join(ROOT, "tool", "layer_edge_allow.txt")

RULES = {
    "ui": os.path.join(ROOT, "lib", "ui"),
    "domain": os.path.join(ROOT, "lib", "domain"),
}

TARGET = "lib/state.dart"
IMPORT_RE = re.compile(r"""import\s+'([^']*state\.dart)'""")
DIRECTIVE_RE = re.compile(r"""^\s*(?:import|export|part)\s+['"]([^'"]+)['"]""", re.M)
ZERO_TOLERANCE_RULES = {
    "domain": ("data", "ui", "app"),
    "data": ("ui", "app"),
    "ui": ("app",),
}
RATCHET_RULES = {
    "ui": ("data",),
    "model": ("domain",),
}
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


def collect_cross_layer_edges(rule_map: dict) -> list:
    found = set()
    lib_dir = os.path.join(ROOT, "lib")
    for src_top, forbidden_tops in rule_map.items():
        src_dir = os.path.join(lib_dir, src_top)
        if not os.path.isdir(src_dir):
            continue
        for dirpath, _dirnames, filenames in os.walk(src_dir):
            for name in sorted(filenames):
                if not name.endswith(".dart"):
                    continue
                full = os.path.join(dirpath, name)
                with open(full, encoding="utf-8") as handle:
                    text = handle.read()
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                for match in DIRECTIVE_RE.finditer(text):
                    target = match.group(1)
                    if target.startswith("dart:"):
                        continue
                    if target.startswith(PACKAGE_PREFIX):
                        sub = target[len(PACKAGE_PREFIX):].replace("\\", "/")
                    elif target.startswith("package:"):
                        continue
                    else:
                        resolved = os.path.normpath(os.path.join(dirpath, target))
                        sub = os.path.relpath(resolved, lib_dir).replace("\\", "/")
                    top = sub.split("/", 1)[0]
                    if top in forbidden_tops:
                        found.add((f"{src_top}->{top}", f"{rel} -> lib/{sub}"))
    return sorted(found)


def read_edge_allow() -> set:
    allowed_edges = set()
    if not os.path.exists(EDGE_ALLOW_FILE):
        return allowed_edges
    with open(EDGE_ALLOW_FILE, encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 1)
            if len(parts) == 2:
                allowed_edges.add((parts[0], parts[1]))
    return allowed_edges


def write_edge_allow() -> int:
    entries = collect_cross_layer_edges(RATCHET_RULES)
    lines = [
        "# 跨层依赖迁移期棘轮白名单（只减不增）：",
        "# 仅用于存量 ui->data 与 model->domain 依赖；新增边会被 check_layer_rules.py 拦截。",
        "# 清理掉某条边后，运行 python tool/check_layer_rules.py --write-edge-allow 收缩基线。",
        "# 格式：<rule> <src> -> <dst>",
        "",
    ]
    lines.extend(f"{rule} {edge}" for rule, edge in entries)
    with open(EDGE_ALLOW_FILE, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    print(f"已写入棘轮白名单 {EDGE_ALLOW_FILE}：{len(entries)} 条")
    return 0


def main() -> int:
    if "--write-allow" in sys.argv:
        return write_allow()
    if "--write-edge-allow" in sys.argv:
        return write_edge_allow()
    if os.path.exists(os.path.join(ROOT, TARGET)):
        print(f"层依赖检查失败：{TARGET} 仍存在，应已物理删除。")
        return 1
    violations = []
    for folder in (os.path.join(ROOT, "lib"), os.path.join(ROOT, "test")):
        if not os.path.isdir(folder):
            continue
        for dirpath, _dirnames, filenames in os.walk(folder):
            for name in filenames:
                if not name.endswith(".dart"):
                    continue
                full = os.path.join(dirpath, name)
                if imports_state(full):
                    rel = os.path.relpath(full, ROOT).replace("\\", "/")
                    violations.append(("import", rel))
    violations.extend(collect_cross_layer_edges(ZERO_TOLERANCE_RULES))
    allowed_edges = read_edge_allow()
    for rule, edge in collect_cross_layer_edges(RATCHET_RULES):
        if (rule, edge) not in allowed_edges:
            violations.append((rule, edge))
    if violations:
        print("层依赖检查失败：发现以下违例")
        for rule, rel in sorted(violations):
            print(f"  VIOLATION  {rule:12}  {rel}")
        return 1
    print(
        "层依赖检查通过：lib/state.dart 已删除且全仓零引用；"
        "domain->data/ui/app、data->ui/app、ui->app 零违规；"
        f"ui->data 与 model->domain 未超出白名单（基线 {len(allowed_edges)} 条）。"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
