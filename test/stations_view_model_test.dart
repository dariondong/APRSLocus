import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:aprslocus/ui/scenes/stations/stations_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_station_detail_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_ticker_repository.dart';

class _Harness {
  final stats = FakeStationStatsRepository();
  final detail = FakeStationDetailRepository();
  final ticker = FakeTickerRepository();
  late final StationsViewModel vm;

  _Harness() {
    vm = StationsViewModel(stats: stats, detail: detail, ticker: ticker);
  }

  void dispose() {
    vm.dispose();
    stats.dispose();
    detail.dispose();
    ticker.dispose();
  }
}

Station _station(
  String call, {
  St status = St.online,
  DateTime? lastHeard,
  String? comment,
  double lat = 23,
  double lng = 113,
}) =>
    Station(
      call: call,
      symbol: '>',
      lat: lat,
      lng: lng,
      lastHeard: lastHeard ?? DateTime.now(),
      status: status,
      comment: comment,
    );


bool _match(Station s, String q) =>
    s.call.toLowerCase().contains(q) ||
    (s.comment ?? '').toLowerCase().contains(q);

void main() {
  test('initial sync snapshots all station page repositories', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final station = _station('BG7LZQ-9');
    h.stats
      ..stationsVersion = 7
      ..stations = [station]
      ..stationFilter = const StationFilter(status: 'moving')
      ..stationSort = 'recent'
      ..online = 12
      ..moving = 3
      ..stoppedCount = 9
      ..receiveCountries = ['CN', 'JP']
      ..receiveOthers = true
      ..myHasFix = true
      ..myLat = 23.1
      ..myLng = 113.2;
    h.stats.notifyListeners();

    expect(h.vm.state.stationsVersion, 7);
    expect(h.vm.state.stations, [station]);
    expect(h.vm.state.stationFilter.status, 'moving');
    expect(h.vm.state.stationSort, 'recent');
    expect(h.vm.state.online, 12);
    expect(h.vm.state.moving, 3);
    expect(h.vm.state.stoppedCount, 9);
    expect(h.vm.state.receiveCountries, ['CN', 'JP']);
    expect(h.vm.state.receiveOthers, isTrue);
    expect(h.vm.state.myHasFix, isTrue);
    expect(h.vm.state.myLat, 23.1);
    expect(h.vm.state.myLng, 113.2);
    expect(h.vm.state.stationCount, 1);
    expect(h.vm.state.hasMyStation, isTrue);
  });

  test('repository notifications update state once and skip equal snapshots', () {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    h.stats.notifyListeners();
    expect(notifications, 0);

    h.stats.online = 4;
    h.stats.notifyListeners();
    expect(h.vm.state.online, 4);
    expect(notifications, 1);

    h.stats.myHasFix = true;
    h.stats.myLat = 1.5;
    h.stats.myLng = 2.5;
    h.detail.notifyListeners();
    expect(h.vm.state.myHasFix, isTrue);
    expect(h.vm.state.myLat, 1.5);
    expect(notifications, 2);
  });

  test('stations stream updates version and notifies once', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    h.stats.emitVersion(3);
    await Future<void>.delayed(Duration.zero);
    expect(h.vm.state.stationsVersion, 3);
    expect(notifications, 1);

    h.stats.emitVersion(3);
    await Future<void>.delayed(Duration.zero);
    expect(notifications, 1);
  });

  test('setFilter and setSort delegate and update synchronously', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    h.vm.setFilter(const StationFilter(status: 'online'));
    expect(h.stats.stationFilter.status, 'online');
    expect(h.vm.state.stationFilter.status, 'online');
    expect(notifications, 1);
    await Future<void>.delayed(Duration.zero);

    h.vm.setSort('distance');
    expect(h.stats.stationSort, 'distance');
    expect(h.vm.state.stationSort, 'distance');
    expect(notifications, 2);
  });

  test('favorite, focus and station permission delegate to repositories', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final a = _station('BG7LZQ-9');
    final b = _station('N0CALL');
    h.stats.stations = [a, b];
    h.stats.allowed = (s) => s.call == 'BG7LZQ-9';

    h.vm.toggleFavorite('BG7LZQ-9');
    expect(h.detail.toggledFavorites, ['BG7LZQ-9']);

    h.vm.focusOnMap(a);
    expect(h.detail.focusedStations, [a]);

    expect(h.vm.stationAllowedFor(a), isTrue);
    expect(h.vm.stationAllowedFor(b), isFalse);
  });

  test('tick exposes ticker value listenable', () {
    final h = _Harness();
    addTearDown(h.dispose);

    expect(h.vm.tick, same(h.ticker.tick));
    h.ticker.tick.value = 5;
    expect(h.vm.tick.value, 5);
  });

  test('stationsFor sorts by call, recent, distance and status', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final old = _station(
      'CALL-A',
      lastHeard: DateTime(2026, 1, 1),
      lat: 24,
      lng: 114,
    );
    final mid = _station(
      'CALL-B',
      status: St.moving,
      lastHeard: DateTime(2026, 1, 2),
      lat: 23.0,
      lng: 113.0,
    );
    final near = _station(
      'CALL-C',
      status: St.stopped,
      lastHeard: DateTime(2026, 1, 3),
      lat: 23.001,
      lng: 113.001,
    );
    h.stats
      ..stations = [old, mid, near]
      ..myHasFix = true
      ..myLat = 23.0
      ..myLng = 113.0;
    h.stats.notifyListeners();

    expect(h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call), [
      'CALL-A',
      'CALL-B',
      'CALL-C',
    ]);

    h.vm.setSort('recent');
    expect(h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call), [
      'CALL-C',
      'CALL-B',
      'CALL-A',
    ]);

    h.vm.setSort('distance');
    expect(h.vm.stationsFor('', matchesQuery: _match).first.call, 'CALL-B');

    h.vm.setSort('status');
    expect(h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call).toList(), [
      'CALL-C',
      'CALL-B',
      'CALL-A',
    ]);
  });

  test('stationsFor applies permission, query, filter and extra station', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final a = _station('BG7LZQ-9', comment: 'alpha station');
    final b = _station(
      'N0CALL',
      status: St.moving,
      comment: 'beta station',
    );
    final blocked = _station('BLOCKED');
    final extra = _station('BS7H', comment: 'huangyan');
    h.stats
      ..stations = [a, b, blocked]
      ..allowed = (s) => s.call != 'BLOCKED';
    h.stats.notifyListeners();

    expect(h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call), ['BG7LZQ-9', 'N0CALL']);

    expect(h.vm.stationsFor('alpha', matchesQuery: _match).map((s) => s.call), ['BG7LZQ-9']);
    expect(h.vm.stationsFor('beta', matchesQuery: _match).map((s) => s.call), ['N0CALL']);

    h.vm.setFilter(const StationFilter(status: 'moving'));
    expect(h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call), ['N0CALL']);

    h.vm.setFilter(const StationFilter());
    expect(
      h.vm.stationsFor('huangyan', huangyan: extra, matchesQuery: _match).map((s) => s.call),
      contains('BS7H'),
    );
  });

  test('stationsFor reuses cache until version or query changes', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    h.stats.stations = [_station('BG7LZQ-9')];
    h.stats.notifyListeners();

    final first = h.vm.stationsFor('bg7', matchesQuery: _match);
    final second = h.vm.stationsFor('bg7', matchesQuery: _match);
    final third = h.vm.stationsFor('bg7', matchesQuery: _match);
    expect(first.map((s) => s.call), ['BG7LZQ-9']);
    expect(second.map((s) => s.call), ['BG7LZQ-9']);
    expect(identical(second, third), isTrue);

    h.stats.emitVersion(9);
    h.stats.stations = [_station('BG7LZQ-9'), _station('BG7LZQ-7')];
    await Future<void>.delayed(Duration.zero);
    final fourth = h.vm.stationsFor('bg7', matchesQuery: _match);
    expect(fourth.map((s) => s.call), ['BG7LZQ-7', 'BG7LZQ-9']);
  });

  test('source and range filters narrow and clear together', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final now = DateTime.now();
    final fresh = _station('FRESH')..heardVia = 'k10';
    final stale = _station(
      'STALE',
      lastHeard: now.subtract(const Duration(minutes: 20)),
    )..heardVia = 'k10';
    final other = _station('OTHER')..heardVia = 'aprsis';
    h.stats
      ..stations = [fresh, stale, other]
      ..notifyListeners();

    h.vm.setFilter(const StationFilter(source: 'k10'));
    expect(
      h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call),
      ['FRESH', 'STALE'],
    );

    h.vm.setFilter(const StationFilter(source: 'k10', range: '10m'));
    expect(
      h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call),
      ['FRESH'],
    );

    h.vm.setFilter(const StationFilter());
    expect(
      h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call),
      ['FRESH', 'OTHER', 'STALE'],
    );
    expect(h.vm.state.stationFilter.source, 'all');
    expect(h.vm.state.stationFilter.range, 'all');
    expect(h.vm.state.stationFilter.isEmpty, isTrue);
  });

  test('time range filtering bypasses the list cache', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final now = DateTime.now();
    final edge = _station(
      'EDGE',
      lastHeard: now.subtract(const Duration(minutes: 9)),
    );
    h.stats
      ..stations = [edge]
      ..notifyListeners();
    h.vm.setFilter(const StationFilter(range: '10m'));

    final first = h.vm.stationsFor('', matchesQuery: _match);
    expect(first.map((s) => s.call), ['EDGE']);

    edge.lastHeard = now.subtract(const Duration(minutes: 20));
    final second = h.vm.stationsFor('', matchesQuery: _match);
    expect(second, isEmpty);
  });

  test('stationsFor invalidates distance cache when my fix or huangyan changes', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final south = _station('SOUTH', lat: 20.0, lng: 113.0);
    final north = _station('NORTH', lat: 40.0, lng: 113.0);
    final extra = _station('BS7H', lat: 15.0, lng: 117.7, comment: 'huangyan');
    h.stats
      ..stations = [south, north]
      ..myHasFix = true
      ..myLat = 20.1
      ..myLng = 113.0
      ..notifyListeners();
    h.vm.setSort('distance');

    expect(
      h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call),
      ['SOUTH', 'NORTH'],
    );

    h.stats
      ..myLat = 39.9
      ..notifyListeners();
    expect(
      h.vm.stationsFor('', matchesQuery: _match).map((s) => s.call),
      ['NORTH', 'SOUTH'],
    );

    expect(
      h.vm.stationsFor('', huangyan: extra, matchesQuery: _match).map((s) => s.call),
      ['NORTH', 'SOUTH', 'BS7H'],
    );
  });

  test('setActive(false) defers updates until reactivated', () {
    final h = _Harness();
    addTearDown(h.dispose);

    var notifications = 0;
    h.vm.addListener(() => notifications++);

    h.vm.setActive(false);
    h.stats.online = 42;
    h.stats.stationsVersion = 9;
    h.stats.notifyListeners();
    expect(notifications, 0);
    expect(h.vm.state.online, 0);

    h.vm.setActive(true, notify: false);
    expect(notifications, 0);
    expect(h.vm.state.online, 42);
    expect(h.vm.state.stationsVersion, 9);

    h.stats.online = 43;
    h.stats.notifyListeners();
    expect(notifications, 1);
    expect(h.vm.state.online, 43);
  });

  test('dispose stops repository and stream updates', () async {
    final h = _Harness();
    addTearDown(() {
      h.stats.dispose();
      h.detail.dispose();
      h.ticker.dispose();
    });

    expect(h.vm.state.online, 0);
    h.vm.dispose();

    h.stats.online = 8;
    h.stats.notifyListeners();
    h.stats.emitVersion(11);
    await Future<void>.delayed(Duration.zero);

    expect(h.vm.state.online, 0);
    expect(h.vm.state.stationsVersion, 0);
  });

  test('state equality compares fields and collections', () {
    final a = _station('A');
    const s1 = StationsState(
      stationsVersion: 1,
      stationSort: 'recent',
      online: 2,
      receiveCountries: ['CN'],
    );
    const s2 = StationsState(
      stationsVersion: 1,
      stationSort: 'recent',
      online: 2,
      receiveCountries: ['CN'],
    );
    final s3 = StationsState(
      stationsVersion: 1,
      stations: [a],
      stationSort: 'recent',
      online: 2,
      receiveCountries: const ['CN'],
    );
    expect(s1, s2);
    expect(s1.hashCode, s2.hashCode);
    expect(s1 == s3, isFalse);
  });
}
