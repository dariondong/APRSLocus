import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/services/acn_port.dart';
import 'package:aprslocus/domain/services/station_event_sink.dart';
import 'package:aprslocus/domain/services/station_gate_port.dart';
import 'package:aprslocus/domain/station/station_coordinator.dart';
import 'package:aprslocus/model/acn.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeIdentity implements IdentityRepository {
  @override
  String myCall = 'BG7LZG-9';

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String myComment = 'test';

  @override
  String beaconSymbolNow = '>';

  @override
  String mySymbol = '>';

  @override
  String mySsid = '';

  @override
  void applyCallsign(String call, String ssid) {
    myCall = call;
    mySsid = ssid;
  }

  @override
  void applySymbol(String symbol) {
    mySymbol = symbol;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePosition implements PositionRepository {
  @override
  bool myHasFix = true;

  @override
  double? myLat = 39.9;

  @override
  double? myLng = 116.4;

  @override
  double? myAlt = 50;

  @override
  double? mySpeed = 0;

  @override
  double? myCourse = 0;
}

class _FakeEvents implements StationEventSink {
  int changed = 0;
  int persisted = 0;
  int notifyRx = 0;
  int refreshed = 0;
  int trimmedMax = -1;
  bool disposed = false;
  final List<String> logs = [];
  final List<Packet> subscribed = [];
  final List<String> achievements = [];
  final List<int> stationAchievements = [];
  final List<List<String>> savedIgnored = [];
  final List<({String line, String call, String? source})> heard = [];
  Set<String> active = {};

  @override
  void onChanged() => changed++;

  @override
  void onPersist() => persisted++;

  @override
  void onLog(LogLevel level, String source, String message) {
    logs.add('$source|$message');
  }

  @override
  void onNotifyRx() => notifyRx++;

  @override
  void noteSubscriptions(Packet packet) => subscribed.add(packet);

  @override
  void bumpAchievement(String key, {int by = 1}) =>
      achievements.add(by == 1 ? key : '$key:$by');

  @override
  void onStationAchievement(int count) => stationAchievements.add(count);

  @override
  void onRefreshFilter() => refreshed++;

  @override
  void trimMyTrack(int max) => trimmedMax = max;

  @override
  void saveIgnoredStations(List<String> stations) =>
      savedIgnored.add([...stations]);

  @override
  Future<KeyValueStore?> openStore() async => null;

  @override
  Future<List<Station>> decodeStations(String json) async =>
      StationCoordinator.parseSavedStations(json);

  @override
  Future<String> encodeStations(List<Map<String, Object?>> rows) async =>
      StationCoordinator.encodeSavedStations(rows);

  @override
  bool get isDisposed => disposed;

  @override
  void onHeardObserved(String line, String call, String? source) =>
      heard.add((line: line, call: call, source: source));

  @override
  Set<String> activeHeard() => active;
}

class _FakeGate implements StationGatePort {
  final List<String> rfToIs = [];
  final List<String> internetObserved = [];
  final List<String> isToRf = [];
  final List<String> serverLines = [];
  final List<String> observedRf = [];
  final List<String> messages = [];

  @override
  void gateRfToIs(String line, {required String source}) =>
      rfToIs.add('$source|$line');

  @override
  void observeInternetForGate(String line) => internetObserved.add(line);

  @override
  void gateIsToRf(String line) => isToRf.add(line);

  @override
  void handleServerLine(
    String line, {
    required bool rf,
    required String source,
  }) =>
      serverLines.add('$rf|$source|$line');

  @override
  void observeRf(
    String line,
    String normalized, {
    required bool rf,
    required String source,
  }) =>
      observedRf.add('$rf|$source|$line|$normalized');

  @override
  String? handleIncomingMessage(
    String src,
    String body, {
    required bool rf,
    required String source,
  }) {
    messages.add('$src|$body');
    return null;
  }
}

class _FakeAcn implements AcnPort {
  String server = '';
  String account = '';
  String password = '';
  List<AcnStation> rows = [];
  int bumped = 0;
  final List<String> serverLines = [];

  @override
  Future<List<AcnStation>> fetchAcnStations({
    required String account,
    required String password,
  }) async =>
      rows;

  @override
  String get acnServer => server;

  @override
  String get acnAccount => account;

  @override
  String get acnPassword => password;

  @override
  String acnErrorText(Object error) => 'err:$error';

  @override
  void noteAcnServerLine(String line) => serverLines.add(line);

  @override
  void bumpAcnRx() => bumped++;

  @override
  void resetAcnRx() => bumped = 0;
}

StationCoordinator _coordinator({
  _FakeIdentity? identity,
  _FakePosition? position,
  _FakeEvents? events,
  _FakeGate? gate,
  _FakeAcn? acn,
}) {
  return StationCoordinator(
    identity: identity ?? _FakeIdentity(),
    position: position ?? _FakePosition(),
    events: events ?? _FakeEvents(),
    gate: gate ?? _FakeGate(),
    acn: acn ?? _FakeAcn(),
  );
}

void main() {
  test('position packet creates station and emits packet events', () {
    final events = _FakeEvents();
    final gate = _FakeGate();
    final c = _coordinator(events: events, gate: gate);

    c.onAprsLine('BG7LZG-9>APRS:!3904.25N/11624.44E>hello', rf: true);

    expect(c.stations.length, 1);
    final station = c.stations.first;
    expect(station.call, 'BG7LZG-9');
    expect(station.lat, closeTo(39.0708, 0.001));
    expect(station.lng, closeTo(116.4073, 0.001));
    expect(c.packets.length, 1);
    expect(events.subscribed.length, 1);
    expect(events.achievements, contains('worldListener'));
    expect(events.heard.length, 1);
    expect(events.heard.first.call, 'BG7LZG-9');
    expect(events.notifyRx, greaterThan(0));
    expect(gate.rfToIs.length, 1);
    c.close();
  });

  test('toggleFavorite flips station favorite and notifies', () {
    final events = _FakeEvents();
    final c = _coordinator(events: events);

    c.onAprsLine('BG7LZG-9>APRS:!3904.25N/11624.44E>hello', rf: false);
    expect(c.stations.first.favorite, isFalse);

    c.toggleFavorite('BG7LZG-9');

    expect(c.stations.first.favorite, isTrue);
    expect(events.changed, greaterThan(0));
    c.close();
  });

  test('pruneOldStations keeps favorite, manual and own station', () {
    final identity = _FakeIdentity()..myFullCall = 'BG7LZG-9';
    final events = _FakeEvents();
    final c = _coordinator(identity: identity, events: events);
    final old = DateTime.now().subtract(const Duration(days: 10));
    c.stations.addAll([
      Station(
        call: 'BG7LZG-9',
        symbol: '>',
        lat: 0,
        lng: 0,
        lastHeard: old,
        status: St.offline,
      ),
      Station(
        call: 'KEEP-1',
        symbol: '>',
        lat: 0,
        lng: 0,
        lastHeard: old,
        status: St.offline,
        favorite: true,
      ),
      Station(
        call: 'OLD-1',
        symbol: '>',
        lat: 0,
        lng: 0,
        lastHeard: old,
        status: St.offline,
      ),
      Station(
        call: 'NEW-1',
        symbol: '>',
        lat: 0,
        lng: 0,
        lastHeard: DateTime.now(),
        status: St.online,
      ),
    ]);

    expect(c.prunableStationCountFor(7), 1);
    expect(c.pruneOldStations(7), 1);
    expect(c.stations.map((s) => s.call).toList(),
        ['BG7LZG-9', 'KEEP-1', 'NEW-1']);
    expect(events.changed, greaterThan(0));
    c.close();
  });

  test('server and acn lines route through gate and acn ports', () {
    final gate = _FakeGate();
    final acn = _FakeAcn();
    final c = _coordinator(gate: gate, acn: acn);

    c.onAprsLine('# aprsc 2.1.10', rf: false, source: 'aprsis');
    expect(gate.serverLines.length, 1);

    c.onAprsLine('# logresp BG7LZG-9 verified', rf: false, fromAcn: true);
    expect(acn.serverLines.length, 1);

    c.onAprsLine('BG7LZG-9>APRS:>hello', rf: false, fromAcn: true);
    expect(acn.bumped, 1);

    c.clearPackets();
    expect(acn.bumped, 0);
    c.close();
  });

  test('myStation uses identity and position repositories', () {
    final identity = _FakeIdentity()
      ..myCall = 'BG7LZG-9'
      ..myComment = 'hi'
      ..beaconSymbolNow = '>';
    final position = _FakePosition()
      ..myHasFix = true
      ..myLat = 39.9
      ..myLng = 116.4
      ..myAlt = 50
      ..mySpeed = 12
      ..myCourse = 45;
    final c = _coordinator(identity: identity, position: position);

    final me = c.myStation;
    expect(me, isNotNull);
    expect(me!.call, 'BG7LZG-9');
    expect(me.comment, 'hi');
    expect(me.alt, 50);
    expect(me.speed, 12);
    expect(me.course, 45);
    c.close();
  });
}
