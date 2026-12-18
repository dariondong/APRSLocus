import 'dart:async';

abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

abstract interface class TimerHandle {
  void cancel();
}

abstract interface class TimerFactory {
  TimerHandle once(Duration delay, void Function() callback);

  TimerHandle periodic(Duration interval, void Function() callback);
}

class SystemTimerFactory implements TimerFactory {
  const SystemTimerFactory();

  @override
  TimerHandle once(Duration delay, void Function() callback) =>
      _SystemTimerHandle(Timer(delay, callback));

  @override
  TimerHandle periodic(Duration interval, void Function() callback) =>
      _SystemTimerHandle(Timer.periodic(interval, (_) => callback()));
}

class _SystemTimerHandle implements TimerHandle {
  _SystemTimerHandle(this._timer);

  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}

abstract interface class TimerService {
  void startTimers();

  void pauseTimers();

  void resumeTimers();

  void disposeTimers();
}
