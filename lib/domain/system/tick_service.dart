import 'package:flutter/foundation.dart';

import '../services/clock.dart';

class TickService implements TimerService {
  TickService({TimerFactory? timers})
      : _timers = timers ?? const SystemTimerFactory();

  final TimerFactory _timers;
  final ValueNotifier<int> tick = ValueNotifier<int>(0);
  TimerHandle? _timer;
  bool _active = false;
  bool _disposed = false;

  void _arm() {
    _timer?.cancel();
    _timer = _timers.periodic(const Duration(seconds: 1), () {
      tick.value++;
    });
  }

  @override
  void startTimers() {
    if (_disposed || _active) return;
    _active = true;
    _arm();
  }

  @override
  void pauseTimers() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void resumeTimers() {
    if (_disposed || _active) return;
    _active = true;
    _arm();
  }

  @override
  void disposeTimers() {
    _active = false;
    _timer?.cancel();
    _timer = null;
    if (_disposed) return;
    _disposed = true;
    tick.dispose();
  }
}
