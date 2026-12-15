class PerfGuard {
  static const int jankMs = 25;
  static const int healthyAvgMs = 13;
  static const double enterRatio = 0.08;
  static const double exitRatio = 0.02;
  static const int windowFrames = 90;
  static const int minFrames = 30;
  static const Duration cooldown = Duration(seconds: 30);
  static const Duration healthyFor = Duration(seconds: 10);

  bool get bad => _bad;
  int get frames => _frames.length;

  bool _bad = false;
  final List<int> _frames = [];
  DateTime? _cooldownUntil;
  DateTime? _healthySince;

  bool add(double ms, DateTime now) {
    if (!ms.isFinite || ms <= 0 || ms > 500) return false;
    final v = ms.round();
    _frames.add(v);
    if (_frames.length > windowFrames) _frames.removeAt(0);
    if (_frames.length < minFrames) return false;
    final cool = _cooldownUntil;
    if (cool != null && now.isBefore(cool)) return false;

    final jank = _frames.where((f) => f > jankMs).length;
    final ratio = jank / _frames.length;
    if (!_bad) {
      if (ratio < enterRatio) return false;
      _bad = true;
      _cooldownUntil = now.add(cooldown);
      _healthySince = null;
      _frames.clear();
      return true;
    }
    final avg = _frames.reduce((a, b) => a + b) / _frames.length;
    if (ratio > exitRatio || avg > healthyAvgMs) {
      _healthySince = null;
      return false;
    }
    _healthySince ??= now;
    if (now.difference(_healthySince!) < healthyFor) return false;
    _bad = false;
    _cooldownUntil = now.add(cooldown);
    _healthySince = null;
    _frames.clear();
    return true;
  }

  void reset() {
    _bad = false;
    _frames.clear();
    _cooldownUntil = null;
    _healthySince = null;
  }
}
