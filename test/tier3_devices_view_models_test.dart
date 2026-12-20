import 'dart:typed_data';

import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/platform/link_diag.dart';
import 'package:aprslocus/data/radio/audio/audio_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/radio/tnc_framing.dart';
import 'package:aprslocus/domain/repositories/audio_device_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/k10_aprs_settings_repository.dart';
import 'package:aprslocus/domain/repositories/link_test_repository.dart';
import 'package:aprslocus/domain/repositories/tnc_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/device/k10_aprs_config.dart';
import 'package:aprslocus/model/diag.dart';
import 'package:aprslocus/ui/scenes/devices/audio_page.dart';
import 'package:aprslocus/ui/scenes/devices/audio_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/k10_aprs_settings_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_aprs_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/tnc_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/tnc_device_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_guide_repository.dart';
import 'support/k10_transport.dart';

class _TestTncTransport implements TncTransport {
  @override
  bool connected = false;

  bool isSupported = true;
  bool grantPermissions = true;
  String? connectError;
  List<TncDevice> availableDevices = const <TncDevice>[
    TncDevice(id: 'TNC-1', name: 'Mobilinkd', kind: 'bluetooth'),
  ];
  final List<Uint8List> sentFrames = <Uint8List>[];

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
  Future<bool> get supported async => isSupported;

  @override
  Future<List<TncDevice>> listDevices() async => availableDevices;

  @override
  Future<bool> requestPermissions() async => grantPermissions;

  @override
  Future<String?> connect(TncDevice device) async {
    if (connectError != null) return connectError;
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async {
    connected = false;
  }

  @override
  void send(Uint8List bytes) {
    sentFrames.add(Uint8List.fromList(bytes));
  }
}

class _TestAudioTransport extends AudioTransport {
  bool isSupported = true;
  bool grantPermissions = true;
  bool _capturing = false;
  final bool _playing = false;

  @override
  Future<bool> get supported async => isSupported;

  @override
  bool get realtime => true;

  @override
  String get backendName => 'test-audio';

  @override
  bool get capturing => _capturing;

  @override
  bool get playing => _playing;

  @override
  Future<bool> requestPermissions() async => grantPermissions;

  @override
  Future<String?> startCapture({required int sampleRate}) async {
    _capturing = true;
    return null;
  }

  @override
  Future<void> stopCapture() async {
    _capturing = false;
  }

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async =>
      null;

  @override
  Future<void> stopPlayback() async {}

  @override
  Future<void> dispose() async {
    _capturing = false;
  }
}

class _CpsRadioTransport implements TncTransport {
  _CpsRadioTransport({this.usb = false});

  final bool usb;
  final Uint8List data = Uint8List(256)
    ..[0] = 0xFE
    ..[0x27] = 0x5A
    ..[0x0C] = 0x2C
    ..[0x0D] = 0x01;
  final Uint8List channelData = Uint8List(64);
  final Uint8List attributes = Uint8List(128)..fillRange(0, 128, 0xff);
  final List<int> commands = <int>[];
  final List<int> writes = <int>[];
  bool dropWrites = false;

  static const _usbKey = <int>[
    0x16,
    0x6C,
    0x14,
    0xE6,
    0x2E,
    0x91,
    0x0D,
    0x40,
    0x21,
    0x35,
    0xD5,
    0x40,
    0x13,
    0x03,
    0xE9,
    0x80,
  ];

  Uint8List _xorUsb(Uint8List wire) {
    final out = Uint8List.fromList(wire);
    for (var i = 4; i < out.length - 2; i++) {
      out[i] ^= _usbKey[(i - 4) % _usbKey.length];
    }
    return out;
  }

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
    final plain = usb ? _xorUsb(bytes) : bytes;
    final body = Uint8List.sublistView(plain, 4, plain.length - 4);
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
    } else {
      final address = bd.getUint32(4, Endian.little);
      final count = bd.getUint16(8, Endian.little);
      final (target, offset) = switch (address) {
        0 when usb => (channelData, 0),
        0x11000 when usb => (attributes, 0),
        0x1E000 => (data, 0),
        0x1E080 => (data, 128),
        _ => (Uint8List(128), 0),
      };
      if (cmd == 0x02C5) {
        if (!writes.contains(address)) writes.add(address);
        if (!dropWrites) target.setRange(offset, offset + count, body, 16);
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
    var response = wrapK10TestFrame(result);
    if (usb) {
      response[response.length - 4] = 0xFF;
      response[response.length - 3] = 0xFF;
      response = _xorUsb(response);
    }
    onBytes?.call(response);
  }
}

class _FakeK10AprsSettingsRepository extends ChangeNotifier
    implements K10AprsSettingsRepository {
  _FakeK10AprsSettingsRepository(this.k10);

  @override
  final K10Link k10;

  final List<bool> adoptCalls = <bool>[];

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  double? myAlt;

  @override
  double? get effectiveAltM => myAlt;

  @override
  bool myPositionReportable = false;

  void publish() => notifyListeners();

  @override
  void adoptK10Link(bool up) {
    adoptCalls.add(up);
  }
}

class _FakeAudioDeviceRepository extends ChangeNotifier
    implements AudioDeviceRepository {
  _FakeAudioDeviceRepository(this.audio);

  @override
  final AudioLink audio;

  @override
  String myCall = 'BG7LZQ';

  @override
  String dataSource = DeviceSources.aprsIs;

  @override
  bool usingAudio = false;

  @override
  bool audioDeviceOn = false;

  @override
  bool isAudioDeviceTx = false;

  @override
  bool isAudioDeviceTxMsg = false;

  bool allowConsent = true;
  final List<String> calls = <String>[];

  void publish() => notifyListeners();

  @override
  Future<void> toggleAudioDevice(bool on) async {
    calls.add('toggleAudioDevice:$on');
  }

  @override
  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    calls.add('setTxAudioDevice:$forMsg');
  }

  @override
  bool ensureRfConsent([VoidCallback? then]) => allowConsent;

  @override
  void adoptDeviceLink(String src, bool up) {
    calls.add('adopt:$src:$up');
  }

  @override
  void reloadUi() {
    calls.add('reloadUi');
  }

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    calls.add('conn:${phase.name}:$arg');
  }
}

class _FakeLinkTestRepository extends ChangeNotifier
    implements LinkTestRepository {
  final AudioLink audio = AudioLink(transport: _TestAudioTransport());

  final TncLink tnc = TncLink(transport: _TestTncTransport());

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

  @override
  bool connected = false;

  @override
  String? sendTestFrame() => null;
}

class _FakeTncDeviceRepository extends ChangeNotifier
    implements TncDeviceRepository {
  _FakeTncDeviceRepository(this.tnc, this.pkwdwpl);

  @override
  final TncLink tnc;

  @override
  final PkwdwplLink pkwdwpl;

  @override
  String myFullCall = 'BG7LZQ-9';

  @override
  String txPath = 'WIDE1-1';

  @override
  bool tncPkwdwplConflict = false;

  bool allowConsent = true;
  final Map<String, String?> owners = <String, String?>{};
  final List<String> calls = <String>[];

  void publish() => notifyListeners();

  @override
  bool ensureRfConsent([VoidCallback? then]) => allowConsent;

  @override
  void adoptDeviceLink(String src, bool up) {
    calls.add('adopt:$src:$up');
  }

  @override
  Future<String?> guardDeviceConnect(String src) async {
    calls.add('guard:$src');
    return null;
  }

  @override
  void reloadUi() {
    calls.add('reloadUi');
  }

  @override
  String? deviceBoundBy(String? deviceId) =>
      deviceId == null ? null : owners[deviceId];

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    calls.add('conn:${phase.name}:$arg');
  }

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) {
    calls.add('takeOver:$src:${device?.id}');
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('K10AprsSettingsViewModel', () {
    test('reads, edits, fills position, saves with reboot, and handles errors',
        () async {
      final radio = _CpsRadioTransport();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final repo = _FakeK10AprsSettingsRepository(link)
        ..myLat = -31.20576
        ..myLng = -120.817
        ..myAlt = 38
        ..myPositionReportable = true;
      final vm = K10AprsSettingsViewModel(repo: repo);

      expect(vm.state.connected, isTrue);
      expect(vm.state.hasSnapshot, isFalse);

      await vm.read();
      expect(vm.state.hasSnapshot, isTrue);
      expect(vm.state.writable, isTrue);
      expect(vm.state.rebootsOnSave, isTrue);
      expect(vm.state.formRevision, 1);

      vm.fillFixedPosition();
      expect(vm.state.formRevision, 2);
      expect(vm.state.value(K10AprsField.latitude), '-31.205760');
      expect(vm.state.value(K10AprsField.longitude), '-120.817000');
      expect(vm.state.value(K10AprsField.altitude), '38');

      vm.selectChoice(K10AprsField.toneType, 1);
      expect(vm.state.value(K10AprsField.toneValue), '100.0');
      vm.toggleFilterBit(2, true);
      expect(int.parse(vm.state.value(K10AprsField.filter)) & 4, 4);

      vm.updateField(K10AprsField.localCall, '!');
      final bad = await vm.save();
      expect(bad.notice, K10AprsActionNotice.invalidInput);
      expect(bad.invalidField, K10AprsField.localCall);
      expect(vm.state.invalidField, K10AprsField.localCall);

      vm.updateField(K10AprsField.localCall, 'N0CALL');
      expect(vm.state.invalidField, isNull);

      final saved = await vm.save();
      expect(saved.notice, K10AprsActionNotice.rebootSent);
      expect(vm.state.formRevision, 3);
      expect(repo.adoptCalls, <bool>[false]);

      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.dispose();
      repo.publish();
      expect(notifications, 0);
      await link.disconnect();
      repo.dispose();
    });

    test('handles USB channels and conflict readback requirement', () async {
      final radio = _CpsRadioTransport(usb: true)..attributes[0] = 5;
      ByteData.sublistView(radio.channelData)
          .setUint32(0, 43312500, Endian.little);
      final link = K10Link(transport: radio);
      await link.connect(const TncDevice(id: '36b7:0001:usb', kind: 'usb'));
      final repo = _FakeK10AprsSettingsRepository(link);
      final vm = K10AprsSettingsViewModel(repo: repo);

      await vm.read();
      expect(vm.state.supportsUsbChannels, isTrue);

      await vm.readChannel();
      expect(vm.state.channel?.number, 1);
      vm.updateChannelDraft(receive: true);
      expect(vm.state.channelChanged, isTrue);
      expect(vm.state.editable, isFalse);

      radio.dropWrites = true;
      final conflict = await vm.saveChannel();
      expect(conflict.notice, K10AprsActionNotice.failure);
      expect(conflict.errorCode, K10AprsErrorCode.uncertain);
      expect(vm.state.needsRead, isTrue);

      vm.dispose();
      await link.disconnect();
      repo.dispose();
    });

    testWidgets('K10AprsSettingsPage renders with injected viewModel',
        (tester) async {
      final radio = _CpsRadioTransport();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final repo = _FakeK10AprsSettingsRepository(link);
      final vm = K10AprsSettingsViewModel(repo: repo);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: K10AprsSettingsPage(viewModel: vm),
        ),
      );
      await tester.pump();
      expect(find.byType(K10AprsSettingsPage), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      await link.disconnect();
      repo.dispose();
    });
  });

  group('AudioSettingsViewModel', () {
    test('updates config, switches backend, toggles link, and decodes WAV',
        () async {
      final transport = _TestAudioTransport()..grantPermissions = false;
      final audio = AudioLink(transport: transport);
      final repo = _FakeAudioDeviceRepository(audio);
      final vm = AudioSettingsViewModel(repo: repo);
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.supported, isTrue);
      expect(vm.state.myCall, 'BG7LZQ');

      repo.allowConsent = false;
      await vm.setRfBeacon(true);
      expect(vm.state.rfBeacon, isFalse);

      repo.allowConsent = true;
      await vm.setRfBeacon(true);
      await vm.setTxEnabled(false);
      await vm.setAutoAck(false);
      await vm.setAutoReconnect(false);
      expect(vm.state.rfBeacon, isTrue);
      expect(vm.state.txEnabled, isFalse);
      expect(vm.state.autoAck, isFalse);
      expect(vm.state.autoReconnect, isFalse);

      await vm.applyConfig(
        sampleRate: 44100,
        baud: 1200,
        markHz: 1200,
        spaceHz: 2200,
        txDelayMs: 250,
        amplitude: 0.75,
        path: 'WIDE1-1',
        toCall: 'aprs',
        maxFrame: 256,
        csmaWaitMs: 1500,
      );
      expect(vm.state.sampleRate, 44100);
      expect(vm.state.amplitude, 0.75);
      expect(vm.state.toCall, 'APRS');

      expect(await vm.setBackend(AudioBackend.winmm), isTrue);
      expect(vm.state.backend, AudioBackend.winmm);

      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        AudioToggleOutcome.permissionDenied,
      );

      transport.grantPermissions = true;
      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        AudioToggleOutcome.connected,
      );
      expect(vm.state.connected, isTrue);
      expect(repo.calls, contains('adopt:audio:true'));

      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        AudioToggleOutcome.disconnected,
      );
      expect(vm.state.connected, isFalse);

      final wavErr = await vm.decodeWavBytes(Uint8List(0));
      expect(wavErr.error, isNotNull);

      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.dispose();
      repo.publish();
      expect(notifications, 0);
      repo.dispose();
    });

    testWidgets('AudioSettingsPage renders with injected viewModel',
        (tester) async {
      final audio = AudioLink(transport: _TestAudioTransport());
      final repo = _FakeAudioDeviceRepository(audio);
      final guide = FakeGuideRepository();
      final linkTest = _FakeLinkTestRepository();
      final vm = AudioSettingsViewModel(repo: repo);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ListenableProvider<GuideRepository>.value(value: guide),
            ListenableProvider<LinkTestRepository>.value(value: linkTest),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: AudioSettingsPage(viewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AudioSettingsPage), findsOneWidget);
      expect(find.text('Audio (soundcard TNC)'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
      guide.dispose();
      linkTest.dispose();
    });
  });

  group('TncDeviceViewModel', () {
    test('scans, binds, applies params, toggles link, and runs txSelfTest',
        () async {
      final transport = _TestTncTransport()..grantPermissions = false;
      final tnc = TncLink(transport: transport);
      final pkwdwpl = PkwdwplLink(transport: _TestTncTransport());
      final repo = _FakeTncDeviceRepository(tnc, pkwdwpl)
        ..tncPkwdwplConflict = true
        ..owners['TNC-1'] = DeviceSources.pkwdwpl;
      final vm = TncDeviceViewModel(repo: repo);
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.tncPkwdwplConflict, isTrue);
      expect(await vm.scan(), TncScanResult.permissionDenied);

      transport.grantPermissions = true;
      expect(await vm.scan(), TncScanResult.ok);
      expect(vm.state.devices, hasLength(1));
      expect(vm.state.boundOwnerOf('TNC-1'), DeviceSources.pkwdwpl);

      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        TncToggleOutcome.notBound,
      );

      vm.bindDevice(transport.availableDevices.first);
      expect(repo.calls, contains('takeOver:tnc:TNC-1'));

      expect(
        await vm.applyParams(beforeApply: () async {}),
        TncApplyResult.needConnected,
      );

      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        TncToggleOutcome.connected,
      );
      expect(vm.state.connected, isTrue);
      expect(
        await vm.applyParams(beforeApply: () async {}),
        TncApplyResult.paramsSent,
      );

      final saved = await vm.saveConfig(
        txDelayMs: 320,
        txTailMs: 60,
        persistence: 64,
        slotTimeMs: 100,
        channel: 0,
        maxFrame: 256,
        path: 'WIDE1-1',
        toCall: 'aprs',
        hardwareCmd: 2,
        hardwareVal: 10,
        initString: 'KISS ON',
        initDelayMs: 200,
        serialBaud: 19200,
      );
      expect(saved.toCall, 'APRS');
      expect(saved.serialBaud, 19200);
      expect(vm.state.serialBaud, 19200);

      expect(await vm.sendInitString(beforeSend: () async {}), 1);
      expect(vm.kissReturn(), isTrue);

      final testResult = await vm.txSelfTest(beforeTest: () async {});
      expect(testResult.ok, isTrue);
      expect(testResult.txFrames, greaterThan(0));

      expect(await vm.setFraming(TncFramingMode.textAprs), isTrue);
      expect(vm.state.framing, TncFramingMode.textAprs);

      await vm.setPushKissParams(true);
      await vm.setFullDuplex(true);
      await vm.setRfBeacon(true);
      await vm.setAutoAck(false);
      await vm.setAutoReconnect(false);
      expect(vm.state.pushKissParams, isTrue);
      expect(vm.state.fullDuplex, isTrue);
      expect(vm.state.rfBeacon, isTrue);
      expect(vm.state.autoAck, isFalse);
      expect(vm.state.autoReconnect, isFalse);

      expect(
        (await vm.toggleLink(beforeConnect: () async {})).outcome,
        TncToggleOutcome.disconnected,
      );
      expect(vm.state.connected, isFalse);

      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.dispose();
      repo.publish();
      expect(notifications, 0);
      repo.dispose();
    });

    testWidgets('TncDevicePage renders with injected viewModel',
        (tester) async {
      final tnc = TncLink(transport: _TestTncTransport());
      final pkwdwpl = PkwdwplLink(transport: _TestTncTransport());
      final repo = _FakeTncDeviceRepository(tnc, pkwdwpl);
      final guide = FakeGuideRepository();
      final vm = TncDeviceViewModel(repo: repo);

      await tester.pumpWidget(
        ListenableProvider<GuideRepository>.value(
          value: guide,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: TncDevicePage(viewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(TncDevicePage), findsOneWidget);
      expect(find.text('TNC device & parameters'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
      guide.dispose();
    });
  });
}
