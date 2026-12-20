import 'package:flutter/foundation.dart';

import '../repositories/app_lifecycle_repository.dart';

class AppLifecycleService extends ChangeNotifier
    implements AppLifecycleRepository {
  factory AppLifecycleService({
    required bool Function() closeToTray,
    required void Function(bool) setCloseToTray,
    required bool Function() isDisposed,
    required Future<void> Function() shutdownForExit,
    required void Function() restartOobe,
  }) {
    return AppLifecycleService._(
      closeToTray,
      setCloseToTray,
      isDisposed,
      shutdownForExit,
      restartOobe,
    );
  }

  AppLifecycleService._(
    this._closeToTray,
    this._setCloseToTray,
    this._isDisposed,
    this._shutdownForExit,
    this._restartOobe,
  );

  final bool Function() _closeToTray;
  final void Function(bool) _setCloseToTray;
  final bool Function() _isDisposed;
  final Future<void> Function() _shutdownForExit;
  final void Function() _restartOobe;
  final List<VoidCallback> _shutdownHooks = [];

  @override
  bool get closeToTray => _closeToTray();

  @override
  bool get isDisposed => _isDisposed();

  @override
  void setCloseToTray(bool v) => _setCloseToTray(v);

  @override
  Future<void> shutdownForExit() => _shutdownForExit();

  @override
  void restartOobe() => _restartOobe();

  @override
  void addShutdownHook(VoidCallback hook) {
    if (!_shutdownHooks.contains(hook)) _shutdownHooks.add(hook);
  }

  @override
  void removeShutdownHook(VoidCallback hook) {
    _shutdownHooks.remove(hook);
  }

  void runShutdownHooks() {
    for (final hook in List<VoidCallback>.of(_shutdownHooks)) {
      hook();
    }
    _shutdownHooks.clear();
  }

  void notifyStateChanged() {
    notifyListeners();
  }
}
