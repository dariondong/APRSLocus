import 'package:aprslocus/domain/repositories/power_save_repository.dart';
import 'package:flutter/foundation.dart';

class FakePowerSaveRepository extends ChangeNotifier
    implements PowerSaveRepository {
  @override
  bool powerSave = false;

  @override
  bool powerSaveNotice = true;

  final List<bool> setPowerSaveCalls = <bool>[];
  final List<bool> setPowerSaveNoticeCalls = <bool>[];

  @override
  void setPowerSave(bool v) {
    powerSave = v;
    setPowerSaveCalls.add(v);
    notifyListeners();
  }

  @override
  void setPowerSaveNotice(bool v) {
    powerSaveNotice = v;
    setPowerSaveNoticeCalls.add(v);
    notifyListeners();
  }
}
