import 'package:flutter/foundation.dart';

import '../../../data/repositories/satellite_settings_repository.dart';
import '../../../domain/position/position_source.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/satellite.dart';
import '../../view_models/view_model.dart';

class SatelliteModeState {
  final String satName;
  final bool syncing;
  final SatPass? pickedPass;
  final Tle? selected;
  final double? myLat;
  final double? myLng;
  final double upMhz;
  final double downMhz;
  final String path;
  final String tone;
  final bool autoDoppler;
  final bool qsoOn;

  const SatelliteModeState({
    this.satName = '',
    this.syncing = false,
    this.pickedPass,
    this.selected,
    this.myLat,
    this.myLng,
    this.upMhz = 145.825,
    this.downMhz = 145.825,
    this.path = 'ARISS',
    this.tone = '',
    this.autoDoppler = false,
    this.qsoOn = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SatelliteModeState &&
          other.satName == satName &&
          other.syncing == syncing &&
          other.pickedPass == pickedPass &&
          other.selected == selected &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.upMhz == upMhz &&
          other.downMhz == downMhz &&
          other.path == path &&
          other.tone == tone &&
          other.autoDoppler == autoDoppler &&
          other.qsoOn == qsoOn;

  @override
  int get hashCode => Object.hash(
        satName,
        syncing,
        pickedPass,
        selected,
        myLat,
        myLng,
        upMhz,
        downMhz,
        path,
        tone,
        autoDoppler,
        qsoOn,
      );
}

class SatelliteModeViewModel extends ViewModel<SatelliteModeState> {
  SatelliteModeViewModel({
    required SatelliteCoordinator coordinator,
    required PositionSource position,
    required SatelliteSettingsRepository settings,
    required OnAirRepository onAir,
    required TickerRepository ticker,
  }) : this._(coordinator, position, settings, onAir, ticker);

  SatelliteModeViewModel._(
    this._coordinator,
    this._position,
    this._settings,
    this._onAir,
    this._ticker,
  ) : super(const SatelliteModeState()) {
    _coordinator.addListener(_sync);
    _onAir.addListener(_sync);
    _sync();
  }

  final SatelliteCoordinator _coordinator;
  final PositionSource _position;
  final SatelliteSettingsRepository _settings;
  final OnAirRepository _onAir;
  final TickerRepository _ticker;
  bool _disposed = false;

  ValueListenable<int> get tick => _ticker.tick;

  void _sync() {
    if (_disposed) return;
    final next = SatelliteModeState(
      satName: _coordinator.satName,
      syncing: _coordinator.satSyncing,
      pickedPass: _coordinator.satPickedPass,
      selected: _coordinator.satSelected,
      myLat: _position.latitude,
      myLng: _position.longitude,
      upMhz: _coordinator.satUpMhz,
      downMhz: _coordinator.satDownMhz,
      path: _coordinator.satPath,
      tone: _coordinator.satTone,
      autoDoppler: _coordinator.satAutoDoppler,
      qsoOn: _coordinator.satQsoOn,
    );
    if (next == state) return;
    state = next;
  }

  void reloadSettings() {
    if (_disposed) return;
    _coordinator.applySettings(_settings.read());
    _sync();
  }

  Future<bool> syncEphemeris() => _coordinator.syncSatEphemeris();

  void setFreqs({double? up, double? down}) {
    _coordinator.setSatFreqs(up: up, down: down);
    _sync();
  }

  void setPath(String value) {
    _coordinator.setSatPath(value);
    _sync();
  }

  void setTone(String value) {
    _coordinator.setSatTone(value);
    _sync();
  }

  void setAutoDoppler(bool value) {
    _coordinator.setSatAutoDoppler(value);
    _sync();
  }

  void setQsoOn(bool value) {
    _coordinator.setSatQsoOn(value);
    _sync();
  }

  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) {
    final ok = _onAir.saveOnAir(freq: freq, mode: mode, extra: extra);
    _sync();
    return ok;
  }

  @override
  void dispose() {
    _disposed = true;
    _coordinator.removeListener(_sync);
    _onAir.removeListener(_sync);
    super.dispose();
  }
}
