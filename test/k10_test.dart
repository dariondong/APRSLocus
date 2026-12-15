import 'dart:typed_data';

import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/model/device/k10_config.dart';

import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_io.dart' show TncAutoTransport;
import 'package:flutter_test/flutter_test.dart';

import 'support/k10_transport.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';

void main() {
  test('蓝牙断开后切换 USB，旧蓝牙回调不进入 USB 会话', () async {
    final ble = K10TestTransport();
    final usb = K10TestTransport();
    final transport = TncAutoTransport(ble: ble, usb: usb);
    final bytes = <List<int>>[];
    final completions = <int>[];
    var closes = 0;
    transport.onBytes = bytes.add;
    transport.onTxAck = completions.add;
    transport.onClosed = () => closes++;
    expect(await transport.connect(k10TestRadio), isNull);
    ble.connected = false;
    ble.onClosed!();
    expect(closes, 1);
    expect(await transport.connect(const TncDevice(id: 'fixture', kind: 'usb')), isNull);
    ble.onBytes!([1]);
    ble.onTxAck!(12);
    ble.onClosed!();
    usb.onBytes!([2]);
    usb.onTxAck!(24);
    expect(bytes, [[2]]);
    expect(completions, [24]);
    expect(closes, 1);
    expect(transport.connected, isTrue);
    await transport.disconnect();
  });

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
