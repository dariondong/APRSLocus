import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../lib/models.dart';
import '../lib/packet_store_io.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('数据包落盘：重启后仍在、倒序、清空与回收', () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_packets');
    final path = '${dir.path}/packets.db';
    try {
      final store = SqlitePacketStore(path: path);
      await store.init();
      for (var i = 0; i < 3; i++) {
        await store.insert(Packet(
          'RAW$i>APRS:!test$i',
          'RAW$i',
          'APRS',
          'position',
          DateTime.now().subtract(Duration(seconds: 2 - i)),
          source: 'tnc',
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

      // 重开同一个文件：模拟 App 重启。
      final reopened = SqlitePacketStore(path: path);
      await reopened.init();
      expect(await reopened.count(), 3);
      await reopened.prune(keepDays: 99999, maxRows: 1);
      expect(await reopened.count(), 1);
      await reopened.clear();
      expect(await reopened.count(), 0);
      await reopened.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
