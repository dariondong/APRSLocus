import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/utils/gps_adaptive.dart';

/// 自适应 GPS 采样：静止/慢速降频、迟滞、精度门控。
///
/// 这些行为错了不会编译失败，只会表现成「还是烫」「定位迟钝」或「慢走时
/// 采样率来回跳」—— 所以钉在 CI 里。
void main() {
  group('自适应 GPS 采样', () {
    var t = DateTime(2026, 1, 1, 12);
    double lat = 22.5, lng = 114.0;

    void resetClock() {
      t = DateTime(2026, 1, 1, 12);
      lat = 22.5;
      lng = 114.0;
    }

    int? feed(
      GpsAdaptiveSampling s, {
      double? speed = 0.02,
      double accuracy = 5,
      int userSec = 1,
      double moveMps = 0,
      Duration step = const Duration(seconds: 1),
    }) {
      t = t.add(step);
      lat += moveMps * step.inMilliseconds / 1000 / 111320;
      return s.update(
        at: t,
        lat: lat,
        lng: lng,
        speedMps: speed,
        accuracyM: accuracy,
        userSec: userSec,
      );
    }

    void runStill(GpsAdaptiveSampling s, {int seconds = 90}) {
      for (var i = 0; i < seconds; i++) {
        feed(s);
      }
    }

    test('静止 45 秒后降到 15 秒采样', () {
      resetClock();
      final s = GpsAdaptiveSampling();
      int? last;
      for (var i = 0; i < 90; i++) {
        final ms = feed(s);
        if (ms != null) last = ms;
      }
      expect(s.phase, GpsMotionPhase.still);
      expect(last, 15000);
    });

    test('慢走（1.2 m/s）降到 5 秒，不跳到 1 秒', () {
      resetClock();
      final s = GpsAdaptiveSampling();
      runStill(s);
      int? last;
      for (var i = 0; i < 12; i++) {
        final ms = feed(
          s,
          speed: 1.2,
          moveMps: 1.2,
          step: const Duration(seconds: 5),
        );
        if (ms != null) last = ms;
      }
      expect(s.phase, GpsMotionPhase.slow);
      expect(last, 5000);
    });

    test('慢走后跑起来（4 m/s）回到 1 秒', () {
      resetClock();
      final s = GpsAdaptiveSampling();
      runStill(s);
      for (var i = 0; i < 12; i++) {
        feed(s, speed: 1.2, moveMps: 1.2, step: const Duration(seconds: 5));
      }
      int? last;
      for (var i = 0; i < 6; i++) {
        final ms = feed(
          s,
          speed: 4.0,
          moveMps: 4.0,
          step: const Duration(seconds: 5),
        );
        if (ms != null) last = ms;
      }
      expect(s.phase, GpsMotionPhase.moving);
      expect(last, 1000);
    });

    test('精度 > 60m 的粗点不参与判定', () {
      resetClock();
      final s = GpsAdaptiveSampling();
      runStill(s);
      expect(s.phase, GpsMotionPhase.still);
      final ms = feed(s, speed: 0, accuracy: 300);
      expect(ms, isNull);
      expect(s.phase, GpsMotionPhase.still);
    });

    test('用户选 10 秒：移动时 10 秒、静止时仍降到 15 秒', () {
      resetClock();
      final moving = GpsAdaptiveSampling();
      expect(feed(moving, speed: 4, moveMps: 4, userSec: 10), 10000);
      resetClock();
      final still = GpsAdaptiveSampling();
      int? last;
      for (var i = 0; i < 90; i++) {
        final ms = feed(still, userSec: 10);
        if (ms != null) last = ms;
      }
      expect(still.phase, GpsMotionPhase.still);
      expect(last, 15000);
    });

    test('定位中断超过 2 分钟后重置为移动档', () {
      resetClock();
      final s = GpsAdaptiveSampling();
      runStill(s);
      final ms = feed(s, step: const Duration(minutes: 3));
      expect(ms, 1000);
      expect(s.phase, GpsMotionPhase.moving);
    });
  });
}
