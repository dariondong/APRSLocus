import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/data/sources/sqlite_track_log_dao.dart';
import 'package:aprslocus/data/sources/track_log_store.dart';
import 'package:aprslocus/model/track_log.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('SqliteTrackLogDao appends, orders, replaces, deletes, and persists',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_track_dao_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbPath = p.join(dir.path, 'tracks.db');
    final dao = SqliteTrackLogDao(
      path: dbPath,
      flushDelay: const Duration(hours: 1),
      flushBatchSize: 500,
    );
    await dao.init();
    expect(dao.available, isTrue);

    final t1 = DateTime(2026, 1, 1, 8, 0, 0);
    final t2 = DateTime(2026, 1, 1, 8, 1, 0);
    final t3 = DateTime(2026, 1, 2, 9, 0, 0);
    dao.enqueuePoint(
      '2026-01-01',
      TrackLogPoint(lat: 39.91, lng: 116.41, time: t2, speedKmh: 20, hr: 110),
    );
    dao.enqueuePoint(
      '2026-01-01',
      TrackLogPoint(
        lat: 39.90,
        lng: 116.40,
        time: t1,
        speedKmh: 10,
        course: 90,
        alt: 50,
        accuracyM: 5,
      ),
    );
    dao.enqueuePoint(
      '2026-01-02',
      TrackLogPoint(lat: 31.20, lng: 121.40, time: t3, speedKmh: 30),
    );

    await dao.flush();
    expect(await dao.dayKeys(), {'2026-01-01', '2026-01-02'});

    final day1 = await dao.loadDay('2026-01-01');
    expect(day1, isNotNull);
    expect(day1!.points.length, 2);
    expect(day1.points.first.time, t1);
    expect(day1.points.first.course, 90);
    expect(day1.points.first.alt, 50);
    expect(day1.points.first.accuracyM, 5);
    expect(day1.points.last.hr, 110);

    final all = await dao.loadAll();
    expect(all.map((d) => d.day).toList(), ['2026-01-02', '2026-01-01']);

    await dao.close();
    final reopened = SqliteTrackLogDao(path: dbPath);
    await reopened.init();
    expect((await reopened.loadAll()).length, 2);

    await reopened.replaceDay('2026-01-01', [
      TrackLogPoint(lat: 40.0, lng: 116.5, time: t1),
    ]);
    expect((await reopened.loadDay('2026-01-01'))!.points.length, 1);

    await reopened.deleteDay('2026-01-02');
    expect(await reopened.dayKeys(), {'2026-01-01'});

    await reopened.clear();
    expect(await reopened.loadAll(), isEmpty);
    await reopened.close();
  });

  test('TrackLogStore migrates legacy json, records incrementally, exports, imports, and merges',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_track_store_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final legacyFile = File(p.join(dir.path, '2025-12-31.json'));
    final legacyDay = DayTrack('2025-12-31', [
      TrackLogPoint(
        lat: 39.8,
        lng: 116.3,
        time: DateTime(2025, 12, 31, 12, 0),
        speedKmh: 15,
      ),
    ]);
    await legacyFile.writeAsString(jsonEncode(legacyDay.toJson()));

    final store = TrackLogStore.forDirectory(dir);
    await store.ensureInit();
    expect(await legacyFile.exists(), isFalse);
    expect(await store.dayKeys(), contains('2025-12-31'));

    store.record(lat: 39.900, lng: 116.400, speedKmh: 12, alt: 40);
    store.record(lat: 39.905, lng: 116.405, speedKmh: 18, alt: 45);
    await store.flush();

    final today = TrackLogStore.dayKey(DateTime.now());
    expect((await store.loadDay(today))!.points.length, 2);

    final raw = await store.exportRawDays();
    expect(raw.keys, containsAll(['2025-12-31', today]));

    await store.clearAll();
    expect(await store.loadAll(), isEmpty);

    expect(await store.importRawDays(raw), 2);
    expect((await store.loadDay(today))!.points.length, 2);

    final remoteTime = DateTime.now().add(const Duration(minutes: 5));
    final added = await store.mergeDayPoints(today, [
      TrackLogPoint(lat: 39.92, lng: 116.42, time: remoteTime, hr: 125)
          .toJson(),
    ]);
    expect(added, 1);
    expect((await store.loadDay(today))!.points.last.hr, 125);

    await store.close();
  });
}
