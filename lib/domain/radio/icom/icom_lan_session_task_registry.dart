library;

import 'dart:async';

abstract class IcomLanCancellable {
  void cancel();

  bool get isCancelled;
}

class IcomLanTimerTask implements IcomLanCancellable {
  IcomLanTimerTask(this._timer);

  final Timer _timer;
  bool _cancelled = false;

  @override
  bool get isCancelled => _cancelled;

  @override
  void cancel() {
    _cancelled = true;
    _timer.cancel();
  }
}

class IcomLanSessionTaskRegistry {
  final Map<String, IcomLanCancellable> _tasks = {};

  void replace(String key, IcomLanCancellable task) {
    _tasks.remove(key)?.cancel();
    _tasks[key] = task;
  }

  void cancel(String key) {
    _tasks.remove(key)?.cancel();
  }

  void cancelAll() {
    for (final task in _tasks.values) {
      task.cancel();
    }
    _tasks.clear();
  }

  int get length => _tasks.length;
}
