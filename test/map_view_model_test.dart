import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:aprslocus/model/onair.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:aprslocus/model/track_point.dart';
import 'package:aprslocus/ui/scenes/map/map_view_model.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_map_intent_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_on_air_repository.dart';
import 'support/fakes/fake_position_repository.dart';
import 'support/fakes/fake_power_save_repository.dart';
import 'support/fakes/fake_station_detail_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_ticker_repository.dart';
import 'support/fakes/fake_track_group_repository.dart';
import 'support/fakes/fake_ui_settings_repository.dart';

class _Events implements SatelliteEventSink {
  @override
  void onApplySavedTheme() {}

  @override
  void onChanged() {}

  @override
  void onEnterSatelliteMode() {}

  @override
  void onPersist() {}

  @override
  void onPublishOnAir() {}

  @override
  void onUpdateNotification() {}
}

class _Fetcher implements TleFetcher {
  @override
  Future<String> fetchTle(Uri uri, Duration timeout) =>
      Future<String>.value('');
}

Station _station(
  String call, {
  String symbol = '>',
  double lat = 39.9,
  double lng = 116.4,
  DateTime? lastHeard,
  String? comment,
  bool favorite = false,
}) {
  final s = Station(
    call: call,
    symbol: symbol,
    lat: lat,
    lng: lng,
    lastHeard: lastHeard ?? DateTime.now(),
    comment: comment,
  );
  s.favorite = favorite;
  return s;
}

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    coordinator = SatelliteCoordinator(
      events: _Events(),
      position: position,
      tleFetcher: _Fetcher(),
    );
    uiSettings.mapRecentHours = 0;
    setup?.call(this);
    vm = MapViewModel(
      mapSettings: mapSettings,
      uiSettings: uiSettings,
      location: location,
      identity: identity,
      stats: stats,
      detail: detail,
      beacon: beacon,
      health: health,
      links: links,
      powerSave: powerSave,
      onAir: onAir,
      groups: groups,
      intent: intent,
      ticker: ticker,
      satellite: coordinator,
    );
    vm.addListener(() => notifications++);
  }

  final FakeMapSettingsRepository mapSettings = FakeMapSettingsRepository();
  final FakeUiSettingsRepository uiSettings = FakeUiSettingsRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  final FakeStationDetailRepository detail = FakeStationDetailRepository();
  final FakeBeaconRepository beacon = FakeBeaconRepository();
  final FakeHealthRepository health = FakeHealthRepository();
  final FakeDeviceLinksRepository links = FakeDeviceLinksRepository();
  final FakePowerSaveRepository powerSave = FakePowerSaveRepository();
  final FakeOnAirRepository onAir = FakeOnAirRepository();
  final FakeTrackGroupRepository groups = FakeTrackGroupRepository();
  final FakeMapIntentRepository intent = FakeMapIntentRepository();
  final FakeTickerRepository ticker = FakeTickerRepository();
  final FakePositionRepository position = FakePositionRepository();
  late final SatelliteCoordinator coordinator;
  late final MapViewModel vm;
  int notifications = 0;
  bool _vmDisposed = false;
  bool _disposed = false;

  void disposeVm() {
    if (_vmDisposed) return;
    _vmDisposed = true;
    vm.dispose();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeVm();
    coordinator.detach();
    mapSettings.dispose();
    uiSettings.dispose();
    location.dispose();
    identity.dispose();
    stats.dispose();
    detail.dispose();
    beacon.dispose();
    health.dispose();
    links.dispose();
    powerSave.dispose();
    onAir.dispose();
    groups.dispose();
    intent.dispose();
    ticker.dispose();
  }
}

void main() {
  test('initial sync snapshots map, filter, position, beacon and intent slices',
      () {
    final marker = DateTime(2026, 1, 2, 3, 4);
    final focus = _station('BA3RZL');
    final myStation = _station('BG7LZG-9');
    final h = _Harness(setup: (h) {
      h.mapSettings
        ..mapType = 'osm'
        ..tileCacheOn = false
        ..offlineOnly = true;
      h.uiSettings
        ..mapFollowMode = 2
        ..mapCenterCoord = true
        ..coordDatum = 'gcj'
        ..coordFormat = 'dm'
        ..heatLevel = 2
        ..mapLabelsAlways = true
        ..mapRecentHours = 12;
      h.location
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4
        ..mySpeed = 12.5
        ..myCourse = 45
        ..myAccuracy = 8
        ..myTrack = [TrackPt(39.8, 116.3, marker)]
        ..locStatus = '已定位'
        ..locationMode = 'network';
      h.identity
        ..myCall = 'BG7LZG'
        ..myFullCall = 'BG7LZG-9'
        ..beaconSymbolNow = '>';
      h.beacon
        ..connected = true
        ..beaconEnabled = true
        ..beaconBarDetailed = false
        ..smartBeaconEnabled = true
        ..beaconsSent = 7
        ..beaconIntervalNow = 90
        ..beaconAttachedDetail = 'HR=70'
        ..beaconMarks = [TrackPt(39.7, 116.2, marker)];
      h.health
        ..myHr = 70
        ..garminOn = true;
      h.powerSave.powerSave = true;
      h.onAir.onAirVisible = true;
      h.stats
        ..stations = [myStation]
        ..stationsVersion = 5
        ..online = 3
        ..moving = 2
        ..stationFilter = const StationFilter(type: 'mobile')
        ..applyFilterToMap = true
        ..mapOnlyOnAir = true
        ..mapHiddenTypes = <TypeGroup>{TypeGroup.wx};
      h.detail.myStation = myStation;
      h.uiSettings.guideSeen.add('startChecklist');
      h.intent
        ..mapFocus = focus
        ..mapFocusSeq = 4
        ..strategyJumpSeq = 2
        ..strategyJumpGroupCall = 'BG7LZG'
        ..pickMode = true
        ..pickSeq = 6;
      h.coordinator.setSatelliteMode(true);
    });
    final st = h.vm.state;
    expect(st.mapType, 'osm');
    expect(st.mapFollowMode, 2);
    expect(st.mapCenterCoord, isTrue);
    expect(st.coordDatum, 'gcj');
    expect(st.coordFmt, CoordFormat.dm);
    expect(st.heatLevel, 2);
    expect(st.mapLabelsAlways, isTrue);
    expect(st.tileCacheOn, isFalse);
    expect(st.offlineOnly, isTrue);
    expect(st.myHasFix, isTrue);
    expect(st.myLat, 39.9);
    expect(st.myLng, 116.4);
    expect(st.mySpeed, 12.5);
    expect(st.myCourse, 45);
    expect(st.myAccuracy, 8);
    expect(st.myTrack, hasLength(1));
    expect(st.locStatus, '已定位');
    expect(st.locationMode, 'network');
    expect(st.myCall, 'BG7LZG');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.beaconSymbolNow, '>');
    expect(st.connected, isTrue);
    expect(st.powerSave, isTrue);
    expect(st.onAirVisible, isTrue);
    expect(st.audioLevelVisible, isFalse);
    expect(st.myHr, 70);
    expect(st.garminOn, isTrue);
    expect(st.beaconMarks, hasLength(1));
    expect(st.beaconEnabled, isTrue);
    expect(st.beaconBarDetailed, isFalse);
    expect(st.smartBeaconEnabled, isTrue);
    expect(st.beaconsSent, 7);
    expect(st.beaconIntervalNow, 90);
    expect(st.beaconAttachedDetail, 'HR=70');
    expect(st.satelliteMode, isTrue);
    expect(st.stationsVersion, 5);
    expect(st.online, 3);
    expect(st.moving, 2);
    expect(st.stationFilter.type, 'mobile');
    expect(st.applyFilterToMap, isTrue);
    expect(st.mapOnlyOnAir, isTrue);
    expect(st.mapHiddenTypes, {TypeGroup.wx});
    expect(st.hasStations, isTrue);
    expect(st.myStationLat, 39.9);
    expect(st.myStationLng, 116.4);
    expect(st.mapFocus, same(focus));
    expect(st.mapFocusSeq, 4);
    expect(st.strategyJumpSeq, 2);
    expect(st.strategyJumpGroupCall, 'BG7LZG');
    expect(st.pickMode, isTrue);
    expect(st.pickSeq, 6);
    expect(st.startChecklistSeen, isTrue);
    expect(h.vm.beacon, same(h.beacon));
    expect(h.vm.links, same(h.links));
    expect(h.vm.tick, same(h.ticker.tick));
    expect(h.vm.chatGroups, same(h.groups.chatGroups));
    h.dispose();
  });

  test('source notifications update state and equal snapshots do not notify',
      () {
    final h = _Harness();
    h.stats.publish();
    expect(h.notifications, 0);
    h.stats.online = 4;
    h.stats.publish();
    expect(h.vm.state.online, 4);
    expect(h.notifications, 1);
    h.stats.publish();
    expect(h.notifications, 1);
    h.uiSettings.setHeatLevel(2);
    expect(h.vm.state.heatLevel, 2);
    expect(h.notifications, 2);
    h.location.myLat = 30.5;
    h.location.publish();
    expect(h.vm.state.myLat, 30.5);
    expect(h.notifications, 3);
    h.dispose();
  });

  test('map settings and filter commands delegate and refresh state', () {
    final h = _Harness();
    h.vm.setMapType('tencent');
    expect(h.mapSettings.setMapTypeCalls, 1);
    expect(h.mapSettings.lastMapType, 'tencent');
    expect(h.vm.state.mapType, 'tencent');
    h.vm.setMapFollowMode(1);
    expect(h.uiSettings.mapFollowMode, 1);
    expect(h.vm.state.mapFollowMode, 1);
    h.vm.setMapCenterCoord(true);
    expect(h.uiSettings.mapCenterCoord, isTrue);
    expect(h.vm.state.mapCenterCoord, isTrue);
    h.vm.setApplyFilterToMap(true);
    expect(h.stats.applyFilterToMap, isTrue);
    expect(h.vm.state.applyFilterToMap, isTrue);
    h.vm.setMapOnlyOnAir(true);
    expect(h.stats.mapOnlyOnAir, isTrue);
    expect(h.vm.state.mapOnlyOnAir, isTrue);
    h.vm.toggleMapHiddenType(TypeGroup.wx);
    expect(h.stats.mapHiddenTypes, {TypeGroup.wx});
    expect(h.vm.state.mapHiddenTypes, {TypeGroup.wx});
    h.vm.clearMapHiddenTypes();
    expect(h.stats.mapHiddenTypes, isEmpty);
    expect(h.vm.state.mapHiddenTypes, isEmpty);
    h.dispose();
  });

  test('visibleStations applies hidden types, only-on-air, filter and query',
      () {
    final onAir = _station(
      'BA3RZL',
      comment: const OnAirInfo(freq: '145.500', mode: 'FM').encodeLegacy(),
    );
    final mobile = _station('BG7LZG-9');
    final wx = _station('WX1', symbol: 'W');
    final hidden = _station('HID1', symbol: 'W');
    final h = _Harness(setup: (h) {
      h.stats
        ..stations = [onAir, mobile, wx, hidden]
        ..stationsVersion = 1;
    });
    expect(
      h.vm
          .visibleStations(
            '',
            typeNameOf: (s) => s.symbol,
            deviceNameOf: (s) => null,
          )
          .map((s) => s.call),
      ['BA3RZL', 'BG7LZG-9', 'WX1', 'HID1'],
    );
    h.vm.toggleMapHiddenType(TypeGroup.wx);
    expect(
      h.vm
          .visibleStations(
            '',
            typeNameOf: (s) => s.symbol,
            deviceNameOf: (s) => null,
          )
          .map((s) => s.call),
      ['BA3RZL', 'BG7LZG-9'],
    );
    h.vm.clearMapHiddenTypes();
    h.vm.setMapOnlyOnAir(true);
    expect(
      h.vm
          .visibleStations(
            '',
            typeNameOf: (s) => s.symbol,
            deviceNameOf: (s) => null,
          )
          .map((s) => s.call),
      ['BA3RZL'],
    );
    h.vm.setMapOnlyOnAir(false);
    h.stats.stationFilter = const StationFilter(favoriteOnly: true);
    h.vm.setApplyFilterToMap(true);
    expect(
      h.vm
          .visibleStations(
            '',
            typeNameOf: (s) => s.symbol,
            deviceNameOf: (s) => null,
          ),
      isEmpty,
    );
    h.stats.stationFilter = const StationFilter();
    expect(
      h.vm
          .visibleStations(
            'wx1',
            typeNameOf: (s) => s.symbol,
            deviceNameOf: (s) => null,
          )
          .map((s) => s.call),
      ['WX1'],
    );
    h.dispose();
  });

  test('intent, pick and guide commands update state and delegate', () {
    final h = _Harness();
    h.vm.startPick();
    expect(h.intent.startPickCalls, 1);
    expect(h.vm.state.pickMode, isTrue);
    expect(h.vm.state.pickSeq, 1);
    h.vm.finishPick();
    expect(h.intent.finishPickCalls, 1);
    expect(h.vm.state.pickMode, isFalse);
    h.intent
      ..strategyJumpSeq = 3
      ..strategyJumpGroupCall = 'BG7LZG-5'
      ..publish();
    expect(h.vm.state.strategyJumpSeq, 3);
    expect(h.vm.state.strategyJumpGroupCall, 'BG7LZG-5');
    h.vm.requestTab(4);
    expect(h.intent.tabRequests, [4]);
    h.vm.markStartChecklistSeen();
    expect(h.uiSettings.guideSeen, contains('startChecklist'));
    expect(h.vm.state.startChecklistSeen, isTrue);
    h.dispose();
  });

  test('beacon, message and position commands delegate to repositories', () {
    final h = _Harness();
    h.vm.sendBeacon();
    expect(h.beacon.sendBeaconCalls, 1);
    h.vm.sendMessage('BA3RZL', 'hello');
    expect(h.detail.sentMessages, [(to: 'BA3RZL', text: 'hello')]);
    h.vm.setMyPosition(31.2, 121.5);
    expect(h.location.setMyPositionCalls, 1);
    expect(h.location.lastPosLat, 31.2);
    expect(h.location.lastPosLng, 121.5);
    expect(h.vm.state.myHasFix, isTrue);
    expect(h.vm.state.myLat, 31.2);
    expect(h.vm.state.myLng, 121.5);
    h.dispose();
  });

  test('dispose removes source listeners and stops state updates', () {
    final h = _Harness();
    h.stats.online = 2;
    h.stats.publish();
    final before = h.vm.state;
    final count = h.notifications;
    h.disposeVm();
    h.stats.online = 9;
    h.stats.publish();
    h.uiSettings.setHeatLevel(2);
    h.intent.publish();
    expect(h.notifications, count);
    expect(h.vm.state, same(before));
    h.dispose();
  });

  test('clearMapFocus 清除他人台站焦点并同步到状态', () {
    final focus = _station('BA3RZL');
    final h = _Harness(setup: (h) {
      h.intent
        ..mapFocus = focus
        ..mapFocusSeq = 4
        ..publish();
    });
    expect(h.vm.state.mapFocus, same(focus));
    final before = h.notifications;
    h.vm.clearMapFocus();
    expect(h.vm.state.mapFocus, isNull);
    expect(h.intent.mapFocus, isNull);
    expect(h.notifications, greaterThan(before));
    h.dispose();
  });

  test('模拟位置状态下可切回手机 GPS 并同步状态', () {
    final h = _Harness(setup: (h) {
      h.location
        ..useSimLocation = true
        ..locationMode = 'network';
    });
    expect(h.vm.state.useSimLocation, isTrue);
    h.vm.useGpsLocation();
    expect(h.location.useSimLocation, isFalse);
    expect(h.vm.state.useSimLocation, isFalse);
    expect(h.location.locationMode, 'gps');
    expect(h.location.ensureLocationRunningCalls, 1);
    h.dispose();
  });
}
