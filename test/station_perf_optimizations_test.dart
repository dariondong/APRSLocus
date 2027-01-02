import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:aprslocus/data/repositories/station_storage_repository_impl.dart';
import 'package:aprslocus/data/sources/sqlite_station_dao.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/services/acn_port.dart';
import 'package:aprslocus/domain/services/station_event_sink.dart';
import 'package:aprslocus/domain/services/station_gate_port.dart';
import 'package:aprslocus/domain/station/station_coordinator.dart';
import 'package:aprslocus/model/parsed_position.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/telemetry_point.dart';
import 'package:aprslocus/model/track_point.dart';
import 'package:aprslocus/ui/scenes/map/map_viewport.dart';
import 'package:aprslocus/ui/scenes/map/station_detail_view_model.dart';
import 'package:aprslocus/ui/scenes/map/station_marker_index.dart';
import 'package:aprslocus/utils/map_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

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
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Position implements PositionRepository {
  @override
  bool myHasFix = false;
  @override
  double? myLat;
  @override
  double? myLng;
  @override
  double? myAlt;
  @override
  double? mySpeed;
  @override
  double? myCourse;
}

class _Events implements StationEventSink {
  @override
  bool get isDisposed => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Gate implements StationGatePort {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Acn implements AcnPort {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

StationCoordinator _makeCoordinator({
  StationStorageRepositoryImpl? storage,
  int maxStations = 100,
}) {
  final c = StationCoordinator(
    identity: _Identity(),
    position: _Position(),
    events: _Events(),
    gate: _Gate(),
    acn: _Acn(),
    stationStorage: storage,
  );
  c.maxStations = maxStations;
  return c;
}

Station _station(
  String call,
  DateTime heard, {
  bool fav = false,
  bool manual = false,
}) {
  return Station(
    call: call,
    symbol: '-',
    lat: 39.9,
    lng: 116.4,
    lastHeard: heard,
    status: St.online,
    favorite: fav,
    manual: manual,
  );
}

void main() {
  test('Station in-place track and telemetry mutators update revisions and fail fast', () {
    final t0 = DateTime.utc(2026, 1, 1, 0, 0, 0);
    final s = _station('BA1AA-1', t0);
    expect(s.trackRev, 0);
    expect(s.telemetryRev, 0);

    expect(
      () => s.insertTrackAt(1, TrackPt(1, 2, t0), 5),
      throwsRangeError,
    );

    s.insertTrackAt(0, TrackPt(1, 2, t0), 3);
    expect(s.track.length, 1);
    expect(s.trackRev, 1);

    final trackRef = s.track;
    s.appendTrack(TrackPt(2, 3, t0.add(const Duration(seconds: 10))), 3);
    s.appendTrack(TrackPt(3, 4, t0.add(const Duration(seconds: 20))), 3);
    s.appendTrack(TrackPt(4, 5, t0.add(const Duration(seconds: 30))), 3);
    expect(identical(s.track, trackRef), isTrue);
    expect(s.track.length, 3);
    expect(s.track.first.lat, 2);
    expect(s.trackRev, 4);

    s.trimTrack(5);
    expect(s.trackRev, 4);
    s.trimTrack(2);
    expect(s.track.length, 2);
    expect(s.track.first.lat, 3);
    expect(s.trackRev, 5);

    s.appendTelemetry(TelemetryPt(t0, speed: 12.0), 2);
    final telRef = s.telemetry;
    s.appendTelemetry(TelemetryPt(t0, alt: 100.0), 2);
    s.appendTelemetry(TelemetryPt(t0, speed: 24.0), 2);
    expect(identical(s.telemetry, telRef), isTrue);
    expect(s.telemetry.length, 2);
    expect(s.telemetry.first.alt, 100.0);
    expect(s.telemetryRev, 3);
  });

  test('StationDetailState detects trackRev and telemetryRev changes', () {
    final s = _station('BA1BB-1', DateTime.utc(2026, 1, 1));
    final a = StationDetailState(station: s, trackRev: 1, telemetryRev: 1);
    final b = StationDetailState(station: s, trackRev: 2, telemetryRev: 1);
    final c = StationDetailState(station: s, trackRev: 1, telemetryRev: 2);
    expect(a == b, isFalse);
    expect(a == c, isFalse);
    expect(a == StationDetailState(station: s, trackRev: 1, telemetryRev: 1), isTrue);
  });

  test('StationCoordinator skips empty telemetry points and appends non-null ones', () {
    final coord = _makeCoordinator();
    final t0 = DateTime.utc(2026, 1, 1, 12, 0, 0);

    coord.upsertStation(
      'BA1CC-1',
      const ParsedPos(lat: 39.9, lng: 116.4, symbol: '-', symbolTable: '/'),
      heardAt: t0,
    );
    final s = coord.stations.first;
    expect(s.telemetry, isEmpty);
    expect(s.telemetryRev, 0);

    coord.upsertStation(
      'BA1CC-1',
      const ParsedPos(
        lat: 39.9,
        lng: 116.4,
        symbol: '-',
        symbolTable: '/',
        speed: 35.0,
      ),
      heardAt: t0.add(const Duration(seconds: 10)),
    );
    expect(s.telemetry.length, 1);
    expect(s.telemetry.first.speed, 35.0);
    expect(s.telemetryRev, 1);
  });

  test('StationCoordinator batch-evicts oldest 5% non-keepers and guards K10 history', () {
    final coord = _makeCoordinator(maxStations: 100);
    final base = DateTime.utc(2026, 1, 1, 0, 0, 0);

    for (var i = 0; i < 100; i++) {
      coord.stations.add(
        _station(
          'BG1${i.toString().padLeft(3, '0')}',
          base.add(Duration(seconds: i)),
          fav: i == 0,
          manual: i == 1,
        ),
      );
    }

    coord.upsertStation(
      'BG9OLD-1',
      const ParsedPos(lat: 39.9, lng: 116.4, symbol: '-', symbolTable: '/'),
      heardAt: base.add(const Duration(seconds: 1)),
    );
    expect(coord.stations.length, 100);
    expect(coord.stations.indexOfCall('BG9OLD-1'), -1);

    coord.upsertStation(
      'BG9NEW-1',
      const ParsedPos(lat: 39.9, lng: 116.4, symbol: '-', symbolTable: '/'),
      heardAt: base.add(const Duration(seconds: 200)),
    );
    expect(coord.stations.length, 96);
    expect(coord.stations.indexOfCall('BG1000'), isNot(-1));
    expect(coord.stations.indexOfCall('BG1001'), isNot(-1));
    for (var i = 2; i <= 6; i++) {
      expect(coord.stations.indexOfCall('BG1${i.toString().padLeft(3, '0')}'), -1);
    }
    expect(coord.stations.indexOfCall('BG1007'), isNot(-1));
    expect(coord.stations.indexOfCall('BG9NEW-1'), isNot(-1));
  });

  test('SqliteStationDao enqueueDeletes chunks >500 deletes and persists round-trip', () async {
    final dir = await Directory.systemTemp.createTemp('aprs_dao_batch_del_');
    addTearDown(() => dir.delete(recursive: true));
    final dbPath = p.join(dir.path, 'stations.db');
    final dao = SqliteStationDao(path: dbPath, flushBatchSize: 2000);
    await dao.init();

    final base = DateTime.utc(2026, 1, 1);
    final initial = [
      for (var i = 0; i < 650; i++)
        _station('BH1${i.toString().padLeft(3, '0')}', base.add(Duration(seconds: i))),
    ];
    await dao.replaceAll(initial);

    final toDelete = [
      for (var i = 0; i < 600; i++) 'BH1${i.toString().padLeft(3, '0')}',
    ];
    dao.enqueueDeletes(toDelete);
    await dao.flush();

    final remaining = await dao.loadAll();
    expect(remaining.length, 50);
    expect(remaining.any((s) => s.call == 'BH1000'), isFalse);
    expect(remaining.any((s) => s.call == 'BH1649'), isTrue);
    await dao.close();
  });

  test('StationMarkerIndex reuses projection on same mapType and recomputes on switch', () {
    final idx = StationMarkerIndex();
    final t0 = DateTime.utc(2026, 1, 1);
    final s1 = _station('BI1AA-1', t0);
    final s2 = _station('BI1BB-1', t0.add(const Duration(seconds: 5)));
    final vp = MapViewport(zoom: 12, pan: Offset.zero);
    const sz = Size(800, 600);

    idx.sync([s1, s2], MapType.gaode);
    expect(idx.hasData, isTrue);

    idx.sync([s1, s2], MapType.gaode);
    final resAmap = idx.queryViewport(
      MapTransform(viewport: vp, mapType: MapType.gaode, size: sz),
    );
    expect(resAmap.length, 2);

    idx.sync([s1, s2], MapType.osm);
    final resOsm = idx.queryViewport(
      MapTransform(viewport: vp, mapType: MapType.osm, size: sz),
    );
    expect(resOsm.length, 2);
    expect(resOsm.first.position, isNot(resAmap.first.position));
  });
}
