import 'dart:math' as math;

enum GpsMotionPhase { moving, slow, still }

class GpsAdaptiveSampling {
  static const int slowSec = 5;
  static const int stillSec = 15;

  static const double stillSpeedMps = 0.35;
  static const double slowSpeedMps = 1.5;
  static const double exitSpeedMps = 2.0;

  static const double stillDisplacementM = 12;
  static const double exitDisplacementM = 20;
  static const double maxAccuracyM = 60;

  static const Duration slowDwell = Duration(seconds: 30);
  static const Duration stillDwell = Duration(seconds: 45);
  static const Duration exitDwell = Duration(seconds: 8);
  static const Duration staleReset = Duration(seconds: 120);

  GpsMotionPhase get phase => _phase;

  GpsMotionPhase _phase = GpsMotionPhase.moving;
  GpsMotionPhase _candidate = GpsMotionPhase.moving;
  DateTime? _lastAt;
  DateTime? _candidateSince;
  DateTime? _phaseSince;
  double _ewmaSpeed = 0;
  double _anchorLat = 0, _anchorLng = 0;
  double _candLat = 0, _candLng = 0;
  double _prevLat = 0, _prevLng = 0;
  int _appliedSec = 0;

  void reset() {
    _phase = GpsMotionPhase.moving;
    _candidate = GpsMotionPhase.moving;
    _lastAt = null;
    _candidateSince = null;
    _phaseSince = null;
    _ewmaSpeed = 0;
    _anchorLat = 0;
    _anchorLng = 0;
    _candLat = 0;
    _candLng = 0;
    _prevLat = 0;
    _prevLng = 0;
    _appliedSec = 0;
  }

  int? update({
    required DateTime at,
    required double lat,
    required double lng,
    double? speedMps,
    double? accuracyM,
    required int userSec,
  }) {
    if (!lat.isFinite || !lng.isFinite) return null;
    if (accuracyM != null && accuracyM.isFinite && accuracyM > maxAccuracyM) {
      return null;
    }
    final base = userSec.clamp(1, 60);
    final last = _lastAt;
    if (last == null || at.difference(last) > staleReset) {
      reset();
      _lastAt = at;
      _candidateSince = at;
      _phaseSince = at;
      _ewmaSpeed = (speedMps ?? 0).isFinite ? (speedMps ?? 0) : 0;
      _anchorLat = _candLat = _prevLat = lat;
      _anchorLng = _candLng = _prevLng = lng;
      return _apply(base * 1000);
    }
    final dt = at.difference(last).inMilliseconds / 1000.0;
    _lastAt = at;
    if (dt <= 0) return null;

    final measured = _instantSpeed(speedMps, lat, lng, dt);
    _prevLat = lat;
    _prevLng = lng;
    _ewmaSpeed = _ewmaSpeed <= 0 ? measured : _ewmaSpeed * 0.7 + measured * 0.3;

    final dispAnchor = _distanceM(_anchorLat, _anchorLng, lat, lng);
    final dispCand = _distanceM(_candLat, _candLng, lat, lng);

    if (_phase == GpsMotionPhase.still &&
        dispAnchor >= exitDisplacementM &&
        _ewmaSpeed > stillSpeedMps) {
      final next = _ewmaSpeed > slowSpeedMps
          ? GpsMotionPhase.moving
          : GpsMotionPhase.slow;
      _toPhase(next, at, lat, lng);
      return _apply(_desiredSec(base, next) * 1000);
    }

    var want = _candidate;
    if (_ewmaSpeed >= exitSpeedMps) {
      want = GpsMotionPhase.moving;
    } else if (_ewmaSpeed <= stillSpeedMps && dispCand < stillDisplacementM) {
      want = GpsMotionPhase.still;
    } else if (_ewmaSpeed <= slowSpeedMps) {
      want = GpsMotionPhase.slow;
    }

    if (want != _candidate) {
      _candidate = want;
      _candidateSince = at;
      _candLat = lat;
      _candLng = lng;
      return null;
    }
    if (want == _phase) {
      final ms = _desiredSec(base, want) * 1000;
      return _apply(ms);
    }
    final since = _candidateSince;
    if (since == null || at.difference(since) < _dwellFor(want)) return null;
    final ms = _toPhase(want, at, lat, lng);
    return _apply(ms > 0 ? ms : _desiredSec(base, want) * 1000);
  }

  int _toPhase(GpsMotionPhase phase, DateTime at, double lat, double lng) {
    _phase = phase;
    _phaseSince = at;
    _candidateSince = at;
    _candLat = lat;
    _candLng = lng;
    _anchorLat = lat;
    _anchorLng = lng;
    return 0;
  }

  int _desiredSec(int base, GpsMotionPhase phase) => switch (phase) {
    GpsMotionPhase.moving => base,
    GpsMotionPhase.slow => base < slowSec ? slowSec : base,
    GpsMotionPhase.still => base < stillSec ? stillSec : base,
  };

  Duration _dwellFor(GpsMotionPhase phase) => switch (phase) {
    GpsMotionPhase.moving => exitDwell,
    GpsMotionPhase.slow => slowDwell,
    GpsMotionPhase.still => stillDwell,
  };

  int? _apply(int ms) {
    final sec = (ms / 1000).round();
    if (sec == _appliedSec) return null;
    _appliedSec = sec;
    return ms;
  }

  double _instantSpeed(double? speedMps, double lat, double lng, double dt) {
    if (speedMps != null && speedMps.isFinite && speedMps >= 0) {
      return speedMps;
    }
    return _distanceM(_prevLat, _prevLng, lat, lng) / dt;
  }

  static double _distanceM(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180.0;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a.clamp(0.0, 1.0)));
  }
}
