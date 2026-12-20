import 'package:aprslocus/data/repositories/satellite_settings_repository.dart';
import 'package:aprslocus/domain/position/position_source.dart';
import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/domain/satellite/satellite_settings.dart';
import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:aprslocus/domain/settings/app_mode.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/satellite/satellite_shell_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_position_repository.dart';
import 'support/fakes/fake_rig_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_ticker_repository.dart';

const _issL1 =
    '1 25544U 98067A   26325.78470666  .00010099  00000+0  18759-3 0  9993';
const _issL2 =
    '2 25544  51.6319 240.1895 0007379  51.3703 308.7945 15.49538290596182';
const _issText = 'ISS (ZARYA)\n$_issL1\n$_issL2\n';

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

class _PosSource implements PositionSource {
  _PosSource(this.location);

  final FakeLocationRepository location;

  @override
  double? get latitude => location.myLat;

  @override
  double? get longitude => location.myLng;
}

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    settings = SatelliteSettingsRepository(FakeKeyValueStore());
    coordinator = SatelliteCoordinator(
      events: _Events(),
      position: FakePositionRepository(),
      tleFetcher: _Fetcher(),
    );
    setup?.call(this);
    vm = SatelliteShellViewModel(
      coordinator: coordinator,
      position: _PosSource(location),
      settings: settings,
      ticker: ticker,
      stats: stats,
      mapSettings: mapSettings,
      identity: identity,
      location: location,
      beacon: beacon,
      link: link,
      rig: rig,
      features: features,
    );
    vm.addListener(() => notifications++);
  }

  late final SatelliteSettingsRepository settings;
  final FakeTickerRepository ticker = FakeTickerRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  final FakeMapSettingsRepository mapSettings = FakeMapSettingsRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeBeaconRepository beacon = FakeBeaconRepository();
  final FakeLinkSourceRepository link = FakeLinkSourceRepository();
  final FakeRigRepository rig = FakeRigRepository();
  final FakeFeatureSettingsRepository features = FakeFeatureSettingsRepository();
  late final SatelliteCoordinator coordinator;
  late final SatelliteShellViewModel vm;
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
    ticker.dispose();
    stats.dispose();
    mapSettings.dispose();
    identity.dispose();
    location.dispose();
    beacon.dispose();
    link.dispose();
    rig.dispose();
    features.dispose();
  }
}

void main() {
  test('initial sync snapshots shell state across repositories', () {
    final rfStation = Station(
      call: 'BG7LZG-1',
      symbol: '>',
      lat: 23.1,
      lng: 113.2,
      lastHeard: DateTime(2026, 1, 1),
    );
    final h = _Harness(
      setup: (h) {
        h.coordinator
          ..satName = 'ISS'
          ..satTleText = _issText
          ..satFavorites = ['ISS'];
        h.stats
          ..stationsVersion = 3
          ..stations = [rfStation]
          ..rfHeard = (s) => s.call == 'BG7LZG-1';
        h.mapSettings
          ..tileCacheOn = false
          ..offlineOnly = true;
        h.identity.myFullCall = 'BG7LZG-9';
        h.location
          ..myHasFix = true
          ..myLat = 23.13
          ..myLng = 113.26
          ..myPositionReportable = true;
        h.beacon.beaconAttachedDetail = 'B=85%';
        h.link
          ..usingRf = true
          ..connected = true;
        h.rig
          ..rigConnected = true
          ..rigPtt = false;
        h.features.appMode = AppMode.satellite;
      },
    );

    final st = h.vm.state;
    expect(st.satName, 'ISS');
    expect(st.satSelected, isNotNull);
    expect(st.stationsVersion, 3);
    expect(st.stations, [rfStation]);
    expect(h.vm.isRfHeard(rfStation), isTrue);
    expect(h.vm.isFavorite('ISS'), isTrue);
    expect(st.tileCacheOn, isFalse);
    expect(st.offlineOnly, isTrue);
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.myLat, 23.13);
    expect(st.myLng, 113.26);
    expect(st.myGrid, 'OL63');
    expect(st.myPositionReportable, isTrue);
    expect(st.beaconAttachedDetail, 'B=85%');
    expect(st.usingRf, isTrue);
    expect(st.connected, isTrue);
    expect(st.rigConnected, isTrue);
    expect(st.rigPtt, isFalse);
    expect(st.appMode, AppMode.satellite);
    expect(h.vm.tick, same(h.ticker.tick));
    h.dispose();
  });

  test('streams, commands and reloadSettings update state', () async {
    final h = _Harness();
    h.notifications = 0;

    h.stats.emitVersion(7);
    await Future<void>.delayed(Duration.zero);
    expect(h.vm.state.stationsVersion, 7);
    expect(h.notifications, 1);

    h.vm.toggleFavorite('ISS');
    expect(h.vm.isFavorite('ISS'), isTrue);
    expect(h.vm.state.isFavorite('ISS'), isTrue);

    h.vm.setAppMode(AppMode.sheet);
    expect(h.features.appMode, AppMode.sheet);
    expect(h.vm.state.appMode, AppMode.sheet);

    await h.vm.rigSetFreq(435800000);
    expect(h.rig.rigFreqHz, 435800000);

    h.vm.sendBeacon();
    expect(h.beacon.sendBeaconCalls, 1);

    await h.settings.write(const SatelliteSettings(name: 'SO-50'));
    h.vm.reloadSettings();
    expect(h.vm.state.satName, 'SO-50');
    h.dispose();
  });

  test('dispose cancels stream and removes listeners', () async {
    final h = _Harness();
    h.notifications = 0;
    h.disposeVm();

    h.stats.emitVersion(9);
    await Future<void>.delayed(Duration.zero);
    h.rig.rigConnected = true;
    h.rig.publish();
    h.coordinator.setSatName('NO-84');
    expect(h.vm.state.stationsVersion, 0);
    expect(h.vm.state.rigConnected, isFalse);
    expect(h.vm.state.satName, '');
    expect(h.notifications, 0);
    h.dispose();
  });
}
