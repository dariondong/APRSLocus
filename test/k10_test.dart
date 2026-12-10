import 'dart:typed_data';

import 'package:aprslocus/k10.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/net/tnc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/k10_transport.dart';

void main() {
  group('K10 read-only link', () {
    test('BLE 字节 -> K10 帧 -> TNC2 报文', () async {
      final t = K10TestTransport();
      final link = K10Link(transport: t);
      final got = <String>[];
      link.onLine = got.add;

      final tnc2 = 'BG7LZQ>APRS:>K10 test';
      final ax25 = Ax25.encodeTnc2(tnc2);
      expect(ax25, isNotNull);

      final ok = await link.connect(
        const TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'K10 PRO', kind: 'ble'),
      );
      expect(ok, isTrue);
      expect(link.connected, isTrue);

      t.onBytes!(wrapK10TestFrame(ax25!));

      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
      expect(link.lastLine, tnc2);
      expect(link.rxBytes, greaterThan(0));
      expect(link.lastRxAt, isNotNull);
    });

    test('原厂 0x02E1 上报按有效长度解出 APRS 报文', () async {
      final t = K10TestTransport();
      final link = K10Link(transport: t);
      final got = <String>[];
      link.onLine = got.add;
      await link.connect(
        const TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'K10 PRO', kind: 'ble'),
      );

      const tnc2 = 'N0CALL>APRS:>K10 report';
      final ax25 = Ax25.encodeTnc2(tnc2)!;
      final payload = Uint8List(8 + 128)..fillRange(8, 8 + 128, 0xA5);
      final header = ByteData.sublistView(payload)
        ..setUint16(0, 0x02E1, Endian.little)
        ..setUint16(2, payload.length - 4, Endian.little)
        ..setUint16(4, ax25.length, Endian.little);
      payload.setRange(8, 8 + ax25.length, ax25);

      final wire = wrapK10TestFrame(payload);
      t.onBytes!(wire.sublist(0, 20));
      expect(got, isEmpty);
      t.onBytes!(wire.sublist(20));
      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
      expect(link.rxBytes, wire.length);

      final rawFrames = <List<int>>[];
      link.onRawAprsFrame = rawFrames.add;
      final clipped = Ax25.encodeUi(source: 'N0CALL', dest: 'APRS',
          info: '>${List.filled(111, 'A').join()}');
      expect(clipped.length, 128);
      header.setUint16(4, 128, Endian.little);
      payload.setRange(8, 136, clipped);
      t.onBytes!(wrapK10TestFrame(payload));
      expect(got, [tnc2]);
      expect(rawFrames, isEmpty);
      expect(link.rxFrames, 1);
      expect(link.log.any((line) => line.contains('possibly truncated')), isTrue);

      header.setUint16(4, 129, Endian.little);
      t.onBytes!(wrapK10TestFrame(payload));
      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
    });

    test('只读链路拒绝发送', () async {
      final link = K10Link(transport: K10TestTransport());
      expect(link.send('BG7LZQ>APRS:test'), 'read-only');
    });
  });
}
