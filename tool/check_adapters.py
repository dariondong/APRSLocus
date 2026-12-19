#!/usr/bin/env python3
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
ADAPTERS_DIR = ROOT / 'lib' / 'app' / 'adapters'

FORBIDDEN = [
    (re.compile(r'app_container\.dart'), 'forbidden import of app_container.dart'),
    (re.compile(r'\bAppContainer\b'), 'forbidden reference to AppContainer'),
]


def main() -> int:
    if not ADAPTERS_DIR.exists():
        print('check_adapters: lib/app/adapters/ not found', file=sys.stderr)
        return 1
    issues = []
    files = sorted(ADAPTERS_DIR.rglob('*.dart'))
    for path in files:
        text = path.read_text(encoding='utf-8')
        rel = path.relative_to(ROOT).as_posix()
        for lineno, line in enumerate(text.splitlines(), 1):
            for pat, msg in FORBIDDEN:
                if pat.search(line):
                    issues.append(f'{rel}:{lineno}: {msg}: {line.strip()}')
    if issues:
        for issue in issues:
            print(issue, file=sys.stderr)
        print(f'check_adapters FAILED: {len(issues)} issue(s)', file=sys.stderr)
        return 1
    print(f'check_adapters ok: checked {len(files)} adapter files, 0 AppContainer references')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
