import 'package:flutter/foundation.dart';

abstract class AppLifecycleRepository implements Listenable {
  bool get closeToTray;
  bool get isDisposed;
  Future<void> shutdownForExit();
  void restartOobe();
}
