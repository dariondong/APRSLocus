library;

import 'dart:math' as math;

double fold180(double deg) {
  var d = deg.abs() % 360.0;
  if (d > 180.0) d = 360.0 - d;
  return d;
}

class TurnDotDetector {
  static const double maxStepDeg = 40.0;

  static const int maxDrops = 3;

  double? _last;
  DateTime? _lastAt;
  double? _ref;
  int _drops = 0;

  double deviationDeg = 0;

  double? get lastTrustedDeg => _last;

  void onCourse(double? course, DateTime at) {
    if (course == null) return;

    final prev = _last;
    final prevAt = _lastAt;
    if (prev != null && prevAt != null) {
      final dt = at.difference(prevAt).inMilliseconds / 1000.0;
      final allow = maxStepDeg * math.max(1.0, dt);
      if (fold180(course - prev) > allow) {
        _drops++;
        if (_drops < maxDrops) return;
      }
    }
    _drops = 0;
    _last = course;
    _lastAt = at;

    final base = _ref;
    if (base == null) {
      _ref = course;
      deviationDeg = 0;
      return;
    }
    deviationDeg = fold180(course - base);
  }

  void markSent() {
    final last = _last;
    if (last != null) _ref = last;
    deviationDeg = 0;
  }
}
