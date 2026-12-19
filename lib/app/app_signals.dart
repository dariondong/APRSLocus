import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/notifications/domain_signal.dart';
import '../domain/system/log_store.dart';
import '../model/log_entry.dart';

class AppSignals {
  AppSignals({
    required this.locationSignal,
    required this.stationsSignal,
    required this.linkSignal,
    required this.logStore,
    required this.onStateChanged,
    required this.onUpdateNotification,
    required this.isDisposed,
    required this.isResetting,
  });

  final DomainSignal locationSignal;
  final DomainSignal stationsSignal;
  final DomainSignal linkSignal;
  final LogStore logStore;
  final VoidCallback onStateChanged;
  final VoidCallback onUpdateNotification;
  final bool Function() isDisposed;
  final bool Function() isResetting;

  bool _rxNotifyPending = false;
  Timer? _rxNotifyTimer;

  void log(LogLevel level, String source, String message) {
    if (isDisposed()) return;
    logStore.add(level, source, message);
  }

  void notify() {
    if (isDisposed()) return;
    onStateChanged();
  }

  void notifyCoalesced() {}

  void onStationsChanged() {
    stationsSignal.emit();
    notifyCoalesced();
  }

  void notifyRx() {
    if (isDisposed() || isResetting()) return;
    if (_rxNotifyPending) return;
    _rxNotifyPending = true;
    _rxNotifyTimer?.cancel();
    final desktop =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    _rxNotifyTimer = Timer(Duration(milliseconds: desktop ? 800 : 250), () {
      _rxNotifyPending = false;
      if (!isDisposed()) {
        linkSignal.emit();
      }
    });
  }

  void updateNotification() => onUpdateNotification();

  void dispose() {
    _rxNotifyTimer?.cancel();
    _rxNotifyTimer = null;
  }
}
