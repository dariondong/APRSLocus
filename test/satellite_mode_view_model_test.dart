import 'package:aprslocus/data/repositories/satellite_settings_repository.dart';
import 'package:aprslocus/domain/position/position_source.dart';
import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/domain/satellite/satellite_settings.dart';
import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:aprslocus/ui/scenes/satellite/satellite_mode_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_on_air_repository.dart';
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
  String text = _issText;
  Object? error;

  @override
  Future<String> fetchTle(Uri uri, Duration timeout) async {
    if (error != null) throw error!;
    return text;
  }
}

class _PosSource implements PositionSource {
  _PosSource(this.repo);

  final FakePositionRepository repo;

  @override
  double? get latitude => repo.myLat;

  @override
  double? get longitude => repo.myLng;
}

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    store = FakeKeyValueStore();
    settings = SatelliteSettingsRepository(store);
    coordinator = SatelliteCoordinator(
      events: _Events(),
      position: position,
      tleFetcher: fetcher,
    );
    setup?.call(this);
    vm = SatelliteModeViewModel(
      coordinator: coordinator,
      position: _PosSource(position),
      settings: settings,
      onAir: onAir,
      ticker: ticker,
    );
    vm.addListener(() => notifications++);
  }

  late final FakeKeyValueStore store;
  late final SatelliteSettingsRepository settings;
  final FakePositionRepository position = FakePositionRepository(
    myLat: 23.13,
    myLng: 113.26,
  );
  final _Fetcher fetcher = _Fetcher();
  final FakeOnAirRepository onAir = FakeOnAirRepository();
  final FakeTickerRepository ticker = FakeTickerRepository();
  late final SatelliteCoordinator coordinator;
  late final SatelliteModeViewModel vm;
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
    ticker.dispose();
  }
}

void main() {
  test('initial sync snapshots coordinator, position and ticker', () {
    final h = _Harness(
      setup: (h) {
        h.coordinator
          ..satName = 'ISS'
          ..satTleText = _issText
          ..satUpMhz = 145.990
          ..satDownMhz = 437.800
          ..satPath = 'WIDE1-1'
          ..satTone = '67.0'
          ..satAutoDoppler = true
          ..satQsoOn = true;
      },
    );

    final st = h.vm.state;
    expect(st.satName, 'ISS');
    expect(st.syncing, isFalse);
    expect(st.selected, isNotNull);
    expect(st.myLat, 23.13);
    expect(st.myLng, 113.26);
    expect(st.upMhz, 145.990);
    expect(st.downMhz, 437.800);
    expect(st.path, 'WIDE1-1');
    expect(st.tone, '67.0');
    expect(st.autoDoppler, isTrue);
    expect(st.qsoOn, isTrue);
    expect(h.vm.tick, same(h.ticker.tick));
    h.dispose();
  });

  test('setters, saveOnAir and reloadSettings update state', () async {
    final h = _Harness();
    h.notifications = 0;

    h.vm.setFreqs(up: 145.900, down: 435.200);
    expect(h.vm.state.upMhz, 145.900);
    expect(h.vm.state.downMhz, 435.200);

    h.vm.setPath('ariss');
    expect(h.vm.state.path, 'ARISS');

    h.vm.setTone('107.2');
    expect(h.vm.state.tone, '107.2');

    h.vm.setAutoDoppler(true);
    expect(h.vm.state.autoDoppler, isTrue);

    h.vm.setQsoOn(true);
    expect(h.vm.state.qsoOn, isTrue);

    expect(
      h.vm.saveOnAir(freq: '435.200', mode: 'FM', extra: ''),
      isTrue,
    );
    expect(h.onAir.saveCalls, 1);
    expect(h.onAir.lastFreq, '435.200');

    await h.settings.write(
      const SatelliteSettings(
        name: 'SO-50',
        path: 'SGATE',
        tone: '74.4',
        upMhz: 145.850,
        downMhz: 436.795,
        autoDoppler: false,
        qsoOn: false,
      ),
    );
    h.vm.reloadSettings();
    expect(h.vm.state.satName, 'SO-50');
    expect(h.vm.state.path, 'SGATE');
    expect(h.vm.state.tone, '74.4');
    expect(h.vm.state.upMhz, 145.850);
    expect(h.vm.state.downMhz, 436.795);
    expect(h.vm.state.autoDoppler, isFalse);
    expect(h.vm.state.qsoOn, isFalse);
    h.dispose();
  });

  test('syncEphemeris handles success and failure', () async {
    final h = _Harness();
    expect(await h.vm.syncEphemeris(), isTrue);
    expect(h.vm.state.satName, 'ISS');
    expect(h.vm.state.selected, isNotNull);
    expect(h.vm.state.syncing, isFalse);

    h.fetcher.error = StateError('network');
    expect(await h.vm.syncEphemeris(), isFalse);
    expect(h.vm.state.syncing, isFalse);
    h.dispose();
  });

  test('dispose removes listeners', () {
    final h = _Harness();
    h.notifications = 0;
    h.disposeVm();

    h.coordinator.setSatPath('WIDE2-2');
    h.onAir.saveOnAir(freq: '145.500', mode: 'FM', extra: '');
    expect(h.vm.state.path, 'ARISS');
    expect(h.notifications, 0);
    h.dispose();
  });
}
