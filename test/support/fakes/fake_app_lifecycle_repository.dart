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
