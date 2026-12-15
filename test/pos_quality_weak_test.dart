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
}
