import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/ui/scenes/home/my_panel_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_ticker_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = MyPanelViewModel(
      location: location,
      identity: identity,
      beacon: beacon,
      links: links,
      linkSource: linkSource,
      stats: stats,
      ticker: ticker,
    );
  }

  final location = FakeLocationRepository();
  final identity = FakeIdentityRepository();
  final beacon = FakeBeaconRepository();
  final links = FakeDeviceLinksRepository();
  final linkSource = FakeLinkSourceRepository();
  final stats = FakeStationStatsRepository();
  final ticker = FakeTickerRepository();
  late final MyPanelViewModel vm;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    vm.dispose();
    location.dispose();
    beacon.dispose();
    links.dispose();
    linkSource.dispose();
    stats.dispose();
    ticker.dispose();
  }
}

void main() {
  test('initial sync snapshots all panel repositories', () {
    final h = _Harness(setup: (h) {
      h.location
        ..myHasFix = true
        ..myLat = 39.9042
        ..myLng = 116.4074
        ..myPositionReportable = true
        ..locStatus = '定位正常';
      h.location.loc.debugMarkRunning();
      h.identity
        ..myCall = 'BG7LZG-9'
        ..myFullCall = 'BG7LZG-9';
      h.beacon
        ..beaconEnabled = true
        ..smartBeaconEnabled = true
        ..beaconIntervalNow = 30
        ..beaconsSent = 5
        ..beaconPhase = BeaconPhase.counting
        ..nextBeaconIn = '12s'
        ..beaconNeedsRfEnable = true;
      h.links
        ..pkwdwplOn = true
        ..audio.config.icomLan = const IcomLanConfig(
          host: '',
          username: '',
          password: '',
          model: WlanRadioModel.ic9700,
        );
      h.links.pkwdwpl.rxFrames = 9;
      h.linkSource
        ..connected = true
        ..connecting = false
        ..isIcomLanTx = true
        ..usingAudio = true
        ..usingTnc = false
        ..txSourceUp = true
        ..readOnlyMode = false;
      h.stats.packetsPerMin = 14;
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.myCall, 'BG7LZG-9');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.myPosStr, '39.9042, 116.4074');
    expect(st.myGrid, 'OL63');
    expect(st.myLat, 39.9042);
    expect(st.myLng, 116.4074);
    expect(st.myPositionReportable, isTrue);
    expect(st.locRunning, isTrue);
    expect(st.locationStatus, '定位正常');
    expect(st.connected, isTrue);
    expect(st.connecting, isFalse);
    expect(st.isIcomLanTx, isTrue);
    expect(st.usingAudio, isTrue);
    expect(st.usingTnc, isFalse);
    expect(st.icomLanModelId, 'IC-9700');
    expect(st.packetsPerMin, 14);
    expect(st.beaconPhase, BeaconPhase.counting);
    expect(st.nextBeaconIn, '12s');
    expect(st.beaconNeedsRfEnable, isTrue);
    expect(st.beaconsSent, 5);
    expect(st.beaconEnabled, isTrue);
    expect(st.smartBeaconEnabled, isTrue);
    expect(st.beaconIntervalNow, 30);
    expect(st.txSourceUp, isTrue);
    expect(st.pkwdwplOn, isTrue);
    expect(st.pkwdwplRxFrames, 9);
    expect(st.readOnlyMode, isFalse);
  });

  test('repository notifications update state once and skip equal snapshots',
      () {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    h.beacon.notifyListeners();
    expect(notifications, 0);

    h.beacon
      ..beaconPhase = BeaconPhase.needConfirm
      ..nextBeaconIn = '--';
    h.beacon.notifyListeners();
    expect(h.vm.state.beaconPhase, BeaconPhase.needConfirm);
    expect(h.vm.state.nextBeaconIn, '--');
    expect(notifications, 1);

    h.location
      ..myHasFix = true
      ..myLat = 23.1
      ..myLng = 113.2
      ..myPositionReportable = true
      ..locStatus = '定位正常';
    h.location.notifyListeners();
    expect(h.vm.state.myPosStr, '23.1000, 113.2000');
    expect(h.vm.state.myPositionReportable, isTrue);
    expect(h.vm.state.locationStatus, '定位正常');
    expect(notifications, 2);

    h.location.markLocationRunning();
    expect(h.vm.state.locRunning, isTrue);
    expect(notifications, 3);

    h.stats.packetsPerMin = 7;
    h.stats.notifyListeners();
    expect(h.vm.state.packetsPerMin, 7);
    expect(notifications, 4);

    h.links
      ..pkwdwplOn = true;
    h.links.pkwdwpl.rxFrames = 4;
    h.links.notifyListeners();
    expect(h.vm.state.pkwdwplOn, isTrue);
    expect(h.vm.state.pkwdwplRxFrames, 4);
    expect(notifications, 5);

    h.linkSource
      ..connected = true
      ..txSourceUp = true
      ..readOnlyMode = true;
    h.linkSource.notifyListeners();
    expect(h.vm.state.connected, isTrue);
    expect(h.vm.state.txSourceUp, isTrue);
    expect(h.vm.state.readOnlyMode, isTrue);
    expect(notifications, 6);

    h.beacon
      ..smartBeaconEnabled = true
      ..beaconIntervalNow = 45
      ..beaconsSent = 3
      ..beaconNeedsRfEnable = true;
    h.beacon.notifyListeners();
    expect(h.vm.state.smartBeaconEnabled, isTrue);
    expect(h.vm.state.beaconIntervalNow, 45);
    expect(h.vm.state.beaconsSent, 3);
    expect(h.vm.state.beaconNeedsRfEnable, isTrue);
    expect(notifications, 7);
  });

  test('toggleConnect delegates to link source repository', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    await h.vm.toggleConnect();
    expect(h.linkSource.toggleCalls, 1);
    expect(h.vm.state.connected, isTrue);
    expect(notifications, 1);

    await h.vm.toggleConnect();
    expect(h.linkSource.toggleCalls, 2);
    expect(h.vm.state.connected, isFalse);
    expect(notifications, 2);
  });

  test('tick and beacon accessors expose injected repositories', () {
    final h = _Harness();
    addTearDown(h.dispose);

    expect(h.vm.tick, same(h.ticker.tick));
    expect(h.vm.beacon, same(h.beacon));
  });

  test('dispose removes listeners and stops state updates', () {
    final h = _Harness();
    h.beacon.beaconPhase = BeaconPhase.counting;
    h.beacon.notifyListeners();
    expect(h.vm.state.beaconPhase, BeaconPhase.counting);

    var notifications = 0;
    h.vm.addListener(() => notifications++);
    h.vm.dispose();

    h.beacon
      ..beaconPhase = BeaconPhase.imminent
      ..notifyListeners();
    h.location
      ..myPositionReportable = true
      ..notifyListeners();
    h.links
      ..pkwdwplOn = true
      ..notifyListeners();
    h.linkSource
      ..connected = true
      ..notifyListeners();
    h.stats
      ..packetsPerMin = 99
      ..notifyListeners();

    expect(h.vm.state.beaconPhase, BeaconPhase.counting);
    expect(h.vm.state.myPositionReportable, isFalse);
    expect(h.vm.state.pkwdwplOn, isFalse);
    expect(h.vm.state.connected, isFalse);
    expect(h.vm.state.packetsPerMin, 0);
    expect(notifications, 0);
    h.location.dispose();
    h.beacon.dispose();
    h.links.dispose();
    h.linkSource.dispose();
    h.stats.dispose();
    h.ticker.dispose();
  });
}
