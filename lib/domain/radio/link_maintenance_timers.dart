import 'package:flutter/foundation.dart';

import '../services/clock.dart';

class LinkMaintenanceTimers implements TimerService {
  LinkMaintenanceTimers({
    required this.onKeepalive,
    required this.onSecond,
    TimerFactory? timers,
  }) : timers = timers ?? const SystemTimerFactory();

  final VoidCallback onKeepalive;
  final VoidCallback onSecond;
  final TimerFactory timers;
  TimerHandle? _keepaliveTimer;
  TimerHandle? _secondTimer;
  bool _active = false;

  void _cancel() {
    _keepaliveTimer?.cancel();
    _keepaliveTimer = null;
    _secondTimer?.cancel();
    _secondTimer = null;
  }

  void _arm() {
    _cancel();
    _keepaliveTimer = timers.periodic(const Duration(seconds: 15), () {
      onKeepalive();
    });
    _secondTimer = timers.periodic(const Duration(seconds: 1), () {
      onSecond();
    });
  }

  @override
  void startTimers() {
    if (_active) return;
    _active = true;
    _arm();
  }

  @override
  void pauseTimers() {
    _active = false;
    _cancel();
  }

  @override
  void resumeTimers() {
    if (_active) return;
    _active = true;
    _arm();
  }

  @override
  void disposeTimers() {
    _active = false;
    _cancel();
  }
}
