import 'package:flutter/foundation.dart';

abstract class ViewModel<S> {
  ViewModel(S initial) : state = ValueNotifier<S>(initial);

  final ValueNotifier<S> state;

  S get value => state.value;

  void dispose() {
    state.dispose();
  }
}
