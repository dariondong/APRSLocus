import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/model/onair.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/onair_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_k10_usage_repository.dart';
import 'support/fakes/fake_on_air_repository.dart';
import 'support/fakes/fake_position_repository.dart';
import 'support/fakes/fake_station_detail_repository.dart';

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

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    coordinator = SatelliteCoordinator(
      events: _Events(),
      position: position,
      tleFetcher: _Fetcher(),
    );
    setup?.call(this);
    vm = OnAirViewModel(
      onAir: onAir,
      satellite: coordinator,
      position: position,
      stationDetail: stationDetail,
      k10: k10,
    );
    vm.addListener(() => notifications++);
  }

  final FakeOnAirRepository onAir = FakeOnAirRepository();
  final FakePositionRepository position = FakePositionRepository();
  final FakeStationDetailRepository stationDetail =
      FakeStationDetailRepository();
  final FakeK10UsageRepository k10 = FakeK10UsageRepository();
  late final SatelliteCoordinator coordinator;
  late final OnAirViewModel vm;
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
    onAir.dispose();
    stationDetail.dispose();
    k10.dispose();
  }
}

OnAirFriend _friend(String call, {String freq = '145.500'}) => OnAirFriend(
      Station(
        call: call,
        symbol: '>',
        lat: 39.9,
        lng: 116.4,
        lastHeard: DateTime(2026, 1, 1),
      ),
      OnAirInfo(freq: freq, mode: 'FM'),
    );

void main() {
  test('initial sync snapshots on-air, satellite, position and link state', () {
    final friend = _friend('BA3RZL');
    final h = _Harness(setup: (h) {
      h.onAir
        ..onAirOn = true
        ..onAirFreq = '145.500'
        ..onAirMode = 'FM'
        ..onAirExtra = 'GP 5W'
        ..onAirTtlMinutes = 45
        ..onAirMaxKm = 80
        ..onAirLegacyCompat = false
        ..onAirFriends = [friend]
        ..onAirVisible = true
        ..onAirServerUp = true;
      h.k10.msgLinkUp = true;
      h.position
        ..myLat = 40.0
        ..myLng = 117.0;
      h.coordinator
        ..satQsoOn = true
        ..satName = 'ISS'
        ..satPassIndex = 2
        ..satSyncedAt = '2026-01-01T00:00:00Z'
        ..satSyncing = true;
    });
    final st = h.vm.state;
    expect(st.onAirOn, isTrue);
    expect(st.onAirFreq, '145.500');
    expect(st.onAirMode, 'FM');
    expect(st.onAirExtra, 'GP 5W');
    expect(st.onAirTtlMinutes, 45);
    expect(st.onAirMaxKm, 80);
    expect(st.onAirLegacyCompat, isFalse);
    expect(st.onAirInfo.freq, '145.500');
    expect(st.onAirFriends, [friend]);
    expect(st.onAirVisible, isTrue);
    expect(st.onAirServerUp, isTrue);
    expect(st.msgLinkUp, isTrue);
    expect(st.myLat, 40.0);
    expect(st.myLng, 117.0);
    expect(st.satQsoOn, isTrue);
    expect(st.satName, 'ISS');
    expect(st.satPassIndex, 2);
    expect(st.satSyncedAt, '2026-01-01T00:00:00Z');
    expect(st.satSyncing, isTrue);
    h.dispose();
  });

  test('repository notification updates state once and dedupes equal syncs', () {
    final h = _Harness();
    h.notifications = 0;
    h.onAir.onAirFreq = '439.600';
    h.onAir.notifyListeners();
    expect(h.notifications, 1);
    expect(h.vm.state.onAirFreq, '439.600');
    expect(h.vm.state.onAirInfo.freq, '439.600');
    h.onAir.notifyListeners();
    expect(h.notifications, 1);
    h.k10.msgLinkUp = true;
    h.k10.publish();
    expect(h.notifications, 2);
    expect(h.vm.state.msgLinkUp, isTrue);
    h.dispose();
  });

  test('on-air setters and save delegate to on-air repository', () {
    final h = _Harness();
    h.vm.setOnAirOn(true);
    expect(h.onAir.setOnAirOnCalls, 1);
    expect(h.vm.state.onAirOn, isTrue);
    h.vm.setOnAirTtlMinutes(60);
    expect(h.onAir.ttlCalls, 1);
    expect(h.vm.state.onAirTtlMinutes, 60);
    h.vm.setOnAirMaxKm(120);
    expect(h.onAir.maxKmCalls, 1);
    expect(h.vm.state.onAirMaxKm, 120);
    h.vm.setOnAirLegacyCompat(false);
    expect(h.onAir.legacyCalls, 1);
    expect(h.vm.state.onAirLegacyCompat, isFalse);
    final ok = h.vm.saveOnAir(freq: '145.500', mode: 'FM', extra: 'GP 5W');
    expect(ok, isTrue);
    expect(h.onAir.saveCalls, 1);
    expect(h.onAir.lastFreq, '145.500');
    expect(h.onAir.lastMode, 'FM');
    expect(h.onAir.lastExtra, 'GP 5W');
    expect(h.vm.state.onAirFreq, '145.500');
    expect(h.vm.state.onAirExtra, 'GP 5W');
    h.onAir.saveResult = false;
    expect(
      h.vm.saveOnAir(freq: 'bad', mode: 'FM', extra: ''),
      isFalse,
    );
    expect(h.vm.state.onAirFreq, '145.500');
    h.dispose();
  });

  test('message and satellite commands delegate and update snapshot', () {
    final h = _Harness();
    h.vm.sendMessage('BA3RZL', 'QSY 145.500MHz?');
    expect(h.stationDetail.sentMessages.single.to, 'BA3RZL');
    expect(h.stationDetail.sentMessages.single.text, 'QSY 145.500MHz?');
    h.vm.setSatQsoOn(true);
    expect(h.coordinator.satQsoOn, isTrue);
    expect(h.vm.state.satQsoOn, isTrue);
    h.vm.setSatName('ISS');
    expect(h.coordinator.satName, 'ISS');
    expect(h.vm.state.satName, 'ISS');
    h.vm.setSatPassIndex(1);
    expect(h.coordinator.satPassIndex, 1);
    expect(h.vm.state.satPassIndex, 1);
    expect(h.vm.satPasses(), isEmpty);
    expect(h.vm.satIsCustom('ISS'), isFalse);
    h.dispose();
  });

  test('dispose removes repository and coordinator listeners', () {
    final h = _Harness();
    h.notifications = 0;
    h.disposeVm();
    h.onAir.onAirFreq = '999.000';
    h.onAir.notifyListeners();
    h.coordinator.setSatQsoOn(true);
    h.coordinator.setSatName('ISS');
    expect(h.vm.state.onAirFreq, '');
    expect(h.vm.state.satQsoOn, isFalse);
    expect(h.vm.state.satName, '');
    expect(h.notifications, 0);
    h.dispose();
  });
}
