import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_intent_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/power_save_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../domain/station/station_filter_matcher.dart';
import '../../../model/chat_group.dart';
import '../../../model/onair.dart';
import '../../../model/satellite.dart';
import '../../../model/station.dart';
import '../../../model/station_filter.dart';
import '../../../model/track_point.dart';
import '../../../utils/coord_format.dart';
import '../../view_models/view_model.dart';

class MapState {
  final String mapType;
  final int mapFollowMode;
  final bool mapCenterCoord;
  final String coordDatum;
  final CoordFormat coordFmt;
  final int heatLevel;
  final bool mapLabelsAlways;
  final bool tileCacheOn;
  final bool offlineOnly;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final double? myAlt;
  final double? mySpeed;
  final double? myCourse;
  final double myAccuracy;
  final List<TrackPt> myTrack;
  final String myGrid;
  final bool myPositionReportable;
  final bool myFixCoarse;
  final String locStatus;
  final String locationMode;
  final bool useSimLocation;
  final String myCall;
  final String myFullCall;
  final String beaconSymbolNow;
  final bool connected;
  final bool powerSave;
  final bool onAirVisible;
  final bool onAirShowCard;
  final bool audioLevelVisible;
  final int? myHr;
  final bool bleHrConnected;
  final int? bleHrBpm;
  final bool garminOn;
  final List<TrackPt> beaconMarks;
  final bool beaconEnabled;
  final bool beaconBarDetailed;
  final bool smartBeaconEnabled;
  final int beaconsSent;
  final int beaconIntervalNow;
  final String beaconAttachedDetail;
  final bool satelliteMode;
  final Tle? satSelected;
  final int stationsVersion;
  final int online;
  final int moving;
  final StationFilter stationFilter;
  final bool applyFilterToMap;
  final bool mapOnlyOnAir;
  final Set<TypeGroup> mapHiddenTypes;
  final bool hasStations;
  final double? myStationLat;
  final double? myStationLng;
  final Station? mapFocus;
  final int mapFocusSeq;
  final int strategyJumpSeq;
  final String strategyJumpGroupCall;
  final bool pickMode;
  final int pickSeq;
  final bool startChecklistSeen;

  const MapState({
    this.mapType = 'gaode',
    this.mapFollowMode = 0,
    this.mapCenterCoord = false,
    this.coordDatum = 'wgs84',
    this.coordFmt = CoordFormat.dec,
    this.heatLevel = 1,
    this.mapLabelsAlways = false,
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myAlt,
    this.mySpeed,
    this.myCourse,
    this.myAccuracy = 0,
    this.myTrack = const <TrackPt>[],
    this.myGrid = '--',
    this.myPositionReportable = false,
    this.myFixCoarse = false,
    this.locStatus = '',
    this.locationMode = 'gps',
    this.useSimLocation = false,
    this.myCall = '',
    this.myFullCall = '',
    this.beaconSymbolNow = '',
    this.connected = false,
    this.powerSave = false,
    this.onAirVisible = false,
    this.onAirShowCard = true,
    this.audioLevelVisible = false,
    this.myHr,
    this.bleHrConnected = false,
    this.bleHrBpm,
    this.garminOn = false,
    this.beaconMarks = const <TrackPt>[],
    this.beaconEnabled = false,
    this.beaconBarDetailed = true,
    this.smartBeaconEnabled = false,
    this.beaconsSent = 0,
    this.beaconIntervalNow = 60,
    this.beaconAttachedDetail = '',
    this.satelliteMode = false,
    this.satSelected,
    this.stationsVersion = 0,
    this.online = 0,
    this.moving = 0,
    this.stationFilter = const StationFilter(),
    this.applyFilterToMap = false,
    this.mapOnlyOnAir = false,
    this.mapHiddenTypes = const <TypeGroup>{},
    this.hasStations = false,
    this.myStationLat,
    this.myStationLng,
    this.mapFocus,
    this.mapFocusSeq = 0,
    this.strategyJumpSeq = 0,
    this.strategyJumpGroupCall = '',
    this.pickMode = false,
    this.pickSeq = 0,
    this.startChecklistSeen = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapState &&
          other.mapType == mapType &&
          other.mapFollowMode == mapFollowMode &&
          other.mapCenterCoord == mapCenterCoord &&
          other.coordDatum == coordDatum &&
          other.coordFmt == coordFmt &&
          other.heatLevel == heatLevel &&
          other.mapLabelsAlways == mapLabelsAlways &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myAlt == myAlt &&
          other.mySpeed == mySpeed &&
          other.myCourse == myCourse &&
          other.myAccuracy == myAccuracy &&
          listEquals(other.myTrack, myTrack) &&
          other.myGrid == myGrid &&
          other.myPositionReportable == myPositionReportable &&
          other.myFixCoarse == myFixCoarse &&
          other.locStatus == locStatus &&
          other.useSimLocation == useSimLocation &&
          other.locationMode == locationMode &&
          other.myCall == myCall &&
          other.myFullCall == myFullCall &&
          other.beaconSymbolNow == beaconSymbolNow &&
          other.connected == connected &&
          other.powerSave == powerSave &&
          other.onAirVisible == onAirVisible &&
          other.onAirShowCard == onAirShowCard &&
          other.audioLevelVisible == audioLevelVisible &&
          other.myHr == myHr &&
          other.bleHrConnected == bleHrConnected &&
          other.bleHrBpm == bleHrBpm &&
          other.garminOn == garminOn &&
          listEquals(other.beaconMarks, beaconMarks) &&
          other.beaconEnabled == beaconEnabled &&
          other.beaconBarDetailed == beaconBarDetailed &&
          other.smartBeaconEnabled == smartBeaconEnabled &&
          other.beaconsSent == beaconsSent &&
          other.beaconIntervalNow == beaconIntervalNow &&
          other.beaconAttachedDetail == beaconAttachedDetail &&
          other.satelliteMode == satelliteMode &&
          other.satSelected == satSelected &&
          other.stationsVersion == stationsVersion &&
          other.online == online &&
          other.moving == moving &&
          other.stationFilter.key == stationFilter.key &&
          other.applyFilterToMap == applyFilterToMap &&
          other.mapOnlyOnAir == mapOnlyOnAir &&
          setEquals(other.mapHiddenTypes, mapHiddenTypes) &&
          other.hasStations == hasStations &&
          other.myStationLat == myStationLat &&
          other.myStationLng == myStationLng &&
          other.mapFocus == mapFocus &&
          other.mapFocusSeq == mapFocusSeq &&
          other.strategyJumpSeq == strategyJumpSeq &&
          other.strategyJumpGroupCall == strategyJumpGroupCall &&
          other.pickMode == pickMode &&
          other.pickSeq == pickSeq &&
          other.startChecklistSeen == startChecklistSeen;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        mapType,
        mapFollowMode,
        mapCenterCoord,
        coordDatum,
        coordFmt,
        heatLevel,
        mapLabelsAlways,
        tileCacheOn,
        offlineOnly,
        myHasFix,
        myLat,
        myLng,
        myAlt,
        mySpeed,
        myCourse,
        myAccuracy,
        Object.hashAll(myTrack),
        myGrid,
        myPositionReportable,
        myFixCoarse,
        locStatus,
        useSimLocation,
        locationMode,
        myCall,
        myFullCall,
        beaconSymbolNow,
        connected,
        powerSave,
        onAirVisible,
        onAirShowCard,
        audioLevelVisible,
        myHr,
        bleHrConnected,
        bleHrBpm,
        garminOn,
        Object.hashAll(beaconMarks),
        beaconEnabled,
        beaconBarDetailed,
        smartBeaconEnabled,
        beaconsSent,
        beaconIntervalNow,
        beaconAttachedDetail,
        satelliteMode,
        satSelected,
        stationsVersion,
        online,
        moving,
        stationFilter.key,
        applyFilterToMap,
        mapOnlyOnAir,
        Object.hashAll(mapHiddenTypes),
        hasStations,
        myStationLat,
        myStationLng,
        mapFocus,
        mapFocusSeq,
        strategyJumpSeq,
        strategyJumpGroupCall,
        pickMode,
        pickSeq,
        startChecklistSeen,
      ]);
}

class MapViewModel extends ViewModel<MapState> {
  MapViewModel({
    required MapSettingsRepository mapSettings,
    required UiSettingsRepository uiSettings,
    required LocationRepository location,
    required IdentityRepository identity,
    required StationStatsRepository stats,
    required StationDetailRepository detail,
    required BeaconRepository beacon,
    required HealthRepository health,
    required DeviceLinksRepository links,
    required PowerSaveRepository powerSave,
    required OnAirRepository onAir,
    required TrackGroupRepository groups,
    required MapIntentRepository intent,
    required TickerRepository ticker,
    required SatelliteCoordinator satellite,
  })  : _mapSettings = mapSettings,
        _uiSettings = uiSettings,
        _location = location,
        _identity = identity,
        _stats = stats,
        _detail = detail,
        _beacon = beacon,
        _health = health,
        _links = links,
        _powerSave = powerSave,
        _onAir = onAir,
        _groups = groups,
        _intent = intent,
        _ticker = ticker,
        _satellite = satellite,
        super(const MapState()) {
    for (final source in <Listenable>[
      mapSettings,
      uiSettings,
      location,
      identity,
      stats,
      detail,
      beacon,
      health,
      links,
      powerSave,
      onAir,
      groups,
      intent,
    ]) {
      if (_sources.any((s) => identical(s, source))) continue;
      _sources.add(source);
      source.addListener(_sync);
    }
    _satellite.addListener(_sync);
    _sync();
  }

  final MapSettingsRepository _mapSettings;
  final UiSettingsRepository _uiSettings;
  final LocationRepository _location;
  final IdentityRepository _identity;
  final StationStatsRepository _stats;
  final StationDetailRepository _detail;
  final BeaconRepository _beacon;
  final HealthRepository _health;
  final DeviceLinksRepository _links;
  final PowerSaveRepository _powerSave;
  final OnAirRepository _onAir;
  final TrackGroupRepository _groups;
  final MapIntentRepository _intent;
  final TickerRepository _ticker;
  final SatelliteCoordinator _satellite;
  final List<Listenable> _sources = <Listenable>[];
  bool _disposed = false;

  int _visibleStationsVersion = -1;
  int _visibleFilterHash = 0;
  List<Station> _visibleCache = const <Station>[];

  ValueListenable<int> get tick => _ticker.tick;

  BeaconRepository get beacon => _beacon;

  DeviceLinksRepository get links => _links;

  List<ChatGroup> get chatGroups => _groups.chatGroups;

  void _sync() {
    if (_disposed) return;
    final next = MapState(
      mapType: _mapSettings.mapType,
      mapFollowMode: _uiSettings.mapFollowMode,
      mapCenterCoord: _uiSettings.mapCenterCoord,
      coordDatum: _uiSettings.coordDatum,
      coordFmt: coordFormatOf(_uiSettings.coordFormat),
      heatLevel: _uiSettings.heatLevel,
      mapLabelsAlways: _uiSettings.mapLabelsAlways,
      tileCacheOn: _mapSettings.tileCacheOn,
      offlineOnly: _mapSettings.offlineOnly,
      myHasFix: _location.myHasFix,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myAlt: _location.myAlt,
      mySpeed: _location.mySpeed,
      myCourse: _location.myCourse,
      myAccuracy: _location.myAccuracy,
      myTrack: List<TrackPt>.unmodifiable(_location.myTrack),
      myGrid: _location.myGrid,
      myPositionReportable: _location.myPositionReportable,
      myFixCoarse: _location.myFixCoarse,
      locStatus: _location.locStatus,
      locationMode: _location.locationMode,
      useSimLocation: _location.useSimLocation,
      myCall: _identity.myCall,
      myFullCall: _identity.myFullCall,
      beaconSymbolNow: _identity.beaconSymbolNow,
      connected: _beacon.connected,
      powerSave: _powerSave.powerSave,
      onAirVisible: _onAir.onAirVisible,
      onAirShowCard: _uiSettings.onAirShowCard,
      audioLevelVisible: _links.audioOn && _links.audio.connected,
      myHr: _health.myHr,
      bleHrConnected: _health.bleHr.connected,
      bleHrBpm: _health.bleHr.bpm,
      garminOn: _health.garminOn,
      beaconMarks: List<TrackPt>.unmodifiable(_beacon.beaconMarks),
      beaconEnabled: _beacon.beaconEnabled,
      beaconBarDetailed: _beacon.beaconBarDetailed,
      smartBeaconEnabled: _beacon.smartBeaconEnabled,
      beaconsSent: _beacon.beaconsSent,
      beaconIntervalNow: _beacon.beaconIntervalNow,
      beaconAttachedDetail: _beacon.beaconAttachedDetail,
      satelliteMode: _satellite.satelliteMode,
      satSelected: _satellite.satSelected,
      stationsVersion: _stats.stationsVersion,
      online: _stats.online,
      moving: _stats.moving,
      stationFilter: _stats.stationFilter,
      applyFilterToMap: _stats.applyFilterToMap,
      mapOnlyOnAir: _stats.mapOnlyOnAir,
      mapHiddenTypes: Set<TypeGroup>.unmodifiable(_stats.mapHiddenTypes),
      hasStations: _stats.stations.isNotEmpty,
      myStationLat: _detail.myStation?.lat,
      myStationLng: _detail.myStation?.lng,
      mapFocus: _intent.mapFocus,
      mapFocusSeq: _intent.mapFocusSeq,
      strategyJumpSeq: _intent.strategyJumpSeq,
      strategyJumpGroupCall: _intent.strategyJumpGroupCall,
      pickMode: _intent.pickMode,
      pickSeq: _intent.pickSeq,
      startChecklistSeen: _uiSettings.isGuideSeen('startChecklist'),
    );
    if (next == state) return;
    state = next;
  }

  int visibleFilterHash(String query) {
    final q = query.trim().toLowerCase();
    return Object.hash(
      q,
      Object.hashAll(_stats.mapHiddenTypes),
      Object.hashAll(_stats.receiveCountries),
      _stats.receiveOthers,
      _stats.applyFilterToMap,
      _stats.mapOnlyOnAir,
      _stats.stationFilter.key,
      _uiSettings.mapRecentHours,
    );
  }

  bool _matchesQuery(
    Station s,
    String q,
    String Function(Station) typeNameOf,
    String? Function(Station) deviceNameOf,
  ) =>
      q.isEmpty ||
      s.call.toLowerCase().contains(q) ||
      typeNameOf(s).contains(q) ||
      s.alias.contains(q) ||
      (deviceNameOf(s) ?? '').toLowerCase().contains(q);

  List<StationPoint> queryStationPoints(
    GeoRect bounds, {
    String query = '',
    required String Function(Station) typeNameOf,
    required String? Function(Station) deviceNameOf,
  }) {
    final q = query.trim().toLowerCase();
    return _stats.queryStationPoints(
      bounds: bounds,
      recentHours: _uiSettings.mapRecentHours,
      where: q.isEmpty
          ? null
          : (s) => _matchesQuery(s, q, typeNameOf, deviceNameOf),
    );
  }

  List<Station> visibleStations(
    String query, {
    required String Function(Station) typeNameOf,
    required String? Function(Station) deviceNameOf,
  }) {
    final q = query.trim().toLowerCase();
    final sv = _stats.stationsVersion;
    final filterHash = visibleFilterHash(query);
    if (sv == _visibleStationsVersion && filterHash == _visibleFilterHash) {
      return _visibleCache;
    }
    final recentH = _uiSettings.mapRecentHours;
    final cutoff = recentH > 0
        ? DateTime.now().subtract(Duration(hours: recentH))
        : null;
    final me = cutoff != null ? _identity.myFullCall.toUpperCase() : '';
    final hidden = _stats.mapHiddenTypes;
    final hasHidden = hidden.isNotEmpty;
    final onlyOnAir = _stats.mapOnlyOnAir;
    final filter = _stats.stationFilter;
    final applyFilter = _stats.applyFilterToMap && !filter.isEmpty;
    final hasQuery = q.isNotEmpty;
    final list = <Station>[];
    for (final s in _stats.stations) {
      if (!_stats.stationAllowedFor(s)) continue;
      if (cutoff != null &&
          !s.favorite &&
          !s.manual &&
          s.call.toUpperCase() != me &&
          s.lastHeard.isBefore(cutoff)) {
        continue;
      }
      if (hasHidden && hidden.contains(s.typeGroup)) continue;
      if (applyFilter && !filter.matches(s)) continue;
      if (onlyOnAir && OnAirInfo.decode(s.comment) == null) continue;
      if (hasQuery && !_matchesQuery(s, q, typeNameOf, deviceNameOf)) continue;
      list.add(s);
    }
    _visibleStationsVersion = sv;
    _visibleFilterHash = filterHash;
    _visibleCache = list;
    return list;
  }

  void setMapType(String t) => _mapSettings.setMapType(t);

  void setMapFollowMode(int v) => _uiSettings.setMapFollowMode(v);

  void clearMapFocus() => _intent.clearMapFocus();

  void setMapCenterCoord(bool v) => _uiSettings.setMapCenterCoord(v);

  void setApplyFilterToMap(bool v) {
    _stats.setApplyFilterToMap(v);
    _sync();
  }

  void toggleMapHiddenType(TypeGroup g) {
    _stats.toggleMapHiddenType(g);
    _sync();
  }

  void clearMapHiddenTypes() {
    _stats.clearMapHiddenTypes();
    _sync();
  }

  void setMapOnlyOnAir(bool v) {
    _stats.setMapOnlyOnAir(v);
    _sync();
  }

  void startPick() => _intent.startPick();

  void finishPick() => _intent.finishPick();

  void requestTab(int index) => _intent.requestTab(index);

  void markStartChecklistSeen() => _uiSettings.markGuideSeen('startChecklist');

  void setMyPosition(double lat, double lng) => _location.setMyPosition(lat, lng);

  void setUseSimLocation(bool v) => _location.setUseSimLocation(v);

  void useGpsLocation() {
    if (_location.useSimLocation) {
      _location.setUseSimLocation(false);
    }
    if (_location.locationMode != 'gps') {
      _location.setLocationMode('gps');
    }
    unawaited(_location.ensureLocationRunning());
  }

  BeaconSendResult sendBeacon() => _beacon.sendBeacon();

  String? sendMessage(String to, String text) => _detail.sendMessage(to, text);

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    _satellite.removeListener(_sync);
    super.dispose();
  }
}
