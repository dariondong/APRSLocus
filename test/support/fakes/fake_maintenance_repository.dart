import 'package:aprslocus/domain/repositories/maintenance_repository.dart';
import 'package:flutter/foundation.dart';

class FakeMaintenanceRepository extends ChangeNotifier
    implements MaintenanceRepository {
  int clearAllDataCalls = 0;
  int factoryResetCalls = 0;
  bool factoryResetResult = true;

  @override
  void clearAllData() {
    clearAllDataCalls++;
    notifyListeners();
  }

  @override
  Future<void> factoryReset() async {
    factoryResetCalls++;
    if (!factoryResetResult) throw StateError('reset failed');
    notifyListeners();
  }
}
