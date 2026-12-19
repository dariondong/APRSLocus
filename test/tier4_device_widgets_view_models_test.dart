import 'dart:typed_data';

import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/k10/k10_aprs_cps.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/platform/link_diag.dart';
import 'package:aprslocus/data/radio/audio/audio_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/device/k10_rf_blocker.dart';
import 'package:aprslocus/domain/device/k10_work_mode.dart';
import 'package:aprslocus/domain/repositories/health_repository.dart';
import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:aprslocus/domain/repositories/link_test_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/diag.dart';
import 'package:aprslocus/ui/widgets/device_quick_chip.dart';
import 'package:aprslocus/ui/widgets/device_quick_chip_view_model.dart';
import 'package:aprslocus/ui/widgets/hr_card.dart';
import 'package:aprslocus/ui/widgets/hr_card_view_model.dart';
import 'package:aprslocus/ui/widgets/k10_tx_card.dart';
import 'package:aprslocus/ui/widgets/k10_tx_view_model.dart';
import 'package:aprslocus/ui/widgets/link_test_card.dart';
import 'package:aprslocus/ui/widgets/link_test_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/k10_transport.dart';

class _CpsRadioTransport implements TncTransport {
  final Uint8List data = Uint8List(256)
    ..[0] = 0xFE
    ..[0x27] = 0x5A
    ..[0x0C] = 0x2C
    ..[0x0D] = 0x01;
  final List<int> commands = <int>[];
  final List<int> writes = <int>[];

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
  Future<List<TncDevice>> listDevices() async => const <TncDevice>[];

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
  void send(Uint8List bytes) {
    final body = Uint8List.sublistView(bytes, 4, bytes.length - 4);
    final bd = ByteData.sublistView(body);
    final cmd = bd.getUint16(0, Endian.little);
    commands.add(cmd);
    if (cmd == 0x05DD) {
      onTxAck?.call(bytes.length);
      return;
    }
    Uint8List result;
    if (cmd == 0x02BC) {
      const ver = '8.01.49';
      result = Uint8List(56)..setRange(4, 4 + ver.length, ver.codeUnits);
    } else if (cmd == 0x02DD) {
      result = Uint8List(8);
    } else {
      final address = bd.getUint32(4, Endian.little);
      final count = bd.getUint16(8, Endian.little);
      final (target, offset) = switch (address) {
        0x1E000 => (data, 0),
        0x1E080 => (data, 128),
        _ => (Uint8List(128), 0),
      };
      if (cmd == 0x02C5) {
        if (!writes.contains(address)) writes.add(address);
        target.setRange(offset, offset + count, body, 16);
        result = Uint8List(8);
      } else {
        result = Uint8List(12 + count)..setRange(12, 12 + count, target, offset);
        ByteData.sublistView(result).setUint16(8, count, Endian.little);
      }
      ByteData.sublistView(result).setUint32(4, address, Endian.little);
    }
    ByteData.sublistView(result)
      ..setUint16(0, cmd + 1, Endian.little)
      ..setUint16(2, result.length - 4, Endian.little);
    onBytes?.call(wrapK10TestFrame(result));
  }
}

class _TestAudioTransport extends AudioTransport {
  @override
  Future<bool> get supported async => true;

  @override
  bool get realtime => true;

  @override
  String get backendName => 'test-audio';

  @override
  bool get capturing => false;

  @override
  bool get playing => false;

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> startCapture({required int sampleRate}) async => null;

  @override
  Future<void> stopCapture() async {}

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async =>
      null;

  @override
  Future<void> stopPlayback() async {}

  @override
  Future<void> dispose() async {}
}

class _TestK10TxRepository extends ChangeNotifier implements K10TxRepository {
  _TestK10TxRepository(this.k10);

  @override
  final K10Link k10;

  @override
  K10WorkMode k10WorkMode = K10WorkMode.radio;

  @override
  String k10Mode = 'kiss';

  @override
  bool k10AutoFollow = false;

  @override
  bool k10AutoFeed = false;

  @override
  int k10AutoIntervalSec = 120;

  @override
  bool k10ForwardArmed = false;

  @override
  bool k10ScheduledByApp = false;

  @override
  bool canK10Transmit = true;

  @override
  bool usingRf = false;

  @override
  bool rfBeaconEnabled = false;

  @override
  bool beaconEnabled = true;

  @override
  int beaconAmbiguity = 0;

  @override
  bool myPositionReportable = true;

  @override
  double? myLat = 39.9;

  @override
  double? myLng = 116.4;

  @override
  double? myAlt = 50.0;

  @override
  bool igateActive = false;

  @override
  bool k10GlobalTxReady = true;

  @override
  int pendingK10AckCount = 0;

  @override
  int pendingK10TxCount = 0;

  @override
  List<K10RfBlocker> k10RfBlockers = const <K10RfBlocker>[];

  bool consentResult = true;
  bool invokeConsentCallback = false;
  bool applyResult = true;
  List<String> presetBlockers = const <String>[];
  final List<(String, String)> txNotes = <(String, String)>[];

  void publish() => notifyListeners();

  @override
  void setK10AutoFollow(bool v) {
    k10AutoFollow = v;
    notifyListeners();
  }

  @override
  void setK10AutoFeed(bool v) {
    k10AutoFeed = v;
    notifyListeners();
  }

  @override
  void setK10AutoIntervalSec(int v) {
    k10AutoIntervalSec = v;
    notifyListeners();
  }

  @override
  void setK10Mode(String m) {
    k10Mode = m;
    notifyListeners();
  }

  @override
  List<String> k10PresetBlockers(K10WorkMode m) => presetBlockers;

  @override
  bool applyK10WorkMode(K10WorkMode m) {
    if (!applyResult) return false;
    k10WorkMode = m;
    notifyListeners();
    return true;
  }

  @override
  void armK10Forwarding(bool v) {
    k10ForwardArmed = v;
    notifyListeners();
  }

  @override
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {
    txNotes.add((tnc2, kind));
  }

  @override
  bool ensureRfConsent([VoidCallback? then]) {
    if (!consentResult) return false;
    if (invokeConsentCallback) {
      then?.call();
    }
    return true;
  }

  @override
  void reloadUi() {
    notifyListeners();
  }
}

class _TestHealthRepository extends FakeHealthRepository
    implements HealthRepository {
  @override
  bool beaconIncludeHr = false;

  @override
  String bleHrId = 'HR-1';

  @override
  String bleHrName = 'Polar';

  @override
  int hrAlarmHigh = 180;

  @override
  int hrAlarmLow = 45;

  @override
  bool hrAlarmEnabled = false;

  @override
  String emergencyTel = '';

  @override
  bool crashDetectEnabled = false;

  @override
  String crashSensitivity = 'medium';

  @override
  bool hasCrashSensor = false;

  @override
  bool impactPending = false;

  @override
  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    notifyListeners();
  }

  @override
  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    notifyListeners();
  }

  @override
  void setBeaconIncludeHr(bool v) {
    beaconIncludeHr = v;
    notifyListeners();
  }

  @override
  void setHrAlarmEnabled(bool v) {}

  @override
  void setHrAlarmThresholds({int? high, int? low}) {}

  @override
  void setEmergencyTel(String v) {}

  @override
  void setCrashDetectEnabled(bool v) {}

  @override
  void setCrashSensitivity(String v) {}
}

class _TestLinkTestRepository extends ChangeNotifier
    implements LinkTestRepository {
  _TestLinkTestRepository(this.audio, this.tnc);

  final AudioLink audio;

  final TncLink tnc;

  @override
  int get audioSampleRate => audio.config.afsk.sampleRate;

  @override
  Future<bool> tncSupported() => tnc.supported();

  @override
  Future<DiagItem> checkAudioPlatform(AppLocalizations l) =>
      LinkDiag.audioPlatform(l, audio);

  @override
  Future<DiagItem> checkAudioPermission(AppLocalizations l) =>
      LinkDiag.audioPermission(l, audio);

  @override
  Future<DiagItem> checkAudioCapture(AppLocalizations l) =>
      LinkDiag.audioCapture(l, audio);

  @override
  Future<DiagItem> checkAudioSpeaker(AppLocalizations l) =>
      LinkDiag.audioSpeaker(l, audio);

  bool isConnected = true;
  int sendCount = 0;
  String? sendError;

  @override
  bool get connected => isConnected;

  @override
  String? sendTestFrame() {
    sendCount++;
    return sendError;
  }

  void setConnected(bool value) {
    isConnected = value;
    notifyListeners();
  }
}

class _TestDeviceLinksRepository extends FakeDeviceLinksRepository {
  _TestDeviceLinksRepository({TncTransport? tncTransport, TncTransport? k10Transport})
      : _tnc = TncLink(transport: tncTransport),
        _k10 = K10Link(transport: k10Transport);

  final TncLink _tnc;
  final K10Link _k10;

  @override
  TncLink get tnc => _tnc;

  @override
  K10Link get k10 => _k10;

  void publish() => notifyListeners();
}

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('K10TxViewModel reads snapshot, configures auto beacon, transmits and feeds position',
      () async {
    final transport = _CpsRadioTransport();
    final link = K10Link(transport: transport);
    await link.connect(const TncDevice(id: 'K10', name: 'K10', kind: 'spp'));
    final repo = _TestK10TxRepository(link);
    final vm = K10TxViewModel(repo: repo);

    expect(vm.state.connected, isTrue);
    await vm.read();
    expect(vm.state.hasSnapshot, isTrue);
    expect(vm.state.supportsTx, isTrue);

    vm.setAutoFollow(true);
    expect(repo.k10AutoFollow, isTrue);
    vm.setAutoIntervalSec(180);
    expect(repo.k10AutoIntervalSec, 180);

    repo.usingRf = true;
    repo.publish();
    expect(
      vm.setAutoBeacon(true),
      K10AutoBeaconOutcome.followUseIndependent,
    );

    repo.usingRf = false;
    repo.consentResult = false;
    repo.publish();
    expect(vm.setAutoBeacon(true), K10AutoBeaconOutcome.awaitingConsent);

    repo.consentResult = true;
    final armedOutcome = vm.setAutoBeacon(true);
    expect(
      armedOutcome,
      anyOf(K10AutoBeaconOutcome.armed, K10AutoBeaconOutcome.nativeTimer),
    );
    expect(vm.setAutoBeacon(false), K10AutoBeaconOutcome.stopped);

    final txRes = await vm.requestTransmit(
      snapshotToken: vm.snapshotToken,
      bytes: List<int>.filled(20, 0x41),
      preview: 'TEST>APRS:hello',
      priority: K10TxPriority.manual,
      isMessage: true,
    );
    expect(txRes.outcome, K10TxTransmitOutcome.accepted);
    expect(repo.txNotes, <Object>[('TEST>APRS:hello', 'message')]);

    final feedRes = await vm.feedPosition();
    expect(feedRes.outcome, K10TxFeedOutcome.synced);

    vm.dispose();
    repo.k10AutoIntervalSec = 300;
    repo.publish();
    expect(vm.state.k10AutoIntervalSec, 180);
    link.dispose();
  });

  test('K10InteropViewModel syncs mode, blockers, presets, and forwarding',
      () async {
    final transport = _CpsRadioTransport();
    final link = K10Link(transport: transport);
    await link.connect(const TncDevice(id: 'K10', name: 'K10', kind: 'spp'));
    final repo = _TestK10TxRepository(link);
    final vm = K10InteropViewModel(repo: repo);

    expect(vm.state.effectiveMode, K10WorkMode.radio);
    vm.selectMode(K10WorkMode.receiveGate);
    expect(vm.state.effectiveMode, K10WorkMode.receiveGate);

    final err = await vm.readForPreset();
    expect(err, isNull);
    expect(vm.state.hasSnapshot, isTrue);

    repo.applyResult = false;
    expect(vm.applyWorkMode(K10WorkMode.bluetoothTnc), isFalse);
    repo.applyResult = true;
    expect(vm.applyWorkMode(K10WorkMode.bluetoothTnc), isTrue);
    expect(repo.k10WorkMode, K10WorkMode.bluetoothTnc);

    vm.setK10Mode('aprs');
    expect(repo.k10Mode, 'aprs');
    vm.setK10AutoFeed(true);
    expect(repo.k10AutoFeed, isTrue);
    vm.armK10Forwarding(true);
    expect(repo.k10ForwardArmed, isTrue);

    vm.dispose();
    repo.k10Mode = 'off';
    repo.publish();
    expect(vm.state.k10Mode, 'aprs');
    link.dispose();
  });

  test('HrSettingsViewModel tracks repository updates and delegates mutations',
      () async {
    final repo = _TestHealthRepository();
    final vm = HrSettingsViewModel(health: repo);

    expect(vm.state.beaconIncludeHr, isFalse);
    expect(vm.state.bleHrId, 'HR-1');
    expect(vm.state.bleHrName, 'Polar');

    vm.setBeaconIncludeHr(true);
    expect(repo.beaconIncludeHr, isTrue);
    expect(vm.state.beaconIncludeHr, isTrue);

    repo.garminOn = true;
    repo.myHr = 128;
    repo.publish();
    expect(vm.state.garminOn, isTrue);
    expect(vm.state.myHr, 128);

    vm.stopScan();
    vm.disconnect();
    vm.clearDevice();
    expect(repo.bleHrId, isEmpty);
    expect(vm.state.bleHrId, isEmpty);

    vm.dispose();
    repo.setBeaconIncludeHr(false);
    expect(vm.state.beaconIncludeHr, isTrue);
  });

  test('LinkTestViewModel tracks connectivity, runs diagnostics, and sends test frame',
      () async {
    final audio = AudioLink(transport: _TestAudioTransport());
    final tnc = TncLink();
    final repo = _TestLinkTestRepository(audio, tnc);
    final vm = LinkTestViewModel(repo: repo, source: LinkTestSource.tnc);

    expect(vm.state.connected, isTrue);
    expect(vm.sendTestFrame(), isNull);
    expect(repo.sendCount, 1);

    repo.setConnected(false);
    expect(vm.state.connected, isFalse);

    final expected = DiagResult(
      <DiagItem>[
        DiagItem('TNC', 'ok', ok: true),
      ],
    );
    await vm.runDiagnostics(
      ({
        required int sampleRate,
        required Future<DiagItem> Function(AppLocalizations l) checkAudioPlatform,
        required Future<DiagItem> Function(AppLocalizations l) checkAudioPermission,
        required Future<DiagItem> Function(AppLocalizations l) checkAudioCapture,
        required Future<DiagItem> Function(AppLocalizations l) checkAudioSpeaker,
        required Future<bool> tncSupported,
      }) async {
        expect(sampleRate, repo.audio.config.afsk.sampleRate);
        return expected;
      },
    );
    expect(vm.state.running, isFalse);
    expect(vm.state.result, expected);

    vm.dispose();
    repo.setConnected(true);
    expect(vm.state.connected, isFalse);
    audio.dispose();
    tnc.dispose();
  });

  test('DeviceQuickChipViewModel emits active quick chips on repository changes',
      () async {
    final tncTransport = _CpsRadioTransport();
    final k10Transport = _CpsRadioTransport();
    final links = _TestDeviceLinksRepository(
      tncTransport: tncTransport,
      k10Transport: k10Transport,
    );
    await links.tnc.connect(const TncDevice(id: 'T1', name: 'Mobilinkd', kind: 'spp'));
    await links.k10.connect(const TncDevice(id: 'K1', name: 'K10', kind: 'spp'));
    final vm = DeviceQuickChipViewModel(links: links);

    expect(vm.state.items, isEmpty);

    links.tncOn = true;
    links.k10On = true;
    links.box.config.enabled = true;
    links.box.connected = true;
    links.box.device = const TncDevice(id: 'B1', name: 'APRSBox', kind: 'ble');
    links.publish();

    expect(
      vm.state.items.map((e) => e.kind),
      containsAll(<DeviceQuickChipKind>[
        DeviceQuickChipKind.tnc,
        DeviceQuickChipKind.k10,
        DeviceQuickChipKind.box,
      ]),
    );

    vm.dispose();
    links.tncOn = false;
    links.publish();
    expect(vm.state.items.length, 3);
    links.tnc.dispose();
    links.audio.dispose();
    links.k10.dispose();
    links.pkwdwpl.dispose();
    links.nmeaGps.dispose();
    links.box.dispose();
  });

  testWidgets('Widgets accept injected viewModels cleanly', (tester) async {
    final transport = _CpsRadioTransport();
    final k10 = K10Link(transport: transport);
    final k10Repo = _TestK10TxRepository(k10);
    final k10TxVm = K10TxViewModel(repo: k10Repo);
    final k10InteropVm = K10InteropViewModel(repo: k10Repo);

    final healthRepo = _TestHealthRepository();
    final hrVm = HrSettingsViewModel(health: healthRepo);

    final audio = AudioLink(transport: _TestAudioTransport());
    final tnc = TncLink();
    final linkRepo = _TestLinkTestRepository(audio, tnc);
    final linkVm = LinkTestViewModel(repo: linkRepo, source: LinkTestSource.tnc);

    final links = _TestDeviceLinksRepository(
      tncTransport: _CpsRadioTransport(),
    )..tncOn = true;
    await links.tnc.connect(const TncDevice(id: 'T1', name: 'Mobilinkd', kind: 'spp'));
    final chipVm = DeviceQuickChipViewModel(links: links);

    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            K10TxCard(viewModel: k10TxVm),
            K10InteropCard(viewModel: k10InteropVm),
            HrSettingsCard(viewModel: hrVm),
            LinkTestCard(source: LinkTestSource.tnc, viewModel: linkVm),
            Builder(
              builder: (context) => SizedBox(
                width: 300,
                child: Column(
                  children: deviceQuickChips(context, viewModel: chipVm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(K10TxCard), findsOneWidget);
    expect(find.byType(K10InteropCard), findsOneWidget);
    expect(find.byType(HrSettingsCard), findsOneWidget);
    expect(find.byType(LinkTestCard), findsOneWidget);
    expect(find.textContaining('TNC'), findsWidgets);

    k10TxVm.dispose();
    k10InteropVm.dispose();
    hrVm.dispose();
    linkVm.dispose();
    chipVm.dispose();
    k10.dispose();
    audio.dispose();
    tnc.dispose();
    links.tnc.dispose();
    links.audio.dispose();
    links.k10.dispose();
    links.pkwdwpl.dispose();
    links.nmeaGps.dispose();
    links.box.dispose();
  });
}
