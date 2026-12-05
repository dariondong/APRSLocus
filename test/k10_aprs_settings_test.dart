import 'dart:typed_data';

import 'package:aprslocus/k10.dart';
import 'package:aprslocus/k10_aprs_cps.dart';
import 'package:aprslocus/k10_aprs_settings.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/net/tnc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/k10_transport.dart';

/// 原厂 Android CPS 的应答模拟。每条请求同时核对帧 CRC、长度、会话和 NOR 范围。
class _CpsRadio extends K10TestTransport {
  _CpsRadio({this.version = '8.01.49', this.password = false}) {
    onSend = _answer;
    data[0] = 0xFE;
    data[0x27] = 0x5A;
    data[0xF8] = 0xCC;
  }

  final String version;
  final bool password;
  final data = Uint8List(K10AprsConfig.size);
  final commands = <int>[];
  final writes = <int>[];
  final hellos = <Uint8List>[];
  int session = 0;
  bool dropWrites = false;
  bool sendBeacon = false;

  void _answer(Uint8List wire) {
    final body = Uint8List.sublistView(wire, 4, wire.length - 4);
    expect(wire, wrapK10TestFrame(body));
    final view = ByteData.sublistView(body);
    final command = view.getUint16(0, Endian.little);
    commands.add(command);
    expect(view.getUint16(2, Endian.little), body.length - 4);
    Uint8List result;
    if (command == 0x02BC) {
      expect(body.length, 28);
      session = view.getUint32(4, Endian.little);
      expect(session, isNot(0));
      hellos.add(Uint8List.fromList(body));
      result = Uint8List(56)
        ..setRange(4, 4 + version.length, version.codeUnits);
      result[20] = password ? 1 : 0;
    } else {
      expect(command, anyOf(0x02C3, 0x02C5));
      final address = view.getUint32(4, Endian.little);
      expect(address, anyOf(0x1E000, 0x1E080));
      expect(view.getUint16(8, Endian.little), 128);
      expect(view.getUint32(12, Endian.little), session);
      final offset = address - K10AprsConfig.address;
      if (command == 0x02C5) {
        expect(body.length, 144);
        expect(body[10], 1);
        writes.add(address);
        if (!dropWrites) data.setRange(offset, offset + 128, body, 16);
        result = Uint8List(8);
      } else {
        expect(body.length, 16);
        expect(body[10], 0);
        result = Uint8List(140)..setRange(12, 140, data, offset);
        ByteData.sublistView(result).setUint16(8, 128, Endian.little);
      }
      ByteData.sublistView(result).setUint32(4, address, Endian.little);
    }
    ByteData.sublistView(result)
      ..setUint16(0, command + 1, Endian.little)
      ..setUint16(2, result.length - 4, Endian.little);
    final response = wrapK10TestFrame(result);
    final packets = [
      if (sendBeacon)
        ...wrapK10TestFrame(
          Ax25.encodeTnc2('N0CALL>APRS:!2455.00N/11808.00E>')!,
        ),
      ...response,
    ];
    sendBeacon = false;
    final split = packets.length < 20 ? packets.length : 20;
    onBytes!(packets.sublist(0, split));
    if (split < packets.length) onBytes!(packets.sublist(split));
  }
}

void main() {
  group('K10 APRS configuration', () {
    test('写入两个 APRS 块并读回，CPS 应答与实时 APRS 共用 BLE', () async {
      final radio = _CpsRadio()..sendBeacon = true;
      final link = K10Link(transport: radio);
      final beacons = <String>[];
      link.onLine = beacons.add;
      await link.connect(k10TestRadio);
      expect(radio.commands, isEmpty);
      final before = await link.aprsSettings.read();
      expect(beacons, ['N0CALL>APRS:!2455.00N/11808.00E>']);
      expect(link.rxFrames, 1);
      expect(radio.writes, isEmpty);

      radio.data[0xF8] = 0x42; // 读取后由机身更改的保留字节。
      final after = await link.aprsSettings.save(before, {
        K10AprsField.format: '1',
        K10AprsField.source: '1',
        K10AprsField.altitude: '57',
        K10AprsField.latitude: '-31.205760',
        K10AprsField.longitude: '-120.817',
        K10AprsField.localCall: 'AB1CD',
        K10AprsField.path: 'wide1-1, wide2-1',
        K10AprsField.comment: '长信标备注长信标备注长信标备注',
        K10AprsField.filter: '7',
        K10AprsField.frequency1: '144.64000',
        K10AprsField.replyText: '你好',
      });
      expect(after.config.copyBytes(), radio.data);
      expect(radio.writes, [0x1E080, 0x1E000]);
      expect(radio.commands, [
        0x02BC,
        0x02C3,
        0x02C3,
        0x02BC,
        0x02C3,
        0x02C3,
        0x02C5,
        0x02C3,
        0x02C5,
        0x02C3,
      ]);
      expect(radio.data[0], 0xFE);
      expect(radio.data[0x27], 0x5A);
      expect(radio.data[0xF8], 0x42);
      expect(after.config.value(K10AprsField.latitude), '-31.205760');
      expect(after.config.value(K10AprsField.longitude), '-120.817000');
      expect(after.config.value(K10AprsField.comment), '长信标备注长信标备注长信标备注');
      expect(after.config.value(K10AprsField.path), 'WIDE1-1,WIDE2-1');
      expect(after.config.value(K10AprsField.frequency1), '144.64000');
    });

    test('多字节字段冲突和未落盘 ACK 都能被发现', () async {
      final radio = _CpsRadio();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final before = await link.aprsSettings.read();
      radio.data[0x23] = 1; // 机身修改周期高字节，App 草稿修改低字节。
      await expectLater(
        link.aprsSettings.save(before, {K10AprsField.interval: '30'}),
        throwsA(K10AprsFailure.conflict),
      );
      expect(radio.writes, isEmpty);
      radio.dropWrites = true;
      await expectLater(
        link.aprsSettings.save(before, {K10AprsField.format: '1'}),
        throwsA(K10AprsFailure.uncertain),
      );
      expect(radio.writes, [0x1E000]);
      expect(radio.data[0x24], 0);
    });

    test('手机度分坐标只随明确同步动作发送', () async {
      final radio = _CpsRadio()..data[5] = 2;
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final before = await link.aprsSettings.read();
      await link.aprsSettings.syncPosition(
        before,
        K10AprsPhoneFix(-31.20576, -120.817, 38),
      );
      expect(radio.hellos.map((hello) => hello[12]), [0, 0, 1]);
      final fix = ByteData.sublistView(radio.hellos.last);
      expect(fix.getUint8(13), 'S'.codeUnitAt(0));
      expect(fix.getUint8(14), 'W'.codeUnitAt(0));
      expect(fix.getUint32(16, Endian.little), 31123456);
      expect(fix.getUint32(20, Endian.little), 120490200);
      expect(fix.getUint32(24, Endian.little), 38);
      expect(radio.writes, isEmpty);
    });

    test('英文只读、受保护拒绝读取、切换电台后拒绝写入旧草稿', () async {
      final english = _CpsRadio(version: '8.02.16');
      final englishLink = K10Link(transport: english);
      await englishLink.connect(k10TestRadio);
      final readOnly = await englishLink.aprsSettings.read();
      expect(readOnly.writable, isFalse);
      await expectLater(
        englishLink.aprsSettings.save(readOnly, {K10AprsField.source: '2'}),
        throwsA(K10AprsFailure.unsupported),
      );
      expect(english.writes, isEmpty);

      final protected = _CpsRadio(password: true);
      final protectedLink = K10Link(transport: protected);
      await protectedLink.connect(k10TestRadio);
      await expectLater(
        protectedLink.aprsSettings.read(),
        throwsA(K10AprsFailure.protected),
      );
      expect(protected.commands, [0x02BC]);

      final radio = _CpsRadio();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final first = await link.aprsSettings.read();
      const other = TncDevice(id: 'AA:BB:CC:DD:EE:11', kind: 'ble');
      link.bind(other);
      expect(link.device, k10TestRadio);
      await link.disconnect();
      await link.connect(other);
      await expectLater(
        link.aprsSettings.save(first, {K10AprsField.source: '2'}),
        throwsA(K10AprsFailure.conflict),
      );
      expect(radio.writes, isEmpty);
    });

    test('字段校验拒绝非法地址、字符、坐标及预设频率', () {
      final raw = K10AprsConfig(Uint8List(256));
      for (final edit in {
        K10AprsField.path: 'WIDE1-16',
        K10AprsField.replyText: '😊',
        K10AprsField.latitude: '91',
        K10AprsField.frequency1: '88.50000',
        K10AprsField.localCall: 'TEST-1',
      }.entries) {
        expect(
          () => raw.edit({edit.key: edit.value}),
          throwsA(
            isA<K10AprsInputError>().having(
              (error) => error.field,
              'field',
              edit.key,
            ),
          ),
        );
      }
    });
  });
}
