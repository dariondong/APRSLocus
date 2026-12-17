import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/immersive_map_view_model.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_location_picker_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_system_ui_repository.dart';

Station _station(String call, {double lat = 39.9, double lng = 116.4}) =>
    Station(
      call: call,
      symbol: '>',
      lat: lat,
      lng: lng,
      lastHeard: DateTime(2026, 1, 1),
    );

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = ImmersiveMapViewModel(
      mapSettings: mapSettings,
      location: location,
      locationPicker: locationPicker,
      beacon: beacon,
      identity: identity,
      stats: stats,
      systemUi: systemUi,
    );
    vm.addListener(() => notifications++);
  }

  final FakeMapSettingsRepository mapSettings = FakeMapSettingsRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeLocationPickerRepository locationPicker =
      FakeLocationPickerRepository();
  final FakeBeaconRepository beacon = FakeBeaconRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  final FakeSystemUiRepository systemUi = FakeSystemUiRepository();
  late final ImmersiveMapViewModel vm;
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
    mapSettings.dispose();
    location.dispose();
    locationPicker.dispose();
    beacon.dispose();
    stats.dispose();
  }
}

void main() {
  test('initial sync snapshots position, beacon, identity and stations', () {
    final self = _station('BG7LZG-9');
    final ok = _station('BA3RZL');
    final zero = _station('ZERO', lat: 0, lng: 0);
    final hidden = _station('HID');
    final h = _Harness(setup: (h) {
      h.mapSettings.mapType = 'gaode_sat';
      h.locationPicker.coordFmt = CoordFormat.dm;
      h.location
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4
        ..myAlt = 50
        ..mySpeed = 12.5
        ..myCourse = 45
        ..myPositionReportable = true
        ..locStatus = 'ok';
      h.identity
        ..myFullCall = 'BG7LZG-9'
        ..beaconSymbolNow = '>';
      h.beacon
        ..connected = true
        ..beaconEnabled = true
        ..beaconPhase = BeaconPhase.counting
        ..nextBeaconIn = '12s'
        ..beaconsSent = 7;
      h.stats
        ..stations = [self, ok, zero, hidden]
        ..stationsVersion = 4
        ..allowed = (s) => s.call != 'HID';
    });
    final st = h.vm.state;
    expect(st.mapType, 'gaode_sat');
    expect(st.coordFmt, CoordFormat.dm);
    expect(st.myHasFix, isTrue);
    expect(st.myLat, 39.9);
    expect(st.myLng, 116.4);
    expect(st.myAlt, 50);
    expect(st.mySpeed, 12.5);
    expect(st.myCourse, 45);
    expect(st.myPositionReportable, isTrue);
    expect(st.myGrid, 'OL63');
    expect(st.locationStatus, 'ok');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.beaconSymbolNow, '>');
    expect(st.connected, isTrue);
    expect(st.beaconEnabled, isTrue);
    expect(st.beaconPhase, BeaconPhase.counting);
    expect(st.nextBeaconIn, '12s');
    expect(st.beaconsSent, 7);
    expect(st.stationsVersion, 4);
    expect(st.otherStations, [ok]);
    h.dispose();
  });

  test('repository notification updates state once and dedupes equal syncs', () {
    final h = _Harness();
    h.notifications = 0;
    h.beacon.beaconsSent = 3;
    h.beacon.notifyListeners();
    expect(h.notifications, 1);
    expect(h.vm.state.beaconsSent, 3);
    h.beacon.notifyListeners();
    expect(h.notifications, 1);
    h.locationPicker.coordFmt = CoordFormat.dms;
    h.locationPicker.publish();
    expect(h.notifications, 2);
    expect(h.vm.state.coordFmt, CoordFormat.dms);
    h.dispose();
  });

  test('other stations filter self, zero coordinates and disallowed', () {
    final h = _Harness(setup: (h) {
      h.stats
        ..stations = [
          _station('BG7LZG-9'),
          _station('BA3RZL'),
          _station('ZERO', lat: 0, lng: 0),
          _station('HID'),
        ]
        ..allowed = (s) => s.call != 'HID';
    });
    expect(
      h.vm.state.otherStations.map((s) => s.call).toList(),
      ['BA3RZL'],
    );
    h.dispose();
  });

  test('setMapType delegates to map settings and updates snapshot', () {
    final h = _Harness();
    h.notifications = 0;
    h.vm.setMapType('osm');
    expect(h.mapSettings.setMapTypeCalls, 1);
    expect(h.mapSettings.lastMapType, 'osm');
    expect(h.vm.state.mapType, 'osm');
    expect(h.notifications, 1);
    h.dispose();
  });

  test('orientation lifecycle delegates to system ui repository', () async {
    final h = _Harness();
    await h.vm.unlockLandscape();
    await h.vm.restoreOrientation();
    expect(h.systemUi.unlockCalls, 1);
    expect(h.systemUi.restoreCalls, 1);
    h.dispose();
  });

  test('dispose removes listeners and ignores later repository updates', () {
    final h = _Harness();
    h.notifications = 0;
    h.disposeVm();
    h.beacon.beaconsSent = 99;
    h.beacon.notifyListeners();
    h.location.myHasFix = true;
    h.location.notifyListeners();
    expect(h.vm.state.beaconsSent, 0);
    expect(h.notifications, 0);
    h.dispose();
  });
}
