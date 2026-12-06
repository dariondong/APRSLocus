/// 自动性能模式：用真实帧耗时判断「这台机器现在卡不卡」。
///
/// 不猜机型、不读内存：只看 Flutter 自己报的每帧耗时。
/// 连续一窗帧里超过 8% 掉帧（>25ms）→ 进省电渲染（关磨砂/停脉冲），
/// 之后连续 10 秒健康（平均 <13ms 且掉帧 <2%）→ 恢复。
///
/// 进入与恢复都带 30 秒冷却，避免在边界上反复横跳。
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

  /// 喂一帧的总耗时（build + raster，毫秒）。
  ///
  /// 返回 true 表示状态翻转了（调用方需要重建界面）。
  bool add(double ms, DateTime now) {
    // 明显不是正常帧：启动着色器编译、首帧、调试器暂停。不算数，
    // 否则每次冷启动都会误判成「这台机器很卡」。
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
