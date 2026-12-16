import 'package:aprslocus/domain/satellite/satellite_coordinator.dart';
import 'package:aprslocus/domain/services/satellite_event_sink.dart';
import 'package:aprslocus/domain/services/tle_fetcher.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_position_repository.dart';

const _issL1 =
    '1 25544U 98067A   26325.78470666  .00010099  00000+0  18759-3 0  9993';
const _issL2 =
    '2 25544  51.6319 240.1895 0007379  51.3703 308.7945 15.49538290596182';
const _issText = 'ISS (ZARYA)\n$_issL1\n$_issL2\n';

class _FakeEvents implements SatelliteEventSink {
  final List<String> calls = [];

  @override
  void onChanged() => calls.add('changed');

  @override
  void onPersist() => calls.add('persist');

  @override
  void onPublishOnAir() => calls.add('publish');

  @override
  void onApplySavedTheme() => calls.add('theme');

  @override
  void onUpdateNotification() => calls.add('notification');

  @override
  void onEnterSatelliteMode() => calls.add('enter');
}

class _FakeTleFetcher implements TleFetcher {
  String text = _issText;
  Object? error;
  final List<Uri> uris = [];
  final List<Duration> timeouts = [];

  @override
  Future<String> fetchTle(Uri uri, Duration timeout) async {
    uris.add(uri);
    timeouts.add(timeout);
    if (error != null) throw error!;
    return text;
  }
}

SatelliteCoordinator _coordinator({
  _FakeEvents? events,
  FakePositionRepository? position,
  _FakeTleFetcher? tle,
}) {
  return SatelliteCoordinator(
    events: events ?? _FakeEvents(),
    position: position ?? FakePositionRepository(),
    tleFetcher: tle ?? _FakeTleFetcher(),
  );
}

void main() {
  test('setSatelliteMode triggers enter theme persist notify and update', () {
    final events = _FakeEvents();
    final c = _coordinator(events: events);

    c.setSatelliteMode(true);

    expect(c.satelliteMode, isTrue);
    expect(events.calls, [
      'enter',
      'theme',
      'persist',
      'changed',
      'notification',
    ]);

    events.calls.clear();
    c.setSatelliteMode(false);

    expect(c.satelliteMode, isFalse);
    expect(events.calls, ['theme', 'persist', 'changed', 'notification']);
  });

  test('setSatelliteMode with same value does nothing', () {
    final events = _FakeEvents();
    final c = _coordinator(events: events);

    c.setSatelliteMode(false);

    expect(events.calls, isEmpty);
  });

  test('setSatQsoOn publishes on air only when enabled', () {
    final events = _FakeEvents();
    final c = _coordinator(events: events);

    c.setSatQsoOn(true);
    expect(c.satQsoOn, isTrue);
    expect(events.calls, ['persist', 'changed', 'publish']);

    events.calls.clear();
    c.setSatQsoOn(false);
    expect(events.calls, ['persist', 'changed']);
  });

  test('satPasses uses position repository and returns empty without fix', () {
    final position = FakePositionRepository(myLat: 23.13, myLng: 113.26);
    final c = _coordinator(position: position);
    c.setSatName('ISS');
    c.satTleText = _issText;

    expect(c.satPasses(), isNotEmpty);

    position.myLat = null;
    position.myLng = null;
    expect(c.satPasses(), isEmpty);
  });

  test(
    'syncSatEphemeris fetches tle and populates favorites and name',
    () async {
      final events = _FakeEvents();
      final tle = _FakeTleFetcher();
      final c = _coordinator(events: events, tle: tle);

      final ok = await c.syncSatEphemeris();

      expect(ok, isTrue);
      expect(tle.uris.single.toString(), contains('celestrak.org'));
      expect(tle.timeouts.single, const Duration(seconds: 25));
      expect(c.satTleText, _issText);
      expect(c.satSyncedAt, isNotEmpty);
      expect(c.satFavorites, isNotEmpty);
      expect(c.satName, isNotEmpty);
      expect(c.satSyncing, isFalse);
      expect(c.satError, isEmpty);
      expect(events.calls, contains('persist'));
      expect(events.calls.last, 'changed');
    },
  );

  test('syncSatEphemeris reports fetch failure through events', () async {
    final events = _FakeEvents();
    final tle = _FakeTleFetcher()..error = StateError('offline');
    final c = _coordinator(events: events, tle: tle);

    final ok = await c.syncSatEphemeris();

    expect(ok, isFalse);
    expect(c.satError, contains('offline'));
    expect(c.satSyncing, isFalse);
    expect(events.calls.last, 'changed');
  });

  test('detach suppresses event sink callbacks', () {
    final events = _FakeEvents();
    final c = _coordinator(events: events);
    c.detach();

    c.setSatelliteMode(true);
    c.setSatQsoOn(true);

    expect(events.calls, isEmpty);
    expect(c.satelliteMode, isTrue);
  });
}
