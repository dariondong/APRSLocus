import 'package:aprslocus/domain/position/position_source.dart';
import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:aprslocus/ui/scenes/satellite/sat_overlay_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_app_lifecycle_repository.dart';
import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_device_status_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_position_repository.dart';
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
  _Harness({
    void Function(_Harness h)? setup,
    void Function()? onShutdown,
  }) {
    coordinator = SatelliteCoordinator(
      events: _Events(),
      position: FakePositionRepository(),
      tleFetcher: _Fetcher(),
    );
    setup?.call(this);
    vm = SatOverlayViewModel(
      coordinator: coordinator,
      position: _PosSource(location),
      ticker: ticker,
      lifecycle: lifecycle,
      identity: identity,
      location: location,
      beacon: beacon,
      health: health,
      features: features,
      link: link,
      deviceStatus: deviceStatus,
      onShutdown: onShutdown,
    );
    vm.addListener(() => notifications++);
  }

  final FakeTickerRepository ticker = FakeTickerRepository();
  final FakeAppLifecycleRepository lifecycle = FakeAppLifecycleRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeBeaconRepository beacon = FakeBeaconRepository();
  final FakeHealthRepository health = FakeHealthRepository();
  final FakeFeatureSettingsRepository features = FakeFeatureSettingsRepository();
  final FakeLinkSourceRepository link = FakeLinkSourceRepository();
  final FakeDeviceStatusRepository deviceStatus = FakeDeviceStatusRepository();
  late final SatelliteCoordinator coordinator;
  late final SatOverlayViewModel vm;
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
    lifecycle.dispose();
    identity.dispose();
    location.dispose();
    beacon.dispose();
    health.dispose();
    features.dispose();
    link.dispose();
    deviceStatus.dispose();
  }
}

void main() {
  test('initial sync snapshots all overlay dependencies', () {
    final h = _Harness(
      setup: (h) {
        h.coordinator
          ..satelliteMode = true
          ..satName = 'ISS'
          ..satTleText = _issText
          ..satUpMhz = 145.825
          ..satDownMhz = 145.825
          ..satTone = '67.0';
        h.identity.myFullCall = 'BG7LZG-7';
        h.link
          ..usingRf = true
          ..connected = true;
        h.location
          ..myHasFix = true
          ..myLat = 39.9
          ..myLng = 116.4
          ..myAlt = 55
          ..mySpeed = 12
          ..myCourse = 180
          ..myPositionReportable = true;
        h.features
          ..miniStyle = 'large'
          ..miniItems = <String>['speed', 'batt'];
        h.deviceStatus.battery = 88;
        h.health.myHr = 75;
        h.beacon.nextBeaconIn = '00:42';
      },
    );

    final st = h.vm.state;
    expect(st.isDisposed, isFalse);
    expect(st.satelliteMode, isTrue);
    expect(st.usingRf, isTrue);
    expect(st.connected, isTrue);
    expect(st.myPositionReportable, isTrue);
    expect(st.satName, 'ISS');
    expect(st.satSelected, isNotNull);
    expect(st.satUpMhz, 145.825);
    expect(st.satDownMhz, 145.825);
    expect(st.satTone, '67.0');
    expect(st.myFullCall, 'BG7LZG-7');
    expect(st.miniStyle, 'large');
    expect(st.miniItems, ['speed', 'batt']);
    expect(st.myLat, 39.9);
    expect(st.myLng, 116.4);
    expect(st.myHasFix, isTrue);
    expect(st.mySpeed, 12);
    expect(st.myCourse, 180);
    expect(st.myAlt, 55);
    expect(st.myGrid, 'OL63');
    expect(st.battery, 88);
    expect(st.myHr, 75);
    expect(st.nextBeaconIn, '00:42');
    expect(h.vm.tick, same(h.ticker.tick));
    h.dispose();
  });

  test('repository updates refresh state and sendBeacon delegates', () {
    final h = _Harness();
    h.notifications = 0;

    h.deviceStatus.battery = 64;
    h.deviceStatus.publish();
    expect(h.notifications, 1);
    expect(h.vm.state.battery, 64);

    h.deviceStatus.publish();
    expect(h.notifications, 1);

    h.health.myHr = 92;
    h.health.publish();
    expect(h.vm.state.myHr, 92);

    h.vm.sendBeacon();
    expect(h.beacon.sendBeaconCalls, 1);
    h.dispose();
  });

  test('shutdown hook registers, fires, detaches and cleans up on dispose', () {
    var shutdownCalls = 0;
    final h = _Harness(onShutdown: () => shutdownCalls++);
    expect(h.lifecycle.shutdownHooks.length, 1);

    h.lifecycle.runShutdownHooks();
    expect(shutdownCalls, 1);

    h.vm.detachShutdownHook();
    expect(h.lifecycle.shutdownHooks, isEmpty);

    h.vm.setShutdownHandler(() => shutdownCalls++);
    expect(h.lifecycle.shutdownHooks.length, 1);

    h.disposeVm();
    expect(h.lifecycle.shutdownHooks, isEmpty);

    h.notifications = 0;
    h.deviceStatus.battery = 15;
    h.deviceStatus.publish();
    h.coordinator.setSatelliteMode(true);
    expect(h.notifications, 0);
    expect(h.vm.state.battery, -1);
    h.dispose();
  });
}
