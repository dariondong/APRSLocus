import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../lib/data/sources/sqlite_packet_dao.dart';
import '../lib/domain/device/device_sources.dart';
import '../lib/model/packet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('数据包落盘：重启后仍在、倒序、清空与回收', () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_packets');
    final path = '${dir.path}/packets.db';
    try {
      final store = SqlitePacketDao(path: path);
      await store.init();
      final baseTime = DateTime.now();
      for (var i = 0; i < 3; i++) {
        await store.insert(Packet(
          'RAW$i>APRS:!test$i',
          'RAW$i',
          'APRS',
          'position',
          baseTime.subtract(Duration(seconds: 2 - i)),
          source: i == 0 ? DeviceSources.k10History : DeviceSources.tnc,
          info: 'i=$i',
        ));
      }
      expect(await store.count(), 3);
      final recent = await store.recent(limit: 2);
      expect(recent.map((p) => p.raw).toList(), [
        'RAW2>APRS:!test2',
        'RAW1>APRS:!test1',
      ]);
      await store.close();

      final reopened = SqlitePacketDao(path: path);
      await reopened.init();
      expect(await reopened.count(), 3);
      final recovered = (await reopened.recent()).last;
      expect(recovered.source, DeviceSources.k10History);
      expect(recovered.raw, 'RAW0>APRS:!test0');
      expect(recovered.time.millisecondsSinceEpoch,
          baseTime.millisecondsSinceEpoch - 2000);
      await reopened.prune(keepDays: 99999, maxRows: 1);
      expect(await reopened.count(), 1);
      await reopened.clear();
      expect(await reopened.count(), 0);
      await reopened.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('init failure can retry and concurrent init shares opening', () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_packets');
    final path = '${dir.path}/packets.db';
    try {
      final blocker = Directory(path);
      await blocker.create(recursive: true);
      final store = SqlitePacketDao(path: path);
      await expectLater(store.init(), throwsA(anything));
      expect(store.available, isFalse);
      await blocker.delete();
      final a = store.init();
      final b = store.init();
      await Future.wait([a, b]);
      expect(store.available, isTrue);
      await store.insert(Packet(
        'RAW>APRS:!ok',
        'RAW',
        'APRS',
        'position',
        DateTime.now(),
        source: 'tnc',
        info: '',
      ));
      expect(await store.count(), 1);
      await store.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('close is idempotent, reinit works, inserts while closed are dropped',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_packets');
    final path = '${dir.path}/packets.db';
    try {
      final store = SqlitePacketDao(path: path);
      await store.insert(Packet(
        'PRE>APRS:!dropped',
        'PRE',
        'APRS',
        'position',
        DateTime.now(),
        source: 'tnc',
        info: '',
      ));
      expect(store.available, isFalse);
      await store.init();
      expect(await store.count(), 0);
      await store.insert(Packet(
        'A>APRS:!one',
        'A',
        'APRS',
        'position',
        DateTime.now(),
        source: 'tnc',
        info: '',
      ));
      await store.close();
      await store.close();
      expect(store.available, isFalse);
      await store.insert(Packet(
        'B>APRS:!two',
        'B',
        'APRS',
        'position',
        DateTime.now(),
        source: 'tnc',
        info: '',
      ));
      await store.init();
      expect(await store.count(), 1);
      await store.insert(Packet(
        'C>APRS:!three',
        'C',
        'APRS',
        'position',
        DateTime.now(),
        source: 'tnc',
        info: '',
      ));
      expect(await store.count(), 2);
      await store.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('clear waits for copied flush batch', () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_packets');
    final path = '${dir.path}/packets.db';
    try {
      final store = SqlitePacketDao(path: path);
      await store.init();
      late Future<void> inflight;
      for (var i = 0; i < 200; i++) {
        inflight = store.insert(Packet(
          'RAW$i>APRS:!test$i',
          'RAW$i',
          'APRS',
          'position',
          DateTime.now(),
          source: 'tnc',
          info: '',
        ));
      }
      final clearFuture = store.clear();
      await Future.wait([inflight, clearFuture]);
      expect(await store.count(), 0);
      await store.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
