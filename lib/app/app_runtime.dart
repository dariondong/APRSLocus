import 'package:flutter/widgets.dart';

import '../domain/services/clock.dart';

class AppRuntime {
  AppRuntime({
    required this.services,
    this.onResume,
    this.onPause,
  });

  final List<TimerService> services;
  final VoidCallback? onResume;
  final VoidCallback? onPause;
  AppLifecycleListener? _listener;
  bool _paused = false;
  bool _disposed = false;

  void start() {
    if (_disposed) return;
    _listener ??= AppLifecycleListener(
      onResume: resume,
      onInactive: pause,
      onHide: pause,
      onPause: pause,
    );
    _paused = false;
    for (final service in services) {
      service.startTimers();
    }
  }

  void pause() {
    if (_disposed || _paused) return;
    _paused = true;
    for (final service in services) {
      service.pauseTimers();
    }
    onPause?.call();
  }

  void resume() {
    if (_disposed) return;
    _paused = false;
    for (final service in services) {
      service.resumeTimers();
    }
    onResume?.call();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _listener?.dispose();
    _listener = null;
    for (final service in services) {
      service.disposeTimers();
    }
  }
}
