import 'dart:typed_data';

import 'package:aprslocus/afsk.dart';
import 'package:aprslocus/k10.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/net/tnc.dart';
import 'package:flutter_test/flutter_test.dart';

/// 最小 TNC 传输层替身：只负责把字节喂给 K10Link。
class _FakeTransport implements TncTransport {
  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  @override
  Future<bool> get supported async => true;

  @override
  Future<List<TncDevice>> listDevices() async => const [
        TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'K10 PRO', kind: 'ble'),
      ];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async {
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async {
    connected = false;
  }

  @override
  void send(Uint8List bytes) {}
}

Uint8List _wrapK10(List<int> payload) {
  final crc = Hdlc.crc16X25(payload) ^ 0xFFFF;
  return Uint8List.fromList(<int>[
    0xAB,
    0xCD,
    payload.length & 0xFF,
    (payload.length >> 8) & 0xFF,
    ...payload,
    crc & 0xFF,
    (crc >> 8) & 0xFF,
    0xDC,
    0xBA,
  ]);
}

void main() {
  group('K10 read-only link', () {
    test('BLE 字节 -> K10 帧 -> TNC2 报文', () async {
      final t = _FakeTransport();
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

      t.onBytes!(_wrapK10(ax25!));

      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
      expect(link.lastLine, tnc2);
      expect(link.rxBytes, greaterThan(0));
      expect(link.lastRxAt, isNotNull);
    });

    test('原厂 0x02E1 上报按有效长度解出 APRS 报文', () async {
      final t = _FakeTransport();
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

      final wire = _wrapK10(payload);
      t.onBytes!(wire.sublist(0, 20));
      expect(got, isEmpty);
      t.onBytes!(wire.sublist(20));
      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
      expect(link.rxBytes, wire.length);

      header.setUint16(4, 129, Endian.little);
      t.onBytes!(_wrapK10(payload));
      expect(got, [tnc2]);
      expect(link.rxFrames, 1);
    });

    test('只读链路拒绝发送', () async {
      final link = K10Link(transport: _FakeTransport());
      expect(link.send('BG7LZQ>APRS:test'), 'read-only');
    });
  });
}
