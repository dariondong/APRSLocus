import 'dart:io';

import 'package:aprslocus/data/sources/track_log_store.dart';
import 'package:aprslocus/model/track_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TrackLogStore writes, reads, exports, imports, and merges via isolate',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_track_async_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final store = TrackLogStore.forDirectory(dir);
    await store.ensureInit();
    store.record(lat: 39.9000, lng: 116.4000, speedKmh: 10, alt: 50);
    store.record(lat: 39.9050, lng: 116.4050, speedKmh: 20, alt: 55);

    await Future.wait([store.flush(), store.flush()]);
    final today = TrackLogStore.dayKey(DateTime.now());
    final all = await store.loadAll();
    expect(all.length, 1);
    expect(all.first.day, today);
    expect(all.first.points.length, 2);

    final raw = await store.exportRawDays();
    expect(raw.keys, contains(today));

    await store.clearAll();
    expect(await store.loadAll(), isEmpty);

    expect(await store.importRawDays(raw), 1);
    final loaded = await store.loadDay(today);
    expect(loaded, isNotNull);
    expect(loaded!.points.length, 2);

    final remoteTime = DateTime.now().add(const Duration(minutes: 5));
    final added = await store.mergeDayPoints(today, [
      TrackLogPoint(lat: 39.9200, lng: 116.4200, time: remoteTime, hr: 120)
          .toJson(),
    ]);
    expect(added, 1);
    final merged = await store.loadDay(today);
    expect(merged!.points.length, 3);
    expect(merged.points.last.hr, 120);
  });

  test('TrackLogStore clearAll cancels in-flight flush without resurrecting file',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_track_clear_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final store = TrackLogStore.forDirectory(dir);
    await store.ensureInit();
    for (var i = 0; i < 200; i++) {
      store.record(
        lat: 39.9 + i * 0.001,
        lng: 116.4 + i * 0.001,
        speedKmh: 30,
      );
    }
    final flushFuture = store.flush();
    final clearFuture = store.clearAll();
    await Future.wait([flushFuture, clearFuture]);

    expect(await store.loadAll(), isEmpty);
    final leftovers = await dir.list().toList();
    expect(leftovers.where((e) => e.path.endsWith('.json')), isEmpty,
        reason: '不能留下可被重新读回的旧 JSON；SQLite 库文件本身可以保留');
  });
}
