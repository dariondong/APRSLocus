import 'package:flutter/foundation.dart';

import '../repositories/maintenance_repository.dart';

class MaintenanceService extends ChangeNotifier implements MaintenanceRepository {
  factory MaintenanceService({
    required void Function() clearAllData,
    required Future<void> Function() factoryReset,
  }) {
    return MaintenanceService._(clearAllData, factoryReset);
  }

  MaintenanceService._(this._clearAllData, this._factoryReset);

  final void Function() _clearAllData;
  final Future<void> Function() _factoryReset;

  @override
  void clearAllData() => _clearAllData();

  @override
  Future<void> factoryReset() => _factoryReset();

  void notifyStateChanged() {
    notifyListeners();
  }
}
