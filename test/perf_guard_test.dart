import 'package:flutter_test/flutter_test.dart';

import '../lib/utils/perf_guard.dart';

void main() {
  test('持续掉帧进入，稳定 10 秒后退出', () {
    final g = PerfGuard();
    var now = DateTime(2026, 1, 1, 12);
    for (var i = 0; i < 30; i++) {
      now = now.add(const Duration(milliseconds: 100));
      expect(g.add(10, now), isFalse);
    }
    var entered = false;
    for (var i = 0; i < 20; i++) {
      now = now.add(const Duration(milliseconds: 100));
      if (g.add(40, now)) entered = true;
    }
    expect(entered, isTrue);
    expect(g.bad, isTrue);
    for (var i = 0; i < 20; i++) {
      now = now.add(const Duration(seconds: 1));
      expect(g.add(40, now), isFalse);
    }
    now = now.add(const Duration(seconds: 31));
    var exited = false;
    for (var i = 0; i < 400; i++) {
      now = now.add(const Duration(milliseconds: 100));
      if (g.add(10, now)) {
        expect(g.bad, isFalse);
        exited = true;
        break;
      }
    }
    expect(exited, isTrue);
  });

  test('启动长帧和异常值被忽略', () {
    final g = PerfGuard();
    var now = DateTime(2026, 1, 1, 12);
    for (var i = 0; i < 20; i++) {
      now = now.add(const Duration(milliseconds: 100));
      expect(g.add(900, now), isFalse);
    }
    expect(g.bad, isFalse);
    expect(g.frames, 0);
  });

  test('窗内掉帧不够多不进入', () {
    final g = PerfGuard();
    var now = DateTime(2026, 1, 1, 12);
    var changed = false;
    for (var i = 0; i < 90; i++) {
      now = now.add(const Duration(milliseconds: 100));
      if (g.add(i % 40 == 0 ? 30 : 10, now)) changed = true;
    }
    expect(changed, isFalse);
    expect(g.bad, isFalse);
  });
}
