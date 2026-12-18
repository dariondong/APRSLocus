import 'dart:async';

import '../../domain/services/clock.dart';
import 'desktop_metrics.dart';

class DesktopMetricsMonitor implements TimerService {
  DesktopMetricsMonitor({
    required this.enabled,
    Future<void> Function()? refresh,
    TimerFactory? timers,
  })  : refresh = refresh ??
            (() =>
                DesktopMetrics.refresh(minGap: const Duration(seconds: 60))),
        timers = timers ?? const SystemTimerFactory();

  final bool Function() enabled;
  final Future<void> Function() refresh;
  final TimerFactory timers;
  TimerHandle? _timer;
  bool _active = false;

  bool get running => _timer != null;

  void sync() {
    final want = _active && enabled();
    if (want == (_timer != null)) return;
    _timer?.cancel();
    _timer = null;
    if (!want) return;
    unawaited(refresh());
    _timer = timers.periodic(const Duration(seconds: 60), () {
      if (!_active || !enabled()) {
        sync();
        return;
      }
      unawaited(refresh());
    });
  }

  @override
  void startTimers() {
    _active = true;
    sync();
  }

  @override
  void pauseTimers() {
    _active = false;
    sync();
  }

  @override
  void resumeTimers() {
    _active = true;
    sync();
  }

  @override
  void disposeTimers() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }
}
