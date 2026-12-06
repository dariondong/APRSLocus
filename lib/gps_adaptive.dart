import 'dart:math' as math;

/// 自适应 GPS 采样：静止 / 低频运动时自动降频，移动后回到用户设定。
///
/// 设计取舍：
/// * 只吃 GPS 自己的点（速度、位移、精度），**不额外拉传感器** —— 省电功能
///   自己再唤醒一次平台通道就没有意义了；
/// * 三档 + 迟滞：moving → slow（5s）→ still（15s），回移动要 8s 持续速度或
///   离开锚点 20m，避免红灯/地铁里来回跳档；
/// * 精度 > 60m 的点不参与判定（网络/基站/城市峡谷那种点自己就会漂）。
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

  /// 清空状态（切换设置、恢复出厂、重新开始采样时调用）。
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

  /// 返回需要下发的采样间隔（毫秒）；null = 不变。
  ///
  /// [userSec] 是用户在设置里选的间隔：它既是移动时的间隔，也是所有档位的
  /// 「下限」—— 用户已经选了 10s，自适应不会把它变得更密。
  int? update({
    required DateTime at,
    required double lat,
    required double lng,
    double? speedMps,
    double? accuracyM,
    required int userSec,
  }) {
    if (!lat.isFinite || !lng.isFinite) return null;
    // 粗点不参与判定：那不是「运动」，是定位在漂。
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
    // EMA：GPS 速度在低速下抖得厉害，单点不可信；0.3 大约 3~4 个点收敛。
    _ewmaSpeed = _ewmaSpeed <= 0 ? measured : _ewmaSpeed * 0.7 + measured * 0.3;

    final dispAnchor = _distanceM(_anchorLat, _anchorLng, lat, lng);
    final dispCand = _distanceM(_candLat, _candLng, lat, lng);

    // 静止/慢速档已经真实移动：立刻回到移动档（不迟滞，否则起步会慢半拍）。
    // 只对 still/slow 生效 —— moving 档本身一直在移动，走 20m 很正常，
    // 不能拿它当「还在动」的证据把刚降下来的档又顶回去（那会来回跳档）。
    if (_phase == GpsMotionPhase.still &&
        dispAnchor >= exitDisplacementM &&
        _ewmaSpeed > stillSpeedMps) {
      // 起步了，但还分不清是走还是跑：走先用 slow 档接住（5s），
      // 真跑起来再由 ewma 升到 moving（否则刚起步就 1s 采样，白耗电）。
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
    // 1.5~2.0 m/s 的迟滞带：保持当前候选，不主动跳档。

    if (want != _candidate) {
      _candidate = want;
      _candidateSince = at;
      _candLat = lat;
      _candLng = lng;
      return null;
    }
    if (want == _phase) {
      final ms = _desiredSec(base, want) * 1000;
      return _apply(ms); // 用户改了间隔时也要能落到当前档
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
    // 每次换档都重置锚点：位移要相对「这一档开始时的位置」算，
    // 否则 slow 档走了几十米后会被旧的 still 锚点误判成「刚起步」。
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
    // 平台没给速度时用上一段的位移差分；精度低时会偏大，但会进下游的 EMA。
    return _distanceM(_prevLat, _prevLng, lat, lng) / dt;
  }

  static double _distanceM(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0; // 地球半径（米）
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
