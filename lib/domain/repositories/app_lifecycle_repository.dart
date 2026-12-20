import 'package:flutter/foundation.dart';

abstract class AppLifecycleRepository implements Listenable {
  bool get closeToTray;
  bool get isDisposed;
  void setCloseToTray(bool v);
  Future<void> shutdownForExit();
  void restartOobe();
  void addShutdownHook(VoidCallback hook);
  void removeShutdownHook(VoidCallback hook);
}
