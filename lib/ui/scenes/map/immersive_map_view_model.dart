import 'package:flutter/foundation.dart';

import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_picker_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../model/station.dart';
import '../../../utils/coord_format.dart';
import '../../view_models/view_model.dart';

class ImmersiveMapState {
  final String mapType;
  final CoordFormat coordFmt;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final double? myAlt;
  final double? mySpeed;
  final double? myCourse;
  final String myGrid;
  final bool myPositionReportable;
  final String locationStatus;
  final String myFullCall;
  final String beaconSymbolNow;
  final bool connected;
  final bool beaconEnabled;
  final BeaconPhase beaconPhase;
  final String nextBeaconIn;
  final int beaconsSent;
  final int stationsVersion;
  final List<Station> otherStations;

  const ImmersiveMapState({
    this.mapType = 'gaode',
    this.coordFmt = CoordFormat.dec,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myAlt,
    this.mySpeed,
    this.myCourse,
    this.myGrid = '--',
    this.myPositionReportable = false,
    this.locationStatus = '',
    this.myFullCall = '',
    this.beaconSymbolNow = '',
    this.connected = false,
    this.beaconEnabled = false,
    this.beaconPhase = BeaconPhase.off,
    this.nextBeaconIn = '--',
    this.beaconsSent = 0,
    this.stationsVersion = 0,
    this.otherStations = const <Station>[],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImmersiveMapState &&
          other.mapType == mapType &&
          other.coordFmt == coordFmt &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myAlt == myAlt &&
          other.mySpeed == mySpeed &&
          other.myCourse == myCourse &&
          other.myGrid == myGrid &&
          other.myPositionReportable == myPositionReportable &&
          other.locationStatus == locationStatus &&
          other.myFullCall == myFullCall &&
          other.beaconSymbolNow == beaconSymbolNow &&
          other.connected == connected &&
          other.beaconEnabled == beaconEnabled &&
          other.beaconPhase == beaconPhase &&
          other.nextBeaconIn == nextBeaconIn &&
          other.beaconsSent == beaconsSent &&
          other.stationsVersion == stationsVersion &&
          listEquals(other.otherStations, otherStations);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        mapType,
        coordFmt,
        myHasFix,
        myLat,
        myLng,
        myAlt,
        mySpeed,
        myCourse,
        myGrid,
        myPositionReportable,
        locationStatus,
        myFullCall,
        beaconSymbolNow,
        connected,
        beaconEnabled,
        beaconPhase,
        nextBeaconIn,
        beaconsSent,
        stationsVersion,
        Object.hashAll(otherStations),
      ]);
}

class ImmersiveMapViewModel extends ViewModel<ImmersiveMapState> {
  ImmersiveMapViewModel({
    required MapSettingsRepository mapSettings,
    required LocationRepository location,
    required LocationPickerRepository locationPicker,
    required BeaconRepository beacon,
    required IdentityRepository identity,
    required StationStatsRepository stats,
    required SystemUiRepository systemUi,
  })  : _mapSettings = mapSettings,
        _location = location,
        _locationPicker = locationPicker,
        _beacon = beacon,
        _identity = identity,
        _stats = stats,
        _systemUi = systemUi,
        super(const ImmersiveMapState()) {
    _sources = <Listenable>{mapSettings, location, locationPicker, beacon, stats};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final MapSettingsRepository _mapSettings;
  final LocationRepository _location;
  final LocationPickerRepository _locationPicker;
  final BeaconRepository _beacon;
  final IdentityRepository _identity;
  final StationStatsRepository _stats;
  final SystemUiRepository _systemUi;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  BeaconRepository get beacon => _beacon;

  void _sync() {
    if (_disposed) return;
    final me = _identity.myFullCall.toUpperCase();
    final others = <Station>[];
    for (final s in _stats.stations) {
      if (s.call.toUpperCase() == me) continue;
      if (s.lat == 0 && s.lng == 0) continue;
      if (!_stats.stationAllowedFor(s)) continue;
      others.add(s);
    }
    final next = ImmersiveMapState(
      mapType: _mapSettings.mapType,
      coordFmt: _locationPicker.coordFmt,
      myHasFix: _location.myHasFix,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myAlt: _location.myAlt,
      mySpeed: _location.mySpeed,
      myCourse: _location.myCourse,
      myGrid: _location.myGrid,
      myPositionReportable: _location.myPositionReportable,
      locationStatus: _location.locStatus,
      myFullCall: _identity.myFullCall,
      beaconSymbolNow: _identity.beaconSymbolNow,
      connected: _beacon.connected,
      beaconEnabled: _beacon.beaconEnabled,
      beaconPhase: _beacon.beaconPhase,
      nextBeaconIn: _beacon.nextBeaconIn,
      beaconsSent: _beacon.beaconsSent,
      stationsVersion: _stats.stationsVersion,
      otherStations: List<Station>.unmodifiable(others),
    );
    if (next == state) return;
    state = next;
  }

  void setMapType(String t) => _mapSettings.setMapType(t);

  Future<void> unlockLandscape() => _systemUi.unlockLandscape();

  Future<void> restoreOrientation() => _systemUi.restoreOrientation();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
