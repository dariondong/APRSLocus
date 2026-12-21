import 'package:aprslocus/utils/pos_quality.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('颗数不够算弱信号', () {
    expect(PosQuality.weakFix(sats: 3, accuracyM: 5), isTrue);
    expect(PosQuality.weakFix(sats: 4, accuracyM: 5), isTrue);
    expect(PosQuality.weakFix(sats: 5, accuracyM: 5), isFalse);
  });

  test('精度差也算弱信号', () {
    expect(PosQuality.weakFix(sats: 9, accuracyM: 45), isTrue);
    expect(PosQuality.weakFix(sats: 9, accuracyM: 12), isFalse);
  });

  test('这个源不说颗数时只看精度', () {
    expect(PosQuality.weakFix(sats: null, accuracyM: 80), isTrue);
    expect(PosQuality.weakFix(sats: null, accuracyM: 6), isFalse);
    expect(PosQuality.weakFix(sats: 0, accuracyM: 6), isFalse);
  });

  test('弱信号门限明显宽于正常门限', () {
    final normal = PosQuality.trackMinDistM(speedKmh: 30);
    expect(PosQuality.weakTrackMinDistM, greaterThan(normal));
    expect(PosQuality.weakTrackMinGapSec, greaterThan(PosQuality.trackMaxGapSec));
    expect(PosQuality.weakSkipAccuracyM, greaterThan(PosQuality.weakAccuracyM));
  });

  test('速度为 0 时即使位置大幅跳动也判静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 4; i++) {
      final lat = 30.0 + (i.isEven ? 0 : 0.001);
      final lng = 114.0 + (i.isEven ? 0 : 0.001);
      f.feed(lat, lng, 0, 10);
    }
    expect(f.still, isTrue);
  });

  test('低速且位置大幅抖动仍保持静止，不记录漂移点', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 8; i++) {
      final lat = 30.0 + (i.isEven ? 0 : 0.0012);
      final lng = 114.0 + (i.isEven ? 0 : 0.0012);
      f.feed(lat, lng, 1.2, 10, sensorMoving: false);
    }
    expect(f.still, isTrue);
  });

  test('加速度计明确静止时，速度毛刺下也判静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 6; i++) {
      final lat = 30.0 + (i.isEven ? 0 : 0.0015);
      final lng = 114.0 + (i.isEven ? 0 : 0.0015);
      f.feed(lat, lng, 8, 10, sensorMoving: false);
    }
    expect(f.still, isTrue);
  });

  test('加速度计说静止但 GPS 速度明显很高时，不误判静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 6; i++) {
      final lat = 30.0 + (i.isEven ? 0 : 0.0015);
      final lng = 114.0 + (i.isEven ? 0 : 0.0015);
      f.feed(lat, lng, 50, 10, sensorMoving: false);
    }
    expect(f.still, isFalse);
  });

  test('传感器没有采样时不把 unknown 当静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 6; i++) {
      final lat = 30.0 + (i.isEven ? 0 : 0.0015);
      final lng = 114.0 + (i.isEven ? 0 : 0.0015);
      f.feed(lat, lng, 8, 10, sensorMoving: null);
    }
    expect(f.still, isFalse);
  });

  test('加速度计说在动时，低速也不会误判静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 5; i++) {
      f.feed(30.0 + i * 0.0002, 114.0 + i * 0.0002, 0, 10,
          sensorMoving: true);
    }
    expect(f.still, isFalse);
  });

  test('正常移动速度不会被误判静止', () {
    final f = SelfFixFilter();
    for (var i = 0; i < 5; i++) {
      f.feed(30.0 + i * 0.0004, 114.0 + i * 0.0004, 6, 8);
    }
    expect(f.still, isFalse);
  });
}
