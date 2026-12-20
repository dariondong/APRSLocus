import 'dart:typed_data';

import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_io.dart';
import 'package:aprslocus/data/radio/tnc/tnc_stub.dart' show TncStub;
import 'package:aprslocus/domain/radio/kiss_codec.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Link extends TncStub {
  _Link(this.devices);
  final List<TncDevice> devices;
  TncDevice? active;
  int writes = 0;
  bool allowed = true;

  @override
  Future<bool> requestPermissions() async => allowed;

  @override
  Future<bool> get supported async => true;
  @override
  bool get connected => active != null;
  @override
  Future<List<TncDevice>> listDevices() async => devices;
  @override
  Future<String?> connect(TncDevice device) async {
    active = device;
    return null;
  }

  @override
  Future<void> disconnect() async {
    active = null;
  }

  @override
  void send(Uint8List bytes) {
    writes++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const old = TncDevice(id: 'A', name: 'UV-K10Pro-1234');
  const ordinary = TncDevice(id: 'B', name: 'GPS');
  late _Link spp, ble;
  late TncAutoTransport transport;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    spp = _Link([old, ordinary]);
    ble = _Link([old.copyWith(kind: 'ble')]);
    transport = TncAutoTransport(
      bluetooth: spp,
      k10Plugin: ble,
      usb: TncStub(),
    );
  });

  test('No plugin route leaves SPP bindings and framing untouched', () async {
    final plain = TncAutoTransport(bluetooth: spp, usb: TncStub());
    final gps = NmeaGpsLink(transport: plain);
    expect(await gps.connect(old), isTrue);
    expect(spp.active, same(old));
    await gps.disconnect();
    final tnc = TncLink(transport: plain);
    expect(await tnc.connect(old), isTrue);
    expect(spp.active, same(old));
    expect(tnc.supportsTx, isTrue);
    await tnc.disconnect();
  });

  test(
    'Optional BLE scan denial preserves SPP but respects Bluetooth denial',
    () async {
      ble.allowed = false;
      expect(await transport.requestPermissions(), isTrue);
      expect(await transport.connect(ordinary), isNull);
      expect(spp.active, ordinary);
      await transport.disconnect();
      spp.allowed = false;
      expect(await transport.requestPermissions(), isFalse);
    },
  );

  test('K10 GPS migrates SPP, reassembles notifications and preserves ordinary SPP', () async {
    final gps = NmeaGpsLink(transport: transport);
    final devices = await gps.scan();
    expect(devices.map((d) => d.kind), [TncDevice.k10PluginKind, 'bluetooth']);
    expect(await gps.connect(old), isTrue);
    expect(ble.active?.isBle, isTrue);
    expect(spp.active, isNull);
    const rmc =
        r'$GPRMC,123519,A,4807.038,N,01131.000,E,022.4,084.4,230394,003.1,W*6A';
    for (final byte in '$rmc\r\n'.codeUnits) {
      ble.onBytes!([byte]);
    }
    expect(gps.fixes, 1);
    await gps.disconnect();
    expect(await gps.connect(ordinary), isTrue);
    expect(spp.active, ordinary);
    expect(ble.active, isNull);
  });

  test('Plugin scan uses the BLE binding after a K8 device changes its name', () async {
    const k8 = TncDevice(id: 'C', name: 'K8-1042', kind: TncDevice.k10PluginKind);
    const pairedK8 = TncDevice(id: 'C', name: 'K8-1042');
    const ordinaryK8 = TncDevice(id: 'D', name: 'K8 GPS receiver');
    final paired = _Link([pairedK8, ordinaryK8]);
    final plugin = _Link([k8]);
    final routes = TncAutoTransport(
      bluetooth: paired,
      k10Plugin: plugin,
      usb: TncStub(),
    );

    final scanned = await routes.listDevices();
    final selected = scanned.singleWhere((device) => device.id == 'C');
    expect(selected.isBle, isTrue);
    expect(selected.isK10Plugin, isTrue);
    expect(scanned.singleWhere((device) => device.id == 'D').isBluetooth, isTrue);

    final renamed = selected.copyWith(name: 'Field tracker');
    final restored = TncDevice.fromJson(renamed.toJson())!;
    final gps = NmeaGpsLink(transport: routes);
    expect(await gps.connect(restored), isTrue);
    expect(plugin.active?.name, 'Field tracker');
    expect(paired.active, isNull);
    await gps.disconnect();

    final tnc = TncLink(transport: routes);
    tnc.config.initString = 'KISS ON';
    expect(await tnc.connect(restored), isTrue);
    expect(plugin.active?.id, 'C');
    expect(tnc.supportsTx, isFalse);
    expect(plugin.writes, 0);
    await tnc.disconnect();

    expect(await routes.connect(ordinaryK8), isNull);
    expect(paired.active, ordinaryK8);
    await routes.disconnect();
  });

  test(
    'K10 KISS RX handles split frames and blocks all initialization and TX',
    () async {
      final tnc = TncLink(transport: transport);
      tnc.config
        ..initString = 'KISS ON'
        ..pushKissParams = true;
      expect(await tnc.connect(old), isTrue);
      expect(ble.active?.isBle, isTrue);
      expect(tnc.supportsTx, isFalse);
      const line = 'N0CALL>APRS:!4903.50N/07201.75W-Test';
      final lines = <String>[];
      tnc.onLine = lines.add;
      final frame = Kiss.dataFrame(0, Ax25.encodeTnc2(line)!);
      for (final byte in frame) {
        ble.onBytes!([byte]);
      }
      expect(lines, [line]);
      expect(tnc.sendTnc2(line), 'read-only');
      expect(ble.writes, 0);
      await tnc.disconnect();
    },
  );
}
