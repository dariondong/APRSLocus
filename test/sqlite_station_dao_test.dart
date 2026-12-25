import 'dart:io';

import 'package:aprslocus/data/repositories/station_storage_repository_impl.dart';
import 'package:aprslocus/data/sources/sqlite_station_dao.dart';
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
import 'package:aprslocus/model/parsed_position.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _MemStore implements KeyValueStore {
  final Map<String, Object> data = {};

  @override
  Future<void> ensureReady() async {}
  @override
  String? getString(String key) => data[key] as String?;
  @override
  int? getInt(String key) => data[key] as int?;
  @override
  bool? getBool(String key) => data[key] as bool?;
  @override
  double? getDouble(String key) => data[key] as double?;
  @override
  List<String>? getStringList(String key) => data[key] as List<String>?;
  @override
  Object? get(String key) => data[key];
  @override
  bool containsKey(String key) => data.containsKey(key);
  @override
  Set<String> getKeys() => data.keys.toSet();
  @override
  Future<void> setString(String key, String value) async => data[key] = value;
  @override
  Future<void> setInt(String key, int value) async => data[key] = value;
  @override
  Future<void> setBool(String key, bool value) async => data[key] = value;
  @override
  Future<void> setDouble(String key, double value) async => data[key] = value;
  @override
  Future<void> setStringList(String key, List<String> value) async =>
      data[key] = value;
  @override
  Future<void> remove(String key) async => data.remove(key);
  @override
  Future<void> clear() async => data.clear();
}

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
  _Events(this.store);

  final KeyValueStore store;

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
  Future<KeyValueStore?> openStore() async => store;
  @override
  Future<List<Station>> decodeStations(String json) async =>
      StationCoordinator.parseSavedStations(json);
  @override
  Future<String> encodeStations(List<Map<String, Object?>> rows) async =>
      StationCoordinator.encodeSavedStations(rows);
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

void main() {
  test('SqliteStationDao coalesces upserts, deletes, and persists round-trip',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_station_dao_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbPath = p.join(dir.path, 'stations.db');
    final dao = SqliteStationDao(
      path: dbPath,
      flushDelay: const Duration(hours: 1),
      flushBatchSize: 500,
    );
    await dao.init();
    expect(dao.available, isTrue);

    final t1 = DateTime.fromMillisecondsSinceEpoch(1700000000000);
    final t2 = DateTime.fromMillisecondsSinceEpoch(1700000010000);
    dao.enqueueUpsert(Station(
      call: 'BG1AAA',
      symbol: 'i',
      symbolTable: '\\',
      lat: 39.9,
      lng: 116.4,
      lastHeard: t1,
      status: St.moving,
      comment: 'old',
    ));
    dao.enqueueUpsert(Station(
      call: 'BG1AAA',
      symbol: 'i',
      symbolTable: '\\',
      lat: 40.0,
      lng: 116.5,
      lastHeard: t2,
      status: St.online,
      comment: 'new',
      favorite: true,
      manual: true,
      remote: true,
      heardVia: 'aprsis',
      path: 'WIDE1-1',
      toCall: 'APALOC',
      fmo: {'地区': '北京'},
      aprslocus: {'软件': 'APRSlocus'},
    ));
    dao.enqueueUpsert(Station(
      call: 'BG2BBB',
      symbol: '>',
      lat: 31.2,
      lng: 121.4,
      lastHeard: t1,
      status: St.stopped,
    ));
    dao.enqueueDelete('BG2BBB');
    dao.enqueueUpsert(Station(
      call: 'BG3CCC',
      symbol: '-',
      lat: 23.1,
      lng: 113.2,
      lastHeard: t1,
      status: St.offline,
    ));
    dao.enqueueDelete('BG3CCC');
    dao.enqueueUpsert(Station(
      call: 'BG3CCC',
      symbol: '-',
      lat: 23.2,
      lng: 113.3,
      lastHeard: t1,
      status: St.online,
    ));

    await dao.flush();
    final rows = await dao.loadAll();
    expect(rows.map((s) => s.call).toList(), ['BG1AAA', 'BG3CCC']);
    final first = rows.first;
    expect(first.lat, 40.0);
    expect(first.lng, 116.5);
    expect(first.symbolTable, '\\');
    expect(first.comment, 'new');
    expect(first.favorite, isTrue);
    expect(first.manual, isTrue);
    expect(first.remote, isTrue);
    expect(first.heardVia, 'aprsis');
    expect(first.path, 'WIDE1-1');
    expect(first.toCall, 'APALOC');
    expect(first.fmo, {'地区': '北京'});
    expect(first.aprslocus, {'软件': 'APRSlocus'});

    await dao.close();
    final reopened = SqliteStationDao(path: dbPath);
    await reopened.init();
    final afterReopen = await reopened.loadAll();
    expect(afterReopen.map((s) => s.call).toList(), ['BG1AAA', 'BG3CCC']);
    await reopened.replaceAll([afterReopen.last]);
    expect((await reopened.loadAll()).map((s) => s.call).toList(), ['BG3CCC']);
    await reopened.clear();
    expect(await reopened.loadAll(), isEmpty);
    await reopened.close();
  });

  test('StationCoordinator migrates legacy prefs, persists incrementally, and supports backup exchange',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_station_mig_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbPath = p.join(dir.path, 'stations.db');
    final store = _MemStore();
    final legacy = StationCoordinator.encodeSavedStations([
      StationCoordinator.stationToMap(Station(
        call: 'BG7OLD',
        symbol: 'i',
        symbolTable: '\\',
        lat: 22.5,
        lng: 114.0,
        lastHeard: DateTime.now().subtract(const Duration(days: 5)),
        status: St.online,
        comment: 'legacy',
        fmo: {'地区': '深圳'},
      )),
    ]);
    await store.setString('stations', legacy);

    final dao = SqliteStationDao(
      path: dbPath,
      flushDelay: const Duration(hours: 1),
      flushBatchSize: 500,
    );
    final storage = StationStorageRepositoryImpl(dao);
    final c = StationCoordinator(
      identity: _Identity(),
      position: _Position(),
      events: _Events(store),
      gate: _Gate(),
      acn: _Acn(),
      stationStorage: storage,
    );
    await c.loadStations(store);
    expect(store.containsKey('stations'), isFalse);
    expect(c.stations.map((s) => s.call), ['BG7OLD']);
    expect(c.stations.first.symbolTable, '\\');
    expect(c.stations.first.fmo, {'地区': '深圳'});

    c.upsertStation(
      'BG7NEW',
      ParsedPos(lat: 23.0, lng: 113.0, symbol: '>'),
    );
    c.setFavorite('BG7NEW', true);
    await c.saveStationsNow();
    expect(store.containsKey('stations'), isFalse);
    expect((await storage.loadAll()).map((s) => s.call).toSet(), {
      'BG7OLD',
      'BG7NEW',
    });

    expect(c.pruneOldStations(2), 1);
    await c.saveStationsNow();
    expect((await storage.loadAll()).map((s) => s.call).toList(), ['BG7NEW']);

    final backupJson = await c.encodeBackupStations();
    expect(backupJson, isNotNull);
    expect(store.containsKey('stations'), isFalse);

    c.clearStations();
    await storage.flush();
    expect(await storage.loadAll(), isEmpty);

    await store.setString('stations', backupJson!);
    await c.restoreStationsFromStore(store);
    expect(store.containsKey('stations'), isFalse);
    expect(c.stations.map((s) => s.call).toList(), ['BG7NEW']);
    expect((await storage.loadAll()).map((s) => s.call).toList(), ['BG7NEW']);

    await store.setString('stations', backupJson);
    final c2 = StationCoordinator(
      identity: _Identity(),
      position: _Position(),
      events: _Events(store),
      gate: _Gate(),
      acn: _Acn(),
      stationStorage: storage,
    );
    await c2.loadStations(store);
    expect(store.containsKey('stations'), isFalse);
    expect(c2.stations.map((s) => s.call).toList(), ['BG7NEW']);
    c2.close();

    c.close();
    await storage.close();
  });
}
