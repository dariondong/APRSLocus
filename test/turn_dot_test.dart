import 'package:aprslocus/utils/turn_dot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12, 0, 0);

  void feed(TurnDotDetector d, List<double> courses, {DateTime? from}) {
    var t = from ?? t0;
    for (final c in courses) {
      d.onCourse(c, t);
      t = t.add(const Duration(seconds: 1));
    }
  }

  group('fold180 最小夹角', () {
    test('环绕折算：359° → 1° 是 2°，不是 358°', () {
      expect(fold180(359.0 - 1.0), closeTo(2.0, 1e-9));
      expect(fold180(1.0 - 359.0), closeTo(2.0, 1e-9));
      expect(fold180(90.0), closeTo(90.0, 1e-9));
      expect(fold180(270.0), closeTo(90.0, 1e-9));
      expect(fold180(180.0), closeTo(180.0, 1e-9));
      expect(fold180(-45.0), closeTo(45.0, 1e-9));
    });
  });

  group('物理门：一帧跳太多就是野值', () {
    test('直路巡航 + 一帧 60° 野值 → 偏离判据完全不受影响', () {
      final d = TurnDotDetector();
      feed(d, List<double>.filled(10, 10.0));
      expect(d.deviationDeg, closeTo(0.0, 1e-9));

      d.onCourse(70.0, t0.add(const Duration(seconds: 10)));
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
      expect(d.lastTrustedDeg, closeTo(10.0, 1e-9));

      d.onCourse(10.0, t0.add(const Duration(seconds: 11)));
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
    });

    test('真实转向（22.5°/秒，发卡弯）要放行', () {
      final d = TurnDotDetector();
      feed(d, const [0.0, 0.0, 337.5, 315.0, 292.5, 270.0]);
      expect(d.deviationDeg, closeTo(90.0, 1e-9));
    });

    test('连续丢弃到上限后**重新同步**（否则永久失明）', () {
      final d = TurnDotDetector();
      feed(d, List<double>.filled(5, 0.0));
      var t = t0.add(const Duration(seconds: 5));
      var c = 0.0;
      for (var i = 0; i < 8; i++) {
        c = (c + 50.0) % 360.0;
        d.onCourse(c, t);
        t = t.add(const Duration(seconds: 1));
      }
      final lag = fold180(d.lastTrustedDeg! - c);
      expect(lag <= TurnDotDetector.maxStepDeg * TurnDotDetector.maxDrops, isTrue,
          reason: '可信航向落后 $lag°，超过 maxDrops 帧的转向量 —— 检测器没跟上');
    });

    test('稀疏采样（佳明那种 20 秒一个点）不会被误杀', () {
      final d = TurnDotDetector();
      d.onCourse(0.0, t0);
      d.onCourse(110.0, t0.add(const Duration(seconds: 20)));
      expect(d.deviationDeg, closeTo(110.0, 1e-9));
    });

    test('null 航向不动任何状态', () {
      final d = TurnDotDetector();
      feed(d, const [30.0, 30.0]);
      d.onCourse(null, t0.add(const Duration(seconds: 5)));
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
      expect(d.lastTrustedDeg, closeTo(30.0, 1e-9));
    });
  });

  group('markSent：基准要用**可信**航向', () {
    test('发送后判据归零，且基准不是野值', () {
      final d = TurnDotDetector();
      feed(d, List<double>.filled(5, 0.0));
      feed(d, const [35.0], from: t0.add(const Duration(seconds: 5)));
      expect(d.deviationDeg, closeTo(35.0, 1e-9));

      d.markSent();
      expect(d.deviationDeg, closeTo(0.0, 1e-9));

      d.onCourse(200.0, t0.add(const Duration(seconds: 6)));
      d.markSent();
      d.onCourse(35.0, t0.add(const Duration(seconds: 7)));
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
    });

    test('还没喂过航向时 markSent 不炸、判据保持 0', () {
      final d = TurnDotDetector();
      d.markSent();
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
      d.onCourse(120.0, t0);
      expect(d.deviationDeg, closeTo(0.0, 1e-9));
      d.onCourse(150.0, t0.add(const Duration(seconds: 1)));
      expect(d.deviationDeg, closeTo(30.0, 1e-9));
    });
  });

  test('常量与仿真一致（两端漂移就等于仿真在验另一个算法）', () {
    expect(TurnDotDetector.maxStepDeg, 40.0);
    expect(TurnDotDetector.maxDrops, 3);
  });
}
