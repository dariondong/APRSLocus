import 'dart:math' as math;

import 'geo.dart';

class PosQuality {
  PosQuality._();

  static double trackMinDistM({double? speedKmh, double dtSec = refWindowSec}) {
    final v = (speedKmh ?? 0).clamp(0.0, 400.0);
    final dt = dtSec.clamp(1.0, 300.0);
    final travel = v * 1000 / 3600 * dt;
    return (travel * 0.35).clamp(8.0, 250.0);
  }

  static const double refWindowSec = 5;

  static const double trackMaxGapSec = 5;

  static const double trackMinMoveM = 3;


  static const int weakSatsMin = 5;

  static const double weakAccuracyM = 30;

  static const double weakTrackMinDistM = 25;

  static const double weakTrackMinGapSec = 20;

  static const double weakSkipAccuracyM = 100;

  static bool weakFix({int? sats, required double accuracyM}) {
    if (sats != null && sats > 0 && sats < weakSatsMin) return true;
    return accuracyM > 0 && accuracyM > weakAccuracyM;
  }
}

String fmtUncertaintyM(double m) {
  if (m >= 10000) return '${(m / 1000).round()} km';
  if (m >= 1000) return '${(m / 1000).toStringAsFixed(1)} km';
  return '${m.round()} m';
}

class SelfFixFilter {
  static const int window = 5;
  static const int enterNeed = 3;
  static const int exitNeed = 3;
  static const double moveSpeedKmh = 5.0;
  static const double stillSpeedKmh = 1.5;
  static const double keepSpeedKmh = 2.5;
  static const double stillSlackM = 30.0;
  static const double driftEnter = 1.7;
  static const double driftKeep = 3.0;
  static const double trackAccuracyLimitM = 100.0;
  static const double deadbandM = 12.0;
  static const double stillMaxStepM = 15.0;
  static const double sensorEnterMaxSpeedKmh = 20.0;
  static const double sensorKeepMaxSpeedKmh = 40.0;

  final List<(double, double)> _win = [];
  int _stillRun = 0;
  int _exitRun = 0;
  bool _still = false;
  (double, double)? _lastOut;

  bool get still => _still;

  (double, double, bool) feed(
    double lat,
    double lng,
    double speedKmh,
    double accuracyM, {
    bool? sensorMoving,
  }) {
    final acc = accuracyM > 0 ? accuracyM : stillSlackM;
    _win.add((lat, lng));
    if (_win.length > window) _win.removeAt(0);
    final tol = math.max(acc, stillSlackM);

    final full = _win.length >= window;
    final drift = full ? _driftM() : double.infinity;
    final sensorMovingNow = sensorMoving == true;
    final sensorStill = sensorMoving == false;
    final lowSpeedEnter = speedKmh < stillSpeedKmh && !sensorMovingNow;
    final lowSpeedKeep = speedKmh < keepSpeedKmh && !sensorMovingNow;
    final enterOk =
        (drift < tol * driftEnter &&
            speedKmh < stillSpeedKmh &&
            !sensorMovingNow) ||
        lowSpeedEnter ||
        (sensorStill && speedKmh < sensorEnterMaxSpeedKmh);
    final keepOk =
        (drift < tol * driftKeep && speedKmh < keepSpeedKmh) ||
        lowSpeedKeep ||
        (sensorStill && speedKmh < sensorKeepMaxSpeedKmh);
    final speedExit = sensorStill ? sensorKeepMaxSpeedKmh : moveSpeedKmh;

    if (_still) {
      if (speedKmh >= speedExit || sensorMovingNow) {
        _still = false;
        _stillRun = 0;
        _exitRun = 0;
      } else if (!keepOk) {
        _exitRun++;
        if (_exitRun >= exitNeed) {
          _still = false;
          _stillRun = 0;
          _exitRun = 0;
        }
      } else {
        _exitRun = 0;
      }
    } else {
      _exitRun = 0;
      if (enterOk) {
        _stillRun++;
        if (_stillRun >= enterNeed) _still = true;
      } else {
        _stillRun = 0;
      }
    }

    if (!_still) {
      _lastOut = (lat, lng);
      return (lat, lng, false);
    }

    final mLat = _median(_win.map((p) => p.$1).toList());
    final mLng = _median(_win.map((p) => p.$2).toList());
    final prev = _lastOut;
    if (prev == null) {
      _lastOut = (mLat, mLng);
      return (mLat, mLng, true);
    }
    final dM = haversine(prev.$1, prev.$2, mLat, mLng) * 1000;
    if (dM <= deadbandM) return (prev.$1, prev.$2, true);
    if (dM <= stillMaxStepM) {
      _lastOut = (mLat, mLng);
      return (mLat, mLng, true);
    }
    final t = stillMaxStepM / dM;
    final oLat = prev.$1 + (mLat - prev.$1) * t;
    final oLng = prev.$2 + (mLng - prev.$2) * t;
    _lastOut = (oLat, oLng);
    return (oLat, oLng, true);
  }

  double _driftM() {
    final h = _win.length ~/ 2;
    if (h == 0) return 0;
    final a = _win.sublist(0, h);
    final b = _win.sublist(_win.length - h);
    return haversine(
          _median(a.map((p) => p.$1).toList()),
          _median(a.map((p) => p.$2).toList()),
          _median(b.map((p) => p.$1).toList()),
          _median(b.map((p) => p.$2).toList()),
        ) *
        1000;
  }

  static double _median(List<double> v) {
    v.sort();
    final n = v.length;
    if (n == 0) return 0;
    return n.isOdd ? v[n ~/ 2] : (v[n ~/ 2 - 1] + v[n ~/ 2]) / 2;
  }

  void reset() {
    _win.clear();
    _stillRun = 0;
    _exitRun = 0;
    _still = false;
    _lastOut = null;
  }
}
