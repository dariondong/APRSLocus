import 'dart:typed_data';

import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/repositories/device_control_repository.dart';
import 'package:aprslocus/domain/repositories/device_links_repository.dart';
import 'package:aprslocus/ui/scenes/devices/ext_gps_device_page.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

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
  Future<List<TncDevice>> listDevices() async => const [];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async {
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  void send(Uint8List bytes) {}
}

class FakeDeviceControlRepository extends ChangeNotifier
    implements DeviceControlRepository {
  final List<String> calls = [];

  @override
  Future<String?> guardDeviceConnect(String src) async {
    calls.add('guard:$src');
    return null;
  }

  @override
  void adoptDeviceLink(String src, bool up) {
    calls.add('adopt:$src:$up');
  }

  @override
  void reloadUi() {
    calls.add('reloadUi');
  }

  @override
  String? deviceBoundBy(String? deviceId) {
    calls.add('bound:$deviceId');
    return null;
  }

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    calls.add('conn:$phase');
  }

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) => true;

  @override
  bool tncPkwdwplConflict = false;
}

class FakeDeviceLinksRepository extends ChangeNotifier
    implements DeviceLinksRepository {
  FakeDeviceLinksRepository(this.nmeaGps);

  @override
  bool icomLanOn = false;

  @override
  bool audioOn = false;

  @override
  bool tncOn = false;

  @override
  bool k10On = false;

  @override
  bool pkwdwplOn = false;

  @override
  bool nmeaGpsOn = false;

  @override
  final AudioLink audio = AudioLink();

  @override
  final TncLink tnc = TncLink();

  @override
  final K10Link k10 = K10Link();

  @override
  final PkwdwplLink pkwdwpl = PkwdwplLink();

  @override
  final NmeaGpsLink nmeaGps;

  @override
  final BoxLink box = BoxLink();
}

Widget _app(DeviceControlRepository control, DeviceLinksRepository links) {
  return MultiProvider(
    providers: [
      ListenableProvider<DeviceControlRepository>.value(value: control),
      ListenableProvider<DeviceLinksRepository>.value(value: links),
    ],
    child: MaterialApp(
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      locale: const Locale('en'),
      home: const ExtGpsDevicePage(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ExtGpsDevicePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final control = FakeDeviceControlRepository();
    final link = NmeaGpsLink(transport: _FakeTransport());
    final links = FakeDeviceLinksRepository(link);
    await tester.pumpWidget(_app(control, links));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExtGpsDevicePage), findsOneWidget);
    expect(find.text('External GPS'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    control.dispose();
    links.dispose();
  });
}
