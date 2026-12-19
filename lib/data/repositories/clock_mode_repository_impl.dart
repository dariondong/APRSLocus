import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../../domain/repositories/clock_mode_repository.dart';
import '../../model/clock_mode_config.dart';
import '../../model/station.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class ClockModeRepositoryImpl extends ChangeNotifier
    implements ClockModeRepository, PersistableSection {
  ClockModeRepositoryImpl({
    required int Function() packetsRx,
    required List<Station> Function() stations,
    required String Function() myFullCall,
    required String Function() myGrid,
    required bool Function() igateActive,
    required void Function() onPersist,
  })  : _packetsRx = packetsRx,
        _stations = stations,
        _myFullCall = myFullCall,
        _myGrid = myGrid,
        _igateActive = igateActive,
        _onPersist = onPersist;

  final int Function() _packetsRx;
  final List<Station> Function() _stations;
  final String Function() _myFullCall;
  final String Function() _myGrid;
  final bool Function() _igateActive;
  final void Function() _onPersist;
  ClockModeConfig _clockMode = const ClockModeConfig();

  @override
  ClockModeConfig get clockMode => _clockMode;

  @override
  void setClockMode(ClockModeConfig v) {
    _clockMode = v;
    _onPersist();
    notifyListeners();
  }

  @override
  int get packetsRx => _packetsRx();

  @override
  List<Station> get stations => _stations();

  @override
  String get myFullCall => _myFullCall();

  @override
  String get myGrid => _myGrid();

  @override
  bool get igateActive => _igateActive();

  @override
  Set<String> get prefKeys => const {'clockModeJson'};

  @override
  Future<void> load(PrefReader prefs) async {
    loadJson(prefs.getString('clockModeJson'));
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setString(
      'clockModeJson',
      jsonEncode(_clockMode.toJson()),
    );
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void loadJson(String? raw) {
    _clockMode = ClockModeConfig.fromJson(raw);
  }

  void reset() {
    _clockMode = const ClockModeConfig();
  }
}
