import 'dart:typed_data';

import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/radio/audio/audio_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/repositories/box_device_repository.dart';
import 'package:aprslocus/domain/repositories/device_control_repository.dart';
import 'package:aprslocus/domain/repositories/device_links_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/ic705_device_repository.dart';
import 'package:aprslocus/domain/repositories/k10_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/ui/scenes/devices/box_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/box_device_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/ext_gps_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/ext_gps_device_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/ic705_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/ic705_device_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/k10_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_device_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/pkwdwpl_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/pkwdwpl_device_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_guide_repository.dart';

class _TestTncTransport implements TncTransport {
  @override
  bool connected = false;

  bool isSupported = true;
  bool grantPermissions = true;
  String? connectError;
  List<TncDevice> availableDevices = const <TncDevice>[
    TncDevice(id: 'DEV-1', name: 'Rig One', kind: 'bluetooth'),
  ];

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
  void send(Uint8List bytes) {}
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

class _FakeBoxDeviceRepository extends ChangeNotifier
    implements BoxDeviceRepository {
  _FakeBoxDeviceRepository(this.box);

  @override
  final BoxLink box;

  @override
  bool myPositionReportable = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  double? myAlt;

  @override
  double? mySpeed;

  @override
  double? myCourse;

  String? conflictMessage;
  final Map<String, String?> owners = <String, String?>{};
  final List<bool> adoptCalls = <bool>[];
  int reloadUiCalls = 0;

  void publish() => notifyListeners();

  @override
  void adoptBoxLink(bool up) {
    adoptCalls.add(up);
  }

  @override
  Future<String?> guardDeviceConnect(String src) async => conflictMessage;

  @override
  void reloadUi() {
    reloadUiCalls++;
  }

  @override
  String? deviceBoundBy(String? deviceId) =>
      deviceId == null ? null : owners[deviceId];
}

class _FakeDeviceControlRepository extends ChangeNotifier
    implements DeviceControlRepository {
  final List<String> calls = <String>[];
  String? conflictMessage;
  final Map<String, String?> owners = <String, String?>{};

  @override
  bool tncPkwdwplConflict = false;

  void publish() => notifyListeners();

  @override
  Future<String?> guardDeviceConnect(String src) async {
    calls.add('guard:$src');
    return conflictMessage;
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

class _FakeDeviceLinksRepository extends ChangeNotifier
    implements DeviceLinksRepository {
  _FakeDeviceLinksRepository({
    NmeaGpsLink? nmeaGps,
    PkwdwplLink? pkwdwpl,
    TncLink? tnc,
  }) : nmeaGps = nmeaGps ?? NmeaGpsLink(),
       pkwdwpl = pkwdwpl ?? PkwdwplLink(),
       tnc = tnc ?? TncLink();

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
  final AudioLink audio = AudioLink(transport: _TestAudioTransport());

  @override
  final TncLink tnc;

  @override
  final K10Link k10 = K10Link();

  @override
  final PkwdwplLink pkwdwpl;

  @override
  final NmeaGpsLink nmeaGps;

  @override
  final BoxLink box = BoxLink();
}

class _FakeIc705DeviceRepository extends ChangeNotifier
    implements Ic705DeviceRepository {
  _FakeIc705DeviceRepository(this.audio);

  @override
  final AudioLink audio;

  @override
  final Set<String> enabledSources = <String>{};

  bool allowConsent = true;
  String? conflictMessage;
  final List<String> calls = <String>[];

  void publish() => notifyListeners();

  @override
  bool ensureRfConsent([VoidCallback? then]) {
    if (!allowConsent) return false;
    return true;
  }

  @override
  bool get isIcomLanTxMsg => false;

  @override
  Future<void> toggleIcomLan(bool on) async {
    calls.add('toggleIcomLan:$on');
  }

  @override
  Future<void> setTxIcomLan({bool forMsg = false}) async {
    calls.add('setTxIcomLan:$forMsg');
  }

  @override
  Future<void> toggleSource(String src, bool on) async {
    calls.add('toggleSource:$src:$on');
    if (on) {
      enabledSources.add(src);
    } else {
      enabledSources.remove(src);
    }
  }

  @override
  void adoptDeviceLink(String src, bool up) {
    calls.add('adopt:$src:$up');
  }

  @override
  Future<String?> guardDeviceConnect(String src) async => conflictMessage;
}

class _FakeK10DeviceRepository extends ChangeNotifier
    implements K10DeviceRepository {
  _FakeK10DeviceRepository(this.k10);

  @override
  final K10Link k10;

  @override
  String k10Mode = 'radio';

  String? conflictMessage;
  final Map<String, String?> owners = <String, String?>{};
  final List<bool> adoptCalls = <bool>[];
  int reloadUiCalls = 0;

  void publish() => notifyListeners();

  @override
  void beginK10Connect() {}

  @override
  void adoptK10Link(bool up) {
    adoptCalls.add(up);
  }

  @override
  Future<String?> guardDeviceConnect(String src) async => conflictMessage;

  @override
  void reloadUi() {
    reloadUiCalls++;
  }

  @override
  String? deviceBoundBy(String? deviceId) =>
      deviceId == null ? null : owners[deviceId];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('BoxDeviceViewModel', () {
    test(
      'scans, toggles link, updates settings, and unsubscribes on dispose',
      () async {
        final transport = _TestTncTransport()..grantPermissions = false;
        final box = BoxLink(transport: transport);
        final repo = _FakeBoxDeviceRepository(box)
          ..owners['DEV-1'] = DeviceSources.tnc;
        final vm = BoxDeviceViewModel(repo: repo);
        await Future<void>.delayed(Duration.zero);

        expect(vm.state.supported, isTrue);
        expect(await vm.scan(), BoxScanResult.permissionDenied);

        transport.grantPermissions = true;
        expect(await vm.scan(), BoxScanResult.ok);
        expect(vm.state.devices, hasLength(1));
        expect(vm.state.boundOwnerOf('DEV-1'), DeviceSources.tnc);

        expect((await vm.toggleLink()).outcome, BoxToggleOutcome.notBound);

        vm.bindDevice(transport.availableDevices.first);
        expect(vm.state.device?.id, 'DEV-1');

        repo.conflictMessage = 'busy';
        expect((await vm.toggleLink()).outcome, BoxToggleOutcome.conflict);

        repo.conflictMessage = null;
        expect((await vm.toggleLink()).outcome, BoxToggleOutcome.connected);
        expect(vm.state.connected, isTrue);
        expect(repo.adoptCalls, <bool>[true]);

        await vm.setPushStatus(false);
        await vm.setFeedPos(true);
        await vm.setBaud(57600);
        expect(vm.state.pushStatus, isFalse);
        expect(vm.state.feedPosEnabled, isTrue);
        expect(vm.state.baud, 57600);

        expect((await vm.toggleLink()).outcome, BoxToggleOutcome.disconnected);
        expect(vm.state.connected, isFalse);
        expect(repo.adoptCalls, <bool>[true, false]);

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.dispose();
        repo.publish();
        expect(notifications, 0);
        repo.dispose();
      },
    );

    test('页面模式：auto 按 CFG 识别，手动模式覆盖自动识别', () async {
      final transport = _TestTncTransport();
      final box = BoxLink(transport: transport);
      final repo = _FakeBoxDeviceRepository(box);
      final vm = BoxDeviceViewModel(repo: repo);
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.mode, 'auto');
      expect(vm.state.cardMode, isFalse);

      box.handleLine('CFG link=1');
      box.handleLine('CFG host=aprs.example');
      box.handleLine('CFG bsec=300');
      repo.publish();
      expect(vm.state.cardMode, isFalse);

      box.handleLine('CFG bright=80');
      box.handleLine('CFG beep_vol=60');
      box.handleLine('CFG page_near=1');
      box.handleLine('CFG page_evt=1');
      box.handleLine('CFG radar=25');
      repo.publish();
      expect(vm.state.cardMode, isTrue);

      await vm.setMode('generic');
      expect(vm.state.mode, 'generic');
      expect(vm.state.cardMode, isFalse);

      await vm.setMode('card');
      expect(vm.state.mode, 'card');
      expect(vm.state.cardMode, isTrue);

      vm.dispose();
      repo.dispose();
    });

    testWidgets('BoxDevicePage renders with injected viewModel', (
      tester,
    ) async {
      final box = BoxLink(transport: _TestTncTransport());
      final repo = _FakeBoxDeviceRepository(box);
      final guide = FakeGuideRepository();
      final vm = BoxDeviceViewModel(repo: repo);

      await tester.pumpWidget(
        ListenableProvider<GuideRepository>.value(
          value: guide,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: BoxDevicePage(viewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(BoxDevicePage), findsOneWidget);
      expect(find.text('APRSlocusBOX'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
      guide.dispose();
    });
  });

  group('ExtGpsDeviceViewModel', () {
    test(
      'scans, toggles link, persists options, and disposes cleanly',
      () async {
        final transport = _TestTncTransport();
        final gps = NmeaGpsLink(transport: transport);
        final control = _FakeDeviceControlRepository()
          ..owners['DEV-1'] = DeviceSources.tnc;
        final links = _FakeDeviceLinksRepository(nmeaGps: gps);
        final vm = ExtGpsDeviceViewModel(control: control, links: links);
        await Future<void>.delayed(Duration.zero);

        expect(vm.state.supported, isTrue);
        expect(await vm.scan(), ExtGpsScanResult.ok);
        expect(vm.state.devices, hasLength(1));
        expect(vm.state.boundOwnerOf('DEV-1'), DeviceSources.tnc);

        expect((await vm.toggleLink()).outcome, ExtGpsToggleOutcome.notBound);
        vm.bindDevice(transport.availableDevices.first);

        control.conflictMessage = 'busy';
        expect((await vm.toggleLink()).outcome, ExtGpsToggleOutcome.conflict);

        control.conflictMessage = null;
        expect((await vm.toggleLink()).outcome, ExtGpsToggleOutcome.connected);
        expect(vm.state.connected, isTrue);
        expect(control.calls, contains('adopt:${DeviceSources.nmeaGps}:true'));

        await vm.setStrictChecksum(false);
        await vm.setAutoReconnect(false);
        expect(vm.state.strictChecksum, isFalse);
        expect(vm.state.autoReconnect, isFalse);

        expect(
          (await vm.toggleLink()).outcome,
          ExtGpsToggleOutcome.disconnected,
        );
        expect(vm.state.connected, isFalse);

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.dispose();
        control.publish();
        expect(notifications, 0);
        control.dispose();
        links.dispose();
      },
    );

    testWidgets('ExtGpsDevicePage renders with injected viewModel', (
      tester,
    ) async {
      final gps = NmeaGpsLink(transport: _TestTncTransport());
      final control = _FakeDeviceControlRepository();
      final links = _FakeDeviceLinksRepository(nmeaGps: gps);
      final vm = ExtGpsDeviceViewModel(control: control, links: links);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ExtGpsDevicePage(viewModel: vm),
        ),
      );
      await tester.pump();
      expect(find.byType(ExtGpsDevicePage), findsOneWidget);
      expect(find.text('External GPS'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      control.dispose();
      links.dispose();
    });
  });

  group('Ic705DeviceViewModel', () {
    test(
      'saves config, gates rfBeacon on consent, and validates connection',
      () async {
        final audio = AudioLink(transport: _TestAudioTransport());
        final repo = _FakeIc705DeviceRepository(audio);
        final vm = Ic705DeviceViewModel(repo: repo);

        expect(vm.state.model, WlanRadioModel.ic705);
        expect(vm.state.civHex, '0xA4');

        repo.allowConsent = false;
        await vm.setRfBeacon(true);
        expect(vm.state.rfBeacon, isFalse);

        repo.allowConsent = true;
        await vm.setRfBeacon(true);
        expect(vm.state.rfBeacon, isTrue);

        await vm.saveConfig(
          host: '192.168.1.10',
          controlPort: 50001,
          username: 'user',
          password: 'pw',
          model: WlanRadioModel.ic9700,
          radioCivAddress: 0xA2,
          txDelayMs: 300,
          postTxDelayMs: 120,
          path: 'WIDE1-1',
          toCall: 'APALOC',
          enabled: true,
        );
        expect(vm.state.model, WlanRadioModel.ic9700);
        expect(vm.state.host, '192.168.1.10');
        expect(vm.state.isIcomMode, isTrue);
        expect(repo.calls, contains('toggleSource:audio:true'));

        await vm.saveConfig(
          host: '',
          controlPort: 50001,
          username: '',
          password: '',
          model: WlanRadioModel.ic705,
          radioCivAddress: 0xA4,
          txDelayMs: 200,
          postTxDelayMs: 100,
          path: 'WIDE1-1',
          toCall: 'APALOC',
        );
        final invalid = await vm.toggleConnection();
        expect(invalid.status, Ic705ToggleStatus.validationError);

        await vm.saveConfig(
          host: '192.168.1.10',
          controlPort: 50001,
          username: 'user',
          password: 'pw',
          model: WlanRadioModel.ic705,
          radioCivAddress: 0xA4,
          txDelayMs: 200,
          postTxDelayMs: 100,
          path: 'WIDE1-1',
          toCall: 'APALOC',
        );
        repo.conflictMessage = 'in-use';
        final conflict = await vm.toggleConnection();
        expect(conflict.status, Ic705ToggleStatus.conflict);
        expect(conflict.message, 'in-use');

        repo.conflictMessage = null;
        final ok = await vm.toggleConnection();
        expect(ok.status, Ic705ToggleStatus.connected);
        expect(repo.calls, contains('adopt:audio:true'));

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.dispose();
        repo.publish();
        expect(notifications, 0);
        repo.dispose();
      },
    );

    testWidgets('Ic705DevicePage renders with injected viewModel', (
      tester,
    ) async {
      final audio = AudioLink(transport: _TestAudioTransport());
      final repo = _FakeIc705DeviceRepository(audio);
      final vm = Ic705DeviceViewModel(repo: repo);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Ic705DevicePage(viewModel: vm),
        ),
      );
      await tester.pump();
      expect(find.byType(Ic705DevicePage), findsOneWidget);
      expect(find.text('WLAN Radio Direct Link'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
    });
  });

  group('PkwdwplDeviceViewModel', () {
    test(
      'scans, binds with takeover, toggles link, and disposes cleanly',
      () async {
        final transport = _TestTncTransport();
        final wpl = PkwdwplLink(transport: transport);
        final control = _FakeDeviceControlRepository()
          ..tncPkwdwplConflict = true
          ..owners['DEV-1'] = DeviceSources.tnc;
        final links = _FakeDeviceLinksRepository(pkwdwpl: wpl);
        final vm = PkwdwplDeviceViewModel(control: control, links: links);
        await Future<void>.delayed(Duration.zero);

        expect(vm.state.tncPkwdwplConflict, isTrue);
        expect(await vm.scan(), PkwdwplScanResult.ok);
        expect(vm.state.boundOwnerOf('DEV-1'), DeviceSources.tnc);

        vm.bindDevice(transport.availableDevices.first);
        expect(control.calls, contains('takeOver:pkwdwpl:DEV-1'));

        expect((await vm.toggleLink()).outcome, PkwdwplToggleOutcome.connected);
        expect(vm.state.connected, isTrue);
        expect(
          control.calls,
          contains('conn:pkwdwplConnected:Rig One · DEV-1'),
        );

        await vm.setStrictChecksum(false);
        await vm.setAutoReconnect(false);
        expect(vm.state.strictChecksum, isFalse);
        expect(vm.state.autoReconnect, isFalse);

        expect(
          (await vm.toggleLink()).outcome,
          PkwdwplToggleOutcome.disconnected,
        );
        expect(control.calls, contains('conn:manual:'));

        vm.unbindDevice();
        expect(vm.state.device, isNull);

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.dispose();
        control.publish();
        expect(notifications, 0);
        control.dispose();
        links.dispose();
      },
    );

    testWidgets('PkwdwplDevicePage renders with injected viewModel', (
      tester,
    ) async {
      final wpl = PkwdwplLink(transport: _TestTncTransport());
      final control = _FakeDeviceControlRepository();
      final links = _FakeDeviceLinksRepository(pkwdwpl: wpl);
      final guide = FakeGuideRepository();
      final vm = PkwdwplDeviceViewModel(control: control, links: links);

      await tester.pumpWidget(
        ListenableProvider<GuideRepository>.value(
          value: guide,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: PkwdwplDevicePage(viewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(PkwdwplDevicePage), findsOneWidget);
      expect(find.text('Waypoints device'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      control.dispose();
      links.dispose();
      guide.dispose();
    });
  });

  group('K10DeviceViewModel', () {
    test(
      'scans, toggles link, unbinds when connected, and disposes cleanly',
      () async {
        final transport = _TestTncTransport()
          ..grantPermissions = false
          ..availableDevices = const <TncDevice>[
            TncDevice(id: 'DEV-USB', name: 'K10 USB', kind: 'usb'),
            TncDevice(id: 'DEV-1', name: 'K10 BLE', kind: 'bluetooth'),
          ];
        final k10 = K10Link(transport: transport);
        final repo = _FakeK10DeviceRepository(k10)..k10Mode = 'app';
        final vm = K10DeviceViewModel(repo: repo);
        await Future<void>.delayed(Duration.zero);

        expect(await vm.scan(), K10ScanResult.permissionMissingWarning);
        expect(vm.state.devices, hasLength(1));

        transport.grantPermissions = true;
        expect(await vm.scan(), K10ScanResult.ok);
        expect(vm.state.devices, hasLength(2));

        expect((await vm.toggleLink()).outcome, K10ToggleOutcome.notBound);
        vm.bindDevice(transport.availableDevices.last);

        repo.conflictMessage = 'busy';
        expect((await vm.toggleLink()).outcome, K10ToggleOutcome.conflict);

        repo.conflictMessage = null;
        expect((await vm.toggleLink()).outcome, K10ToggleOutcome.connected);
        expect(vm.state.connected, isTrue);
        expect(vm.state.k10Mode, 'app');
        expect(repo.adoptCalls, <bool>[true]);

        await vm.setAutoReconnect(false);
        expect(vm.state.autoReconnect, isFalse);

        await vm.unbindDevice();
        expect(vm.state.connected, isFalse);
        expect(vm.state.device, isNull);
        expect(repo.adoptCalls, <bool>[true, false]);

        var notifications = 0;
        vm.addListener(() => notifications++);
        vm.dispose();
        repo.publish();
        expect(notifications, 0);
        repo.dispose();
      },
    );

    testWidgets('K10DevicePage renders with injected viewModel', (
      tester,
    ) async {
      final k10 = K10Link(transport: _TestTncTransport());
      final repo = _FakeK10DeviceRepository(k10);
      final guide = FakeGuideRepository();
      final vm = K10DeviceViewModel(repo: repo);

      await tester.pumpWidget(
        ListenableProvider<GuideRepository>.value(
          value: guide,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: K10DevicePage(viewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(K10DevicePage), findsOneWidget);
      expect(find.text('Quansheng UV-K10 Pro'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
      guide.dispose();
    });
  });
}
