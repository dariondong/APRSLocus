import 'package:aprslocus/domain/repositories/app_lifecycle_repository.dart';
import 'package:flutter/foundation.dart';

class FakeAppLifecycleRepository extends ChangeNotifier
    implements AppLifecycleRepository {
  @override
  bool closeToTray = true;

  @override
  bool isDisposed = false;

  int restartOobeCalls = 0;
  int shutdownCalls = 0;
  final List<bool> setCloseToTrayCalls = <bool>[];
  final List<VoidCallback> shutdownHooks = <VoidCallback>[];

  @override
  void addShutdownHook(VoidCallback hook) {
    if (!shutdownHooks.contains(hook)) shutdownHooks.add(hook);
  }

  @override
  void removeShutdownHook(VoidCallback hook) {
    shutdownHooks.remove(hook);
  }

  void runShutdownHooks() {
    for (final hook in List.of(shutdownHooks)) {
      hook();
    }
  }

  @override
  void setCloseToTray(bool v) {
    closeToTray = v;
    setCloseToTrayCalls.add(v);
    notifyListeners();
  }

  @override
  Future<void> shutdownForExit() async {
    shutdownCalls++;
  }

  @override
  void restartOobe() {
    restartOobeCalls++;
    notifyListeners();
  }
}
