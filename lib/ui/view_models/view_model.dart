import 'package:flutter/foundation.dart';

abstract class ViewModel<S> extends ChangeNotifier {
  ViewModel(S initial) : _state = initial;

  S _state;

  S get state => _state;

  set state(S value) {
    if (identical(value, _state)) return;
    _state = value;
    notifyListeners();
  }

  @protected
  void setStateSilent(S value) {
    _state = value;
  }

  final List<VoidCallback> _disposers = <VoidCallback>[];

  void onDispose(VoidCallback callback) {
    _disposers.add(callback);
  }

  @override
  void dispose() {
    for (final callback in _disposers) {
      callback();
    }
    _disposers.clear();
    super.dispose();
  }
}
