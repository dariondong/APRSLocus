import 'package:flutter/foundation.dart';
import '../../domain/repositories/power_save_repository.dart';

class PowerSaveRepositoryImpl extends ChangeNotifier
    implements PowerSaveRepository {
  PowerSaveRepositoryImpl({
    required void Function() onPersist,
    required void Function(bool value) onPowerSaveChanged,
  })  : _onPersist = onPersist,
        _onPowerSaveChanged = onPowerSaveChanged;

  final void Function() _onPersist;
  final void Function(bool value) _onPowerSaveChanged;
  bool _powerSave = false;
  bool _powerSaveNotice = true;

  @override
  bool get powerSave => _powerSave;

  @override
  bool get powerSaveNotice => _powerSaveNotice;

  @override
  void setPowerSaveNotice(bool v) {
    if (_powerSaveNotice == v) return;
    _powerSaveNotice = v;
    _onPersist();
    notifyListeners();
  }

  @override
  void setPowerSave(bool v) {
    if (_powerSave == v) return;
    _powerSave = v;
    _onPowerSaveChanged(v);
    _onPersist();
    notifyListeners();
  }

  void loadPowerSave(bool v) {
    _powerSave = v;
  }

  void loadPowerSaveNotice(bool v) {
    _powerSaveNotice = v;
  }

  void reset() {
    _powerSave = false;
    _powerSaveNotice = true;
  }
}
