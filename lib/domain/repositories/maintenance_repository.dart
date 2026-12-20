import 'package:flutter/foundation.dart';

abstract class MaintenanceRepository implements Listenable {
  void clearAllData();
  Future<void> factoryReset();
}
