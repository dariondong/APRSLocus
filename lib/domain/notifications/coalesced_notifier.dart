import 'dart:async';

import 'package:flutter/foundation.dart';

/// 通用节流通知混入：封装高频状态变更的 100ms 合并通知与收包通知节流。
mixin CoalescedNotifier on ChangeNotifier {
  DateTime? _coalescedNotifyAt;
  Timer? _coalesceTimer;
  bool _rxNotifyPending = false;
  Timer? _rxNotifyTimer;
  bool _coalescedDisposed = false;

  void notifyCoalesced({Duration window = const Duration(milliseconds: 100)}) {
    if (_coalescedDisposed) return;
    final now = DateTime.now();
    final last = _coalescedNotifyAt;
    if (last == null || now.difference(last) >= window) {
      _coalescedNotifyAt = now;
      _coalesceTimer?.cancel();
      _coalesceTimer = null;
      notifyListeners();
      return;
    }
    _coalesceTimer ??= Timer(window, () {
      _coalesceTimer = null;
      _coalescedNotifyAt = DateTime.now();
      if (!_coalescedDisposed) notifyListeners();
    });
  }

  void notifyRxCoalesced({VoidCallback? onBeforeNotify}) {
    if (_coalescedDisposed || _rxNotifyPending) return;
    _rxNotifyPending = true;
    _rxNotifyTimer?.cancel();
    final desktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    _rxNotifyTimer = Timer(
      Duration(milliseconds: desktop ? 800 : 250),
      () {
        _rxNotifyPending = false;
        if (_coalescedDisposed) return;
        onBeforeNotify?.call();
        notifyListeners();
      },
    );
  }

  void disposeCoalescedTimers() {
    _coalescedDisposed = true;
    _coalesceTimer?.cancel();
    _coalesceTimer = null;
    _coalescedNotifyAt = null;
    _rxNotifyTimer?.cancel();
    _rxNotifyTimer = null;
    _rxNotifyPending = false;
  }

  @override
  void dispose() {
    disposeCoalescedTimers();
    super.dispose();
  }
}
