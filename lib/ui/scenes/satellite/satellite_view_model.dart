import '../../../data/repositories/satellite_settings_repository.dart';
import '../../../domain/position/position_source.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/satellite.dart';
import '../../view_models/view_model.dart';

class SatelliteState {
  final bool qsoOn;
  final String name;
  final int passIndex;
  final String tleText;
  final List<String> customTles;
  final String syncedAt;
  final bool syncing;
  final String error;
  final bool mode;
  final String path;
  final String tone;
  final double upMhz;
  final double downMhz;
  final List<String> favorites;
  final bool autoDoppler;
  final List<Tle> tles;
  final Tle? selected;
  final SatPass? pickedPass;
  final SatQso? qso;

  const SatelliteState({
    this.qsoOn = false,
    this.name = '',
    this.passIndex = 0,
    this.tleText = '',
    this.customTles = const [],
    this.syncedAt = '',
    this.syncing = false,
    this.error = '',
    this.mode = false,
    this.path = 'ARISS',
    this.tone = '',
    this.upMhz = 145.825,
    this.downMhz = 145.825,
    this.favorites = const [],
    this.autoDoppler = false,
    this.tles = const [],
    this.selected,
    this.pickedPass,
    this.qso,
  });

  bool isFavorite(String raw) =>
      favorites.contains(normalizeSatName(raw));

  bool isCustom(String raw) {
    final n = normalizeSatName(raw);
    for (final c in customTles) {
      if (normalizeSatName(c.split('\n').first) == n) return true;
    }
    return false;
  }
}

class SatelliteViewModel extends ViewModel<SatelliteState> {
  SatelliteViewModel({
    required SatelliteCoordinator coordinator,
    required PositionSource position,
    required SatelliteSettingsRepository settings,
  })  : _coordinator = coordinator,
        _position = position,
        _settings = settings,
        super(const SatelliteState()) {
    _coordinator.addListener(_publish);
    _publish();
  }

  final SatelliteCoordinator _coordinator;
  final PositionSource _position;
  final SatelliteSettingsRepository _settings;
  bool _disposed = false;

  double? get latitude => _position.latitude;

  double? get longitude => _position.longitude;

  void _publish() {
    if (_disposed) return;
    state = SatelliteState(
      qsoOn: _coordinator.satQsoOn,
      name: _coordinator.satName,
      passIndex: _coordinator.satPassIndex,
      tleText: _coordinator.satTleText,
      customTles: List<String>.unmodifiable(_coordinator.satCustomTles),
      syncedAt: _coordinator.satSyncedAt,
      syncing: _coordinator.satSyncing,
      error: _coordinator.satError,
      mode: _coordinator.satelliteMode,
      path: _coordinator.satPath,
      tone: _coordinator.satTone,
      upMhz: _coordinator.satUpMhz,
      downMhz: _coordinator.satDownMhz,
      favorites: List<String>.unmodifiable(_coordinator.satFavorites),
      autoDoppler: _coordinator.satAutoDoppler,
      tles: _coordinator.satTles,
      selected: _coordinator.satSelected,
      pickedPass: _coordinator.satPickedPass,
      qso: _coordinator.satQso,
    );
  }

  void reloadSettings() {
    if (_disposed) return;
    _coordinator.applySettings(_settings.read());
    _publish();
  }

  Future<bool> syncEphemeris() => _coordinator.syncSatEphemeris();

  void setName(String name) => _coordinator.setSatName(name);

  void setPassIndex(int index) => _coordinator.setSatPassIndex(index);

  void selectPass(String name, DateTime aos) =>
      _coordinator.selectSatPass(name, aos);

  void toggleFavorite(String name) => _coordinator.toggleSatFavorite(name);

  void setQsoOn(bool value) => _coordinator.setSatQsoOn(value);

  void setSatelliteMode(bool value) => _coordinator.setSatelliteMode(value);

  void setPath(String value) => _coordinator.setSatPath(value);

  void setTone(String value) => _coordinator.setSatTone(value);

  void setAutoDoppler(bool value) => _coordinator.setSatAutoDoppler(value);

  void setFreqs({double? up, double? down}) =>
      _coordinator.setSatFreqs(up: up, down: down);

  bool addCustomTle(String blob) => _coordinator.addSatCustomTle(blob);

  void removeCustomTle(String name) => _coordinator.removeSatCustomTle(name);

  @override
  void dispose() {
    _disposed = true;
    _coordinator.removeListener(_publish);
    super.dispose();
  }
}
