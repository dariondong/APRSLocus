import 'package:flutter/foundation.dart';

import '../../domain/result.dart';

abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  Result<T>? _result;

  bool get running => _running;

  bool get completed => _result is Ok<T>;

  bool get error => _result is Error<T>;

  Object? get errorObject {
    final result = _result;
    if (result is Error<T>) return result.error;
    return null;
  }

  Result<T>? get result => _result;

  Future<void> _run(Future<Result<T>> Function() action) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();
    try {
      _result = await action();
    } finally {
      _running = false;
      notifyListeners();
    }
  }
}

class Command0<T> extends Command<T> {
  Command0(this._action);

  final Future<Result<T>> Function() _action;

  Future<void> execute() => _run(_action);
}

class Command1<T, A> extends Command<T> {
  Command1(this._action);

  final Future<Result<T>> Function(A a) _action;

  Future<void> execute(A a) => _run(() => _action(a));
}

class Command2<T, A, B> extends Command<T> {
  Command2(this._action);

  final Future<Result<T>> Function(A a, B b) _action;

  Future<void> execute(A a, B b) => _run(() => _action(a, b));
}
