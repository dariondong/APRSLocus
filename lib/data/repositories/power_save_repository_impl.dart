import 'package:flutter/foundation.dart';
import '../../domain/repositories/power_save_repository.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class PowerSaveRepositoryImpl extends ChangeNotifier
    implements PowerSaveRepository, PersistableSection {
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

  @override
  Set<String> get prefKeys => const {'powerSave', 'powerSaveNotice'};

  @override
  Future<void> load(PrefReader prefs) async {
    loadPowerSave(prefs.getBool('powerSave') ?? _powerSave);
    loadPowerSaveNotice(
      prefs.getBool('powerSaveNotice') ?? _powerSaveNotice,
    );
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('powerSave', _powerSave);
    await writer.setBool('powerSaveNotice', _powerSaveNotice);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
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
