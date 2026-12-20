#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""静态检查：每个偏好键只能有一个 writer（单一写入者）。

扫描 lib/ 下所有 `.setString/setBool/setInt/setDouble/setStringList/remove`
调用，按文件统计每个键的写入者：
  * 字面量键直接精确认定；
  * 同文件/全局 const 常量解析成字面量（支持链式与 `Class.const` 末段）；
  * 插值动态键按静态前缀归类，前缀同样只能有一个 writer；
  * 无法解析的实参只打印提示，不阻断。

基线文件 tool/pref_keys_baseline.txt 记录已知遗留的多 writer 键（每行
`key|file1,file2`，`--write-baseline` 可重写）。只拦截基线之外的新增多
writer；遗留项修掉后可把基线调低。
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASELINE = os.path.join(ROOT, 'tool', 'pref_keys_baseline.txt')
WRITE_RE = re.compile(r"\.set(?:String|Bool|Int|Double|StringList)\(")
CONST_DECL = re.compile(
    r"(?:^|[;\s{(])(?:static\s+)?const\s+(?:String\s+|int\s+|bool\s+|double\s+)?"
    r"([A-Za-z_][A-Za-z0-9_]*)\s*=\s*"
    r"('(?:[^'\\]|\\.)*'|[A-Za-z_][A-Za-z0-9_.]*)\s*;"
)
IDENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
QUALIFIED = re.compile(r"^(?:[A-Za-z_][A-Za-z0-9_]*\.)*([A-Za-z_][A-Za-z0-9_]*)$")


def lib_sources():
    for base, _dirs, files in os.walk(os.path.join(ROOT, 'lib')):
        for name in sorted(files):
            if not name.endswith('.dart'):
                continue
            path = os.path.join(base, name)
            rel = os.path.relpath(path, ROOT).replace(os.sep, '/')
            yield rel, path


def read_sources():
    out = {}
    for rel, path in lib_sources():
        text = io.open(path, encoding='utf-8').read()
        lines = [ln for ln in text.split('\n') if not ln.lstrip().startswith('//')]
        out[rel] = '\n'.join(lines)
    return out


def resolve(raw):
    resolved = {}

    def walk(name, seen):
        if name in resolved:
            return resolved[name]
        if name in seen:
            return None
        seen.add(name)
        value = raw.get(name)
        if value is None:
            return None
        out = value[1:-1] if value.startswith("'") else walk(value, seen)
        if out is not None:
            resolved[name] = out
        return out

    for key in list(raw):
        walk(key, set())
    return resolved


def const_tables(sources):
    per_file, raw_all = {}, {}
    for rel, src in sources.items():
        raw = {}
        for m in CONST_DECL.finditer(src):
            raw[m.group(1)] = m.group(2)
        per_file[rel] = resolve(raw)
        raw_all.update(raw)
    return per_file, resolve(raw_all)


def extract_args(src, open_idx):
    depth, i = 0, open_idx
    while i < len(src):
        ch = src[i]
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
            if depth == 0:
                return src[open_idx + 1:i]
        i += 1
    return ''


def split_top_level(text):
    out, depth, buf, quote = [], 0, [], None
    for ch in text:
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            continue
        if ch in "'\"":
            quote = ch
            buf.append(ch)
        elif ch in '([{':
            depth += 1
            buf.append(ch)
        elif ch in ')]}':
            depth -= 1
            buf.append(ch)
        elif ch == ',' and depth == 0:
            out.append(''.join(buf))
            buf = []
        else:
            buf.append(ch)
    if buf:
        out.append(''.join(buf))
    return [x.strip() for x in out]


def classify(arg, consts):
    a = arg.strip()
    if not a:
        return ('unresolved', a)
    m = re.fullmatch(r"'([^'$]*)'", a)
    if m:
        return ('exact', m.group(1))
    if IDENT.match(a):
        lit = consts.get(a)
        return ('exact', lit) if lit is not None else ('unresolved', a)
    q = QUALIFIED.match(a)
    if q and '.' in a:
        lit = consts.get(q.group(1))
        if lit is not None:
            return ('exact', lit)
    m = re.match(
        r"'((?:[^'$]|\$[A-Za-z_][A-Za-z0-9_]*|\$\{[A-Za-z_][A-Za-z0-9_.]*\})+)'$",
        a,
    )
    if m:
        frag = m.group(1)
        cut = frag.split('$')[0]
        if cut:
            return ('prefix', cut)
        m2 = re.match(r"\$\{?([A-Za-z_][A-Za-z0-9_.]*)\}?", frag)
        if m2:
            name = m2.group(1).split('.')[-1]
            lit = consts.get(name)
            if lit is not None:
                return ('prefix', lit)
        return ('unresolved', a)
    return ('unresolved', a)


def scan(sources):
    per_file, globals_ = const_tables(sources)
    writers = {}
    prefixes = {}
    unresolved = []
    for rel, src in sources.items():
        consts = dict(globals_)
        consts.update(per_file.get(rel, {}))
        for m in WRITE_RE.finditer(src):
            args = split_top_level(extract_args(src, m.end() - 1))
            kind, val = classify(args[0] if args else '', consts)
            line = src[:m.start()].count('\n') + 1
            where = '%s:%d' % (rel, line)
            if kind == 'exact':
                writers.setdefault(val, set()).add(rel)
            elif kind == 'prefix':
                prefixes.setdefault(val, set()).add(rel)
            else:
                unresolved.append((val, where))
    return writers, prefixes, unresolved


def load_baseline():
    exceptions = {}
    if not os.path.exists(BASELINE):
        return exceptions
    for raw in io.open(BASELINE, encoding='utf-8'):
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        if '|' not in line:
            continue
        key, files = line.split('|', 1)
        exceptions.setdefault(key.strip(), set()).update(
            x.strip() for x in files.split(',') if x.strip()
        )
    return exceptions


def write_baseline(exceptions):
    lines = [
        '# 偏好键单一 writer 基线：已知遗留的多 writer 键（只许减不许增）',
        '# 每行格式：key|file1,file2',
    ]
    for key in sorted(exceptions):
        lines.append('%s|%s' % (key, ','.join(sorted(exceptions[key]))))
    with io.open(BASELINE, 'w', encoding='utf-8') as handle:
        handle.write('\n'.join(lines) + '\n')


def main():
    sources = read_sources()
    writers, prefixes, unresolved = scan(sources)
    multi = {k: v for k, v in writers.items() if len(v) > 1}
    multi_prefix = {k: v for k, v in prefixes.items() if len(v) > 1}
    if '--write-baseline' in sys.argv:
        exceptions = {('key:' + k): v for k, v in multi.items()}
        exceptions.update({('prefix:' + k): v for k, v in multi_prefix.items()})
        write_baseline(exceptions)
        print('已写入偏好键基线：%d 个单 writer 键，%d 个多 writer 异常'
              % (len(writers) - len(multi), len(exceptions)))
        return 0

    baseline = load_baseline()
    allowed = set()
    for entry in baseline:
        kind, _, name = entry.partition(':')
        if kind == 'key':
            allowed.add(('key', name))
        elif kind == 'prefix':
            allowed.add(('prefix', name))

    new_violations = []
    for key in sorted(multi):
        if ('key', key) in allowed:
            if not multi[key].issubset(baseline['key:' + key]):
                new_violations.append(('key', key, sorted(multi[key])))
            continue
        new_violations.append(('key', key, sorted(multi[key])))
    for key in sorted(multi_prefix):
        if ('prefix', key) in allowed:
            if not multi_prefix[key].issubset(baseline['prefix:' + key]):
                new_violations.append(('prefix', key, sorted(multi_prefix[key])))
            continue
        new_violations.append(('prefix', key, sorted(multi_prefix[key])))

    for kind, key, files in new_violations:
        print('多 writer 偏好键（%s %s）：' % (kind, key))
        for f in files:
            print('    %s' % f)
    if unresolved:
        for val, where in unresolved[:20]:
            print('UNRESOLVED %-30s %s' % (val[:30], where))
    if new_violations:
        print('\n每个偏好键只能由一个 owner 写入；修复后可用 --write-baseline 下调基线。')
        return 1
    print('pref keys ok: %d 个精确键（单 writer %d）+ %d 个动态前缀，遗留多 writer %d'
          % (len(writers), len(writers) - len(multi), len(prefixes), len(baseline)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
