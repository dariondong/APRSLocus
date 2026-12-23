import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/satellite_settings_repository.dart';
import '../../../domain/position/position_source.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/rig_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../domain/settings/app_mode.dart';
import '../../../model/satellite.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

class SatelliteShellState {
  final String satName;
  final int satPassIndex;
  final String satTleText;
  final List<String> satFavorites;
  final bool satAutoDoppler;
  final double satUpMhz;
  final double satDownMhz;
  final String satTone;
  final String satPath;
  final Tle? satSelected;
  final SatPass? satPickedPass;
  final int stationsVersion;
  final List<Station> stations;
  final bool tileCacheOn;
  final bool offlineOnly;
  final String myFullCall;
  final double? myLat;
  final double? myLng;
  final String myGrid;
  final bool myPositionReportable;
  final String beaconAttachedDetail;
  final bool usingRf;
  final bool connected;
  final bool rigConnected;
  final bool rigPtt;
  final AppMode appMode;

  const SatelliteShellState({
    this.satName = '',
    this.satPassIndex = 0,
    this.satTleText = '',
    this.satFavorites = const <String>[],
    this.satAutoDoppler = false,
    this.satUpMhz = 145.825,
    this.satDownMhz = 145.825,
    this.satTone = '',
    this.satPath = 'ARISS',
    this.satSelected,
    this.satPickedPass,
    this.stationsVersion = 0,
    this.stations = const <Station>[],
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.myFullCall = '',
    this.myLat,
    this.myLng,
    this.myGrid = '--',
    this.myPositionReportable = false,
    this.beaconAttachedDetail = '',
    this.usingRf = false,
    this.connected = false,
    this.rigConnected = false,
    this.rigPtt = false,
    this.appMode = AppMode.sheet,
  });

  bool isFavorite(String raw) =>
      satFavorites.contains(normalizeSatName(raw));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SatelliteShellState &&
          other.satName == satName &&
          other.satPassIndex == satPassIndex &&
          other.satTleText == satTleText &&
          listEquals(other.satFavorites, satFavorites) &&
          other.satAutoDoppler == satAutoDoppler &&
          other.satUpMhz == satUpMhz &&
          other.satDownMhz == satDownMhz &&
          other.satTone == satTone &&
          other.satPath == satPath &&
          other.satSelected == satSelected &&
          other.satPickedPass == satPickedPass &&
          other.stationsVersion == stationsVersion &&
          listEquals(other.stations, stations) &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.myFullCall == myFullCall &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myGrid == myGrid &&
          other.myPositionReportable == myPositionReportable &&
          other.beaconAttachedDetail == beaconAttachedDetail &&
          other.usingRf == usingRf &&
          other.connected == connected &&
          other.rigConnected == rigConnected &&
          other.rigPtt == rigPtt &&
          other.appMode == appMode;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        satName,
        satPassIndex,
        satTleText,
        Object.hashAll(satFavorites),
        satAutoDoppler,
        satUpMhz,
        satDownMhz,
        satTone,
        satPath,
        satSelected,
        satPickedPass,
        stationsVersion,
        Object.hashAll(stations),
        tileCacheOn,
        offlineOnly,
        myFullCall,
        myLat,
        myLng,
        myGrid,
        myPositionReportable,
        beaconAttachedDetail,
        usingRf,
        connected,
        rigConnected,
        rigPtt,
        appMode,
      ]);
}

class SatelliteShellViewModel extends ViewModel<SatelliteShellState> {
  SatelliteShellViewModel({
    required SatelliteCoordinator coordinator,
    required PositionSource position,
    required SatelliteSettingsRepository settings,
    required TickerRepository ticker,
    required StationStatsRepository stats,
    required MapSettingsRepository mapSettings,
    required IdentityRepository identity,
    required LocationRepository location,
    required BeaconRepository beacon,
    required LinkSourceRepository link,
    required RigRepository rig,
    required FeatureSettingsRepository features,
  }) : this._(
          coordinator,
          position,
          settings,
          ticker,
          stats,
          mapSettings,
          identity,
          location,
          beacon,
          link,
          rig,
          features,
        );

  SatelliteShellViewModel._(
    this._coordinator,
    this._position,
    this._settings,
    this._ticker,
    this._stats,
    this._mapSettings,
    this._identity,
    this._location,
    this._beacon,
    this._link,
    this._rig,
    this._features,
  ) : super(const SatelliteShellState()) {
    _coordinator.addListener(_sync);
    for (final source in <Listenable>[
      _stats,
      _mapSettings,
      _identity,
      _location,
      _beacon,
      _link,
      _rig,
      _features,
    ]) {
      if (_sources.any((s) => identical(s, source))) continue;
      _sources.add(source);
      source.addListener(_sync);
    }
    _stationsSub = _stats.stationsStream.listen(_onStationsVersion);
    _sync();
  }

  final SatelliteCoordinator _coordinator;
  final PositionSource _position;
  final SatelliteSettingsRepository _settings;
  final TickerRepository _ticker;
  final StationStatsRepository _stats;
  final MapSettingsRepository _mapSettings;
  final IdentityRepository _identity;
  final LocationRepository _location;
  final BeaconRepository _beacon;
  final LinkSourceRepository _link;
  final RigRepository _rig;
  final FeatureSettingsRepository _features;
  final List<Listenable> _sources = <Listenable>[];
  late final StreamSubscription<int> _stationsSub;
  bool _disposed = false;

  ValueListenable<int> get tick => _ticker.tick;

  void _onStationsVersion(int _) {
    if (_disposed) return;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final next = SatelliteShellState(
      satName: _coordinator.satName,
      satPassIndex: _coordinator.satPassIndex,
      satTleText: _coordinator.satTleText,
      satFavorites: List<String>.unmodifiable(_coordinator.satFavorites),
      satAutoDoppler: _coordinator.satAutoDoppler,
      satUpMhz: _coordinator.satUpMhz,
      satDownMhz: _coordinator.satDownMhz,
      satTone: _coordinator.satTone,
      satPath: _coordinator.satPath,
      satSelected: _coordinator.satSelected,
      satPickedPass: _coordinator.satPickedPass,
      stationsVersion: _stats.stationsVersion,
      stations: List<Station>.unmodifiable(_stats.stations),
      tileCacheOn: _mapSettings.tileCacheOn,
      offlineOnly: _mapSettings.offlineOnly,
      myFullCall: _identity.myFullCall,
      myLat: _location.myLat ?? _position.latitude,
      myLng: _location.myLng ?? _position.longitude,
      myGrid: _location.myGrid,
      myPositionReportable:
          _beacon.myPositionReportable || _location.myPositionReportable,
      beaconAttachedDetail: _beacon.beaconAttachedDetail,
      usingRf: _link.usingRf,
      connected: _link.connected,
      rigConnected: _rig.rigConnected,
      rigPtt: _rig.rigPtt,
      appMode: _features.appMode,
    );
    if (next == state) return;
    state = next;
  }

  void reloadSettings() {
    if (_disposed) return;
    _coordinator.applySettings(_settings.read());
    _sync();
  }

  bool isRfHeard(Station s) => _stats.isRfHeard(s);

  bool isFavorite(String name) => _coordinator.isSatFavorite(name);

  void toggleFavorite(String name) {
    _coordinator.toggleSatFavorite(name);
    _sync();
  }

  void setAppMode(AppMode mode) {
    _features.setAppMode(mode);
    _sync();
  }

  Future<void> rigSetFreq(int hz) => _rig.rigSetFreq(hz);

  BeaconSendResult sendBeacon() => _beacon.sendBeacon();

  @override
  void dispose() {
    _disposed = true;
    unawaited(_stationsSub.cancel());
    _coordinator.removeListener(_sync);
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
