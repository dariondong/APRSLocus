import 'package:flutter_test/flutter_test.dart';

import '../lib/perf_guard.dart';

/// 自动性能模式：掉帧进入、恢复退出、边界不抖。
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
    // 冷却期内不反复进出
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
      expect(g.add(900, now), isFalse); // 着色器编译 / 调试暂停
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
    // 90 帧里 3 帧 30ms ≈ 3.3%，低于 8% 阈值
    expect(changed, isFalse);
    expect(g.bad, isFalse);
  });
}
