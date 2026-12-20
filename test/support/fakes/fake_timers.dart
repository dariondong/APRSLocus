import 'package:aprslocus/domain/services/clock.dart';

class FakeClock implements Clock {
  FakeClock([DateTime? start])
      : value = start ?? DateTime(2026, 12, 18, 12, 0, 0);

  DateTime value;

  void advance(Duration d) => value = value.add(d);

  @override
  DateTime now() => value;
}

class FakeTimerHandle implements TimerHandle {
  FakeTimerHandle._(
    this.id,
    this.delay,
    this.periodic,
    this.callback,
    this.dueAt,
  );

  final int id;
  final Duration delay;
  final bool periodic;
  final void Function() callback;
  DateTime dueAt;
  bool cancelled = false;

  bool get active => !cancelled;

  @override
  void cancel() {
    cancelled = true;
  }

  void fire() {
    if (cancelled) return;
    if (periodic) {
      dueAt = dueAt.add(delay);
    } else {
      cancelled = true;
    }
    callback();
  }
}

class FakeTimerFactory implements TimerFactory {
  FakeTimerFactory(this.clock);

  final FakeClock clock;
  final List<FakeTimerHandle> _timers = [];
  int _nextId = 0;

  List<FakeTimerHandle> get active =>
      _timers.where((t) => t.active).toList(growable: false);

  Iterable<FakeTimerHandle> get all => _timers;

  @override
  TimerHandle once(Duration delay, void Function() callback) {
    final handle = FakeTimerHandle._(
      _nextId++,
      delay,
      false,
      callback,
      clock.now().add(delay),
    );
    _timers.add(handle);
    return handle;
  }

  @override
  TimerHandle periodic(Duration interval, void Function() callback) {
    final handle = FakeTimerHandle._(
      _nextId++,
      interval,
      true,
      callback,
      clock.now().add(interval),
    );
    _timers.add(handle);
    return handle;
  }

  void advance(Duration by) {
    final target = clock.now().add(by);
    var guard = 0;
    while (true) {
      FakeTimerHandle? next;
      for (final t in _timers) {
        if (!t.active) continue;
        if (t.dueAt.isAfter(target)) continue;
        if (next == null ||
            t.dueAt.isBefore(next.dueAt) ||
            (t.dueAt == next.dueAt && t.id < next.id)) {
          next = t;
        }
      }
      if (next == null) break;
      if (next.dueAt.isAfter(clock.now())) clock.value = next.dueAt;
      next.fire();
      guard++;
      if (guard > 200000) throw StateError('timer loop');
    }
    clock.value = target;
  }
}
