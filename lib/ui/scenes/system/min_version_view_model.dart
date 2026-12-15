import 'package:flutter/foundation.dart';

import '../../view_models/view_model.dart';

typedef MinVersionLimitView = ({String minVersion, String reason});

class MinVersionState {
  final String minVersion;
  final String reason;
  final bool busy;

  const MinVersionState({
    this.minVersion = '',
    this.reason = '',
    this.busy = false,
  });

  bool get hasReason => reason.isNotEmpty;

  MinVersionState copyWith({
    String? minVersion,
    String? reason,
    bool? busy,
  }) =>
      MinVersionState(
        minVersion: minVersion ?? this.minVersion,
        reason: reason ?? this.reason,
        busy: busy ?? this.busy,
      );
}

class MinVersionViewModel extends ViewModel<MinVersionState> {
  MinVersionViewModel({
    required MinVersionLimitView? Function() readLimit,
    required Future<void> Function() recheck,
    required Future<void> Function() shutdown,
  })  : _readLimit = readLimit,
        _recheck = recheck,
        _shutdown = shutdown,
        super(const MinVersionState()) {
    _load(busy: false);
  }

  final MinVersionLimitView? Function() _readLimit;
  final Future<void> Function() _recheck;
  final Future<void> Function() _shutdown;
  bool _disposed = false;

  void _load({required bool busy}) {
    if (_disposed) return;
    final limit = _readLimit();
    state.value = MinVersionState(
      minVersion: limit?.minVersion ?? '',
      reason: limit?.reason ?? '',
      busy: busy,
    );
  }

  void refresh() {
    _load(busy: state.value.busy);
  }

  Future<void> recheckAfterUpdate() async {
    if (_disposed || state.value.busy) return;
    state.value = state.value.copyWith(busy: true);
    await _recheck();
    if (_disposed) return;
    _load(busy: false);
  }

  Future<void> quit() => _shutdown();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
