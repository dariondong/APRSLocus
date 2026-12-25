import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/services/acn_port.dart';
import 'package:aprslocus/domain/services/station_event_sink.dart';
import 'package:aprslocus/domain/services/station_gate_port.dart';
import 'package:aprslocus/domain/station/indexed_station_list.dart';
import 'package:aprslocus/domain/station/packet_ring_list.dart';
import 'package:aprslocus/domain/station/station_coordinator.dart';
import 'package:aprslocus/model/acn.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/parsed_position.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';

class _Identity implements IdentityRepository {
  @override
  String myCall = 'BG7LZG-9';
  @override
  String myFullCall = 'BG7LZG-9';
  @override
  String myComment = '';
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

class _Position implements PositionRepository {
  @override
  bool myHasFix = true;
  @override
  double? myLat = 39.9;
  @override
  double? myLng = 116.4;
  @override
  double? myAlt = 0;
  @override
  double? mySpeed = 0;
  @override
  double? myCourse = 0;
}

class _Events implements StationEventSink {
  @override
  bool get isDisposed => false;
  @override
  void onChanged() {}
  @override
  void onPersist() {}
  @override
  void onLog(LogLevel level, String source, String message) {}
  @override
  void onNotifyRx() {}
  @override
  void noteSubscriptions(Packet packet) {}
  @override
  void bumpAchievement(String key, {int by = 1}) {}
  @override
  void onStationAchievement(int count) {}
  @override
  void onRefreshFilter() {}
  @override
  void trimMyTrack(int max) {}
  @override
  void saveIgnoredStations(List<String> stations) {}
  @override
  Future<KeyValueStore?> openStore() async => null;
  @override
  Future<List<Station>> decodeStations(String json) async => const [];
  @override
  Future<String> encodeStations(List<Map<String, Object?>> rows) async => '[]';
  @override
  void onHeardObserved(String line, String call, String? source) {}
  @override
  Set<String> activeHeard() => const {};
}

class _Gate implements StationGatePort {
  @override
  void gateRfToIs(String line, {required String source}) {}
  @override
  void observeInternetForGate(String line) {}
  @override
  void gateIsToRf(String line) {}
  @override
  void handleServerLine(String line,
      {required bool rf, required String source}) {}
  @override
  void observeRf(String line, String normalized,
      {required bool rf, required String source}) {}
  @override
  String? handleIncomingMessage(String src, String body,
          {required bool rf, required String source}) =>
      null;
}

class _Acn implements AcnPort {
  @override
  Future<List<AcnStation>> fetchAcnStations({
    required String account,
    required String password,
  }) async =>
      const [];
  @override
  String get acnServer => '';
  @override
  String get acnAccount => '';
  @override
  String get acnPassword => '';
  @override
  String acnErrorText(Object error) => '$error';
  @override
  void noteAcnServerLine(String line) {}
  @override
  void bumpAcnRx() {}
  @override
  void resetAcnRx() {}
}

Station _st(String call, {int secOffset = 0, bool favorite = false}) => Station(
      call: call,
      symbol: '>',
      lat: 39.9,
      lng: 116.4,
      lastHeard: DateTime(2026, 1, 1).add(Duration(seconds: secOffset)),
      favorite: favorite,
    );

Packet _pkt(String id, int secOffset) => Packet(
      'raw-$id',
      'SRC-$id',
      'APRS',
      'position',
      DateTime(2026, 1, 1).add(Duration(seconds: secOffset)),
    );

void _expectIndexParity(IndexedStationList list, List<String> probes) {
  for (final call in probes) {
    expect(
      list.indexOfCall(call),
      list.indexWhere((s) => s.call == call),
      reason: 'mismatch for $call in ${list.map((s) => s.call).toList()}',
    );
  }
}

void _expectRingParity(PacketRingList ring, List<Packet> ref) {
  expect(ring.length, ref.length);
  for (var i = 0; i < ref.length; i++) {
    expect(ring[i].raw, ref[i].raw, reason: 'mismatch at index $i');
  }
}

void main() {
  test('IndexedStationList matches indexWhere across mutations and duplicates',
      () {
    final list = IndexedStationList();
    final probes = ['A', 'B', 'C', 'D', 'E', 'F', 'MISSING'];

    list.add(_st('A'));
    list.addAll([_st('B'), _st('C'), _st('A', secOffset: 10)]);
    _expectIndexParity(list, probes);

    list[0] = _st('D');
    _expectIndexParity(list, probes);

    list[3] = _st('D', secOffset: 20);
    _expectIndexParity(list, probes);

    list[0] = _st('E');
    _expectIndexParity(list, probes);

    list.insert(1, _st('F'));
    _expectIndexParity(list, probes);

    list.insertAll(0, [_st('C', secOffset: 5), _st('B', secOffset: 5)]);
    _expectIndexParity(list, probes);

    final removedLast = list.removeLast();
    expect(removedLast.call, 'D');
    _expectIndexParity(list, probes);

    list.add(_st('B', secOffset: 99));
    final removedDup = list.removeLast();
    expect(removedDup.call, 'B');
    _expectIndexParity(list, probes);

    list.removeAt(0);
    _expectIndexParity(list, probes);

    list.removeRange(1, 3);
    _expectIndexParity(list, probes);

    list.addAll([_st('A'), _st('E'), _st('D')]);
    list.removeWhere((s) => s.call == 'E');
    _expectIndexParity(list, probes);

    list.retainWhere((s) => s.call != 'F');
    _expectIndexParity(list, probes);

    list.sort((a, b) => b.call.compareTo(a.call));
    _expectIndexParity(list, probes);

    final target = list[0];
    expect(list.remove(target), isTrue);
    _expectIndexParity(list, probes);

    list.length = 1;
    _expectIndexParity(list, probes);

    list.clear();
    expect(list.isEmpty, isTrue);
    _expectIndexParity(list, probes);
  });

  test('PacketRingList matches plain List across wrap-around operations', () {
    final ring = PacketRingList();
    final ref = <Packet>[];

    for (var i = 0; i < 40; i++) {
      final p = _pkt('pre-$i', i);
      ring.insert(0, p);
      ref.insert(0, p);
      _expectRingParity(ring, ref);
    }

    for (var i = 0; i < 10; i++) {
      final p = _pkt('end-$i', 100 + i);
      ring.add(p);
      ref.add(p);
    }
    _expectRingParity(ring, ref);

    final mid1 = _pkt('mid-low', 50);
    ring.insert(3, mid1);
    ref.insert(3, mid1);
    final mid2 = _pkt('mid-high', 60);
    ring.insert(ref.length - 4, mid2);
    ref.insert(ref.length - 4, mid2);
    _expectRingParity(ring, ref);

    final batch = [_pkt('ins-a', 70), _pkt('ins-b', 71)];
    ring.insertAll(2, batch);
    ref.insertAll(2, batch);
    _expectRingParity(ring, ref);

    expect(ring.removeLast().raw, ref.removeLast().raw);
    expect(ring.removeAt(0).raw, ref.removeAt(0).raw);
    expect(ring.removeAt(4).raw, ref.removeAt(4).raw);
    expect(ring.removeAt(ref.length - 5).raw, ref.removeAt(ref.length - 5).raw);
    _expectRingParity(ring, ref);

    ring.removeRange(0, 3);
    ref.removeRange(0, 3);
    ring.removeRange(ref.length - 3, ref.length);
    ref.removeRange(ref.length - 3, ref.length);
    ring.removeRange(5, 10);
    ref.removeRange(5, 10);
    _expectRingParity(ring, ref);

    ring.removeWhere((p) => p.raw.contains('pre-1'));
    ref.removeWhere((p) => p.raw.contains('pre-1'));
    _expectRingParity(ring, ref);

    ring.retainWhere((p) => !p.raw.contains('pre-2'));
    ref.retainWhere((p) => !p.raw.contains('pre-2'));
    _expectRingParity(ring, ref);

    ring.sort((a, b) => a.time.compareTo(b.time));
    ref.sort((a, b) => a.time.compareTo(b.time));
    _expectRingParity(ring, ref);

    ring.length = 5;
    ref.length = 5;
    _expectRingParity(ring, ref);

    ring.clear();
    ref.clear();
    _expectRingParity(ring, ref);

    final afterClear = _pkt('after', 999);
    ring.add(afterClear);
    ref.add(afterClear);
    _expectRingParity(ring, ref);
  });

  test('StationCoordinator maintains index and sorted packet ring', () {
    final c = StationCoordinator(
      identity: _Identity(),
      position: _Position(),
      events: _Events(),
      gate: _Gate(),
      acn: _Acn(),
    );
    addTearDown(c.close);

    c.addManualStation('BA1AAA');
    c.setFavorite('BG1BBB', true);
    c.upsertStation(
      'BG2CCC',
      ParsedPos(lat: 39.9, lng: 116.4, symbol: '>'),
      heardAt: DateTime.now().subtract(const Duration(days: 5)),
    );
    c.mergeAcnStations([
      AcnStation(
        call: 'BG3DDD',
        lat: 39.91,
        lng: 116.41,
        symbolTable: '/',
        symbol: '>',
        speed: 10,
        course: 90,
        alt: 50,
        comment: 'acn',
        lastSeen: DateTime.now(),
        packets: 1,
      ),
    ]);
    c.toggleFavorite('BG3DDD');
    _expectIndexParity(
      c.stations,
      ['BA1AAA', 'BG1BBB', 'BG2CCC', 'BG3DDD', 'NOPE'],
    );
    expect(c.stations[c.stations.indexOfCall('BG3DDD')].favorite, isTrue);

    expect(c.pruneOldStations(2), 1);
    expect(c.stations.indexOfCall('BG2CCC'), -1);
    _expectIndexParity(c.stations, ['BA1AAA', 'BG1BBB', 'BG2CCC', 'BG3DDD']);

    for (var i = 0; i < 60; i++) {
      c.upsertStation(
        'BG9S$i',
        ParsedPos(lat: 39.9, lng: 116.4, symbol: '>'),
        heardAt: DateTime.now().subtract(Duration(minutes: 60 - i)),
      );
    }
    c.setMaxStations(50);
    expect(c.stations.length, 50);
    for (var i = 0; i < c.stations.length; i++) {
      expect(c.stations.indexOfCall(c.stations[i].call), i);
    }

    final base = DateTime.now();
    c.packets.clear();
    c.pushPacket(Packet('t20', 'A', 'APRS', 'pos', base));
    c.pushPacket(
        Packet('t10', 'A', 'APRS', 'pos', base.subtract(const Duration(seconds: 10))));
    c.pushPacket(
        Packet('t30', 'A', 'APRS', 'pos', base.add(const Duration(seconds: 10))));
    c.pushPacket(
        Packet('t15', 'A', 'APRS', 'pos', base.subtract(const Duration(seconds: 5))));
    c.pushPacket(
        Packet('t05', 'A', 'APRS', 'pos', base.subtract(const Duration(seconds: 15))));
    expect(c.packets.map((p) => p.raw).toList(), [
      't30',
      't20',
      't15',
      't10',
      't05',
    ]);
    expect(c.rxPerMin, greaterThanOrEqualTo(5));

    c.clearStations();
    expect(c.stations.indexOfCall('BA1AAA'), -1);
    expect(c.stations.isEmpty, isTrue);
  });
}
