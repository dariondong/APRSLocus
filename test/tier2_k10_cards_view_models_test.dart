import 'dart:typed_data';

import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/device/k10_work_mode.dart';
import 'package:aprslocus/domain/radio/input_history.dart';
import 'package:aprslocus/domain/repositories/acn_repository.dart';
import 'package:aprslocus/domain/repositories/aprs_is_repository.dart';
import 'package:aprslocus/domain/repositories/k10_usage_repository.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/domain/services/cloud_sync_host.dart';
import 'package:aprslocus/app/services/cloud_sync_service.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/acn.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/ui/scenes/backup/sync_cards.dart';
import 'package:aprslocus/ui/scenes/backup/sync_cards_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/k10_usage_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_usage_view_model.dart';
import 'package:aprslocus/ui/widgets/acn_cards.dart';
import 'package:aprslocus/ui/widgets/acn_cards_view_model.dart';
import 'package:aprslocus/ui/widgets/aprs_is_cards.dart';
import 'package:aprslocus/ui/widgets/aprs_is_cards_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_secure_key_value_store.dart';

class _FakeK10Transport implements TncTransport {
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
  Future<String?> connect(TncDevice device) async => null;

  @override
  Future<void> disconnect() async {}

  @override
  void send(Uint8List bytes) {}
}

class _FakeK10UsageRepository extends ChangeNotifier
    implements K10UsageRepository {
  _FakeK10UsageRepository(this.k10);

  @override
  final K10Link k10;

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String dataSourceMsg = DeviceSources.aprsIs;

  List<String> blockers = const <String>['link'];
  int useK10Calls = 0;

  @override
  List<String> k10PresetBlockers(K10WorkMode mode) => blockers;

  @override
  bool useK10ForMessages() {
    useK10Calls++;
    dataSourceMsg = DeviceSources.k10;
    msgLinkUp = true;
    blockers = const <String>[];
    notifyListeners();
    return true;
  }

  @override
  bool msgLinkUp = false;

  @override
  List<AprsMsg> messages = <AprsMsg>[];

  @override
  bool igateEnabled = false;

  @override
  String rfRelaySource = DeviceSources.tnc;

  @override
  bool igateActive = false;

  @override
  bool igateTwoWay = false;

  @override
  String? k10RadioCall;

  @override
  String k10Mode = 'radio';

  void publish() => notifyListeners();
}

class _FakeCloudSyncHost implements CloudSyncHost {
  @override
  bool cloudSyncOn = true;

  @override
  String server = 'sync.example.com';

  @override
  int httpPort = 8080;

  @override
  String myBaseCall = 'BG7LZG';

  @override
  String myFullCall = 'BG7LZG-7';

  @override
  final List<AprsMsg> messages = <AprsMsg>[];

  @override
  Future<void> saveMessages() async {}

  @override
  void onPersist() {}

  @override
  void onNotify() {}
}

class _FakeAcnRepository extends ChangeNotifier implements AcnRepository {
  @override
  bool acnOn = false;

  @override
  bool acnConnected = false;

  @override
  bool acnSyncing = false;

  @override
  bool advChannels = true;

  @override
  int acnRx = 0;

  @override
  String acnServer = '8.138.199.11';

  @override
  int acnPort = 14580;

  @override
  int acnHttpPort = 8899;

  @override
  String acnPasscode = '12345';

  @override
  String acnAccount = 'user';

  @override
  String acnPassword = 'pass';

  @override
  String? acnLogin;

  @override
  AcnInfo? acnInfo;

  @override
  AcnSyncResult? acnLast;

  @override
  String dataSourceMsg = DeviceSources.aprsIs;

  @override
  bool cloudSyncOn = false;

  bool posTxAcn = false;
  int persistCalls = 0;
  int notifyCalls = 0;
  int reconnectCalls = 0;
  int fetchInfoCalls = 0;
  int syncCalls = 0;
  final List<(String, int?)> dropCalls = <(String, int?)>[];

  @override
  Future<void> fetchAcnInfo() async {
    fetchInfoCalls++;
    acnInfo = const AcnInfo(
      proto: 'aprsnetcn-1',
      retentionHours: 24,
      passcodeMode: 'optional',
      whitelistMaxAgeHours: 12,
      defaultFilter: 'all',
      filters: <String>[],
    );
  }

  @override
  Future<void> reconnectAcn() async {
    reconnectCalls++;
    acnConnected = true;
  }

  @override
  void setAcnOn(bool v) => acnOn = v;

  @override
  void persist() => persistCalls++;

  @override
  void notifyChanged() => notifyCalls++;

  @override
  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) {
    dropCalls.add((oldServer, oldPort));
  }

  @override
  bool posTxHas(String src) => src == DeviceSources.acn && posTxAcn;

  @override
  void togglePosTx(String src) {
    if (src == DeviceSources.acn) posTxAcn = !posTxAcn;
  }

  @override
  void setTxMsgSource(String src) => dataSourceMsg = src;

  @override
  Future<AcnSyncResult> syncAcnStations() async {
    syncCalls++;
    acnLast = const AcnSyncResult(added: 3, total: 10);
    return acnLast!;
  }

  @override
  void applyAcnServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    acnServer = server;
    acnPort = port;
    acnPasscode = passcode;
  }

  void publish() => notifyListeners();
}

class _FakeAprsIsRepository extends ChangeNotifier implements AprsIsRepository {
  @override
  final AprsConnector aprs = createAprs();

  @override
  bool aprsIsOn = false;

  @override
  bool advChannels = true;

  @override
  String connInfo = 'Disconnected';

  @override
  String aprsStatusText = '';

  @override
  int statusIntervalSec = 30;

  @override
  void setAprsStatusText(String v) => aprsStatusText = v;

  @override
  void setStatusIntervalSec(int v) => statusIntervalSec = v;

  @override
  String sendStatus() => '';

  @override
  bool connected = false;

  @override
  String dataSourceMsg = DeviceSources.aprsIs;

  @override
  final List<String> serverHistory = <String>['rotate.aprs2.net'];

  @override
  final List<String> packetSearchHistory = <String>[];

  bool posTxAprsIs = false;
  int persistCalls = 0;
  int reconnectCalls = 0;
  bool nextReconnectConnected = true;

  @override
  bool isUp(String src) => src == DeviceSources.aprsIs && connected;

  @override
  void persist() => persistCalls++;

  @override
  Future<void> reconnect() async {
    reconnectCalls++;
    connected = nextReconnectConnected;
  }

  @override
  void rememberInput(InputHistory which, String value) {
    if (which == InputHistory.server && value.trim().isNotEmpty) {
      serverHistory.add(value.trim());
    }
  }

  @override
  void forgetInput(InputHistory which, String value) {
    if (which == InputHistory.server) {
      serverHistory.remove(value);
    }
  }

  @override
  void clearInputHistory(InputHistory which) {
    if (which == InputHistory.server) {
      serverHistory.clear();
    }
  }

  @override
  void toggleSource(String src, bool on) {
    if (src == DeviceSources.aprsIs) aprsIsOn = on;
  }

  @override
  void togglePosTx(String src) {
    if (src == DeviceSources.aprsIs) posTxAprsIs = !posTxAprsIs;
  }

  @override
  void setTxMsgSource(String src) => dataSourceMsg = src;

  @override
  bool posTxHas(String src) => src == DeviceSources.aprsIs && posTxAprsIs;

  @override
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    aprs.server = server;
    aprs.port = port;
    aprs.passcode = passcode;
  }

  void publish() => notifyListeners();
}

Widget _app(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('K10GuideViewModel 同步引导状态、处理读台错误与切入短信链路', () async {
    final link = K10Link(transport: _FakeK10Transport());
    addTearDown(link.dispose);
    final repo = _FakeK10UsageRepository(link);
    final vm = K10GuideViewModel(repo: repo);

    expect(vm.state.blockers, <String>['link']);
    expect(vm.state.ready, isFalse);

    await vm.readRadioCommand.execute();
    expect(vm.state.readError, K10GuideReadError.disconnected);

    expect(vm.useK10ForMessages(), isTrue);
    expect(repo.useK10Calls, 1);
    expect(vm.state.ready, isTrue);

    vm.dispose();
    repo.myFullCall = 'LATER-1';
    repo.publish();
    expect(vm.state.myFullCall, 'BG7LZG-9');

    repo.dispose();
  });

  testWidgets('K10GuidePage 与 K10TopologyPage 接收 viewModel 渲染并响应变化', (
    tester,
  ) async {
    final link = K10Link(transport: _FakeK10Transport());
    addTearDown(link.dispose);
    final repo = _FakeK10UsageRepository(link);
    final guideVm = K10GuideViewModel(repo: repo);
    final topoVm = K10TopologyViewModel(repo: repo);
    addTearDown(guideVm.dispose);
    addTearDown(topoVm.dispose);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_app(K10GuidePage(viewModel: guideVm)));
    await tester.pump();
    expect(find.byType(K10GuidePage), findsOneWidget);

    final msg = AprsMsg('BG7LZG-9', 'N1ABC', 'hi', DateTime.now())
      ..k10Tx = K10MessageTx.accepted;
    repo.messages = <AprsMsg>[msg];
    repo.igateEnabled = true;
    repo.rfRelaySource = DeviceSources.k10;
    repo.publish();

    await tester.pumpWidget(_app(K10TopologyPage(viewModel: topoVm)));
    await tester.pump();
    expect(find.text('APRS-IS · iGate'), findsOneWidget);
    expect(topoVm.state.lastK10MessageTx, K10MessageTx.accepted);

    msg.acked = true;
    repo.publish();
    await tester.pump();
    expect(topoVm.state.lastK10MessageAcked, isTrue);
  });

  test('CloudSyncCardsViewModel 同步设置、登录校验与监听清理', () async {
    final host = _FakeCloudSyncHost();
    final service = CloudSyncService(
      host: host,
      credentials: inMemoryCredentialStore(),
    );
    final vm = CloudSyncCardsViewModel(sync: service);

    vm.setSyncAccount('  user1  ');
    vm.setSyncMode('auto');
    vm.setSyncAutoMinutes(15);
    vm.setSyncMessagesOn(false);
    vm.setSyncTracksOn(false);

    expect(vm.state.syncAccount, 'user1');
    expect(vm.state.syncMode, 'auto');
    expect(vm.state.syncAutoMinutes, 15);
    expect(vm.state.syncMessagesOn, isFalse);
    expect(vm.state.syncTracksOn, isFalse);

    await vm.loginCommand.execute('user1', '');
    expect(vm.loginCommand.result, isA<Ok<bool>>());
    expect((vm.loginCommand.result as Ok<bool>).value, isFalse);
    expect(vm.state.errorCode, 'missing-account');

    await vm.logoutCommand.execute();
    expect(vm.state.loggedIn, isFalse);

    vm.dispose();
    service.setSyncMode('manual');
    expect(vm.state.syncMode, 'auto');

    service.dispose();
  });

  testWidgets('CloudSyncCards 接收 viewModel 并响应同步模式切换', (tester) async {
    final host = _FakeCloudSyncHost();
    final service = CloudSyncService(
      host: host,
      credentials: inMemoryCredentialStore(),
    );
    final vm = CloudSyncCardsViewModel(sync: service);
    addTearDown(vm.dispose);
    addTearDown(service.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SingleChildScrollView(child: CloudSyncCards(viewModel: vm)),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.syncTitle), findsOneWidget);
    vm.setSyncMode('auto');
    await tester.pump();
    expect(find.text(l10n.syncEveryMin('5')), findsOneWidget);
  });

  test('AcnCardsViewModel 维护连接配置、信道切换、同步与重连命令', () async {
    final repo = _FakeAcnRepository();
    final vm = AcnCardsViewModel(repo: repo);

    vm.setAcnOn(true);
    vm.updateServer('new.acn.cn', origServer: '8.138.199.11');
    vm.updatePort('14581');
    vm.updateHttpPort('8800', origHttpPort: 8899);
    vm.updatePasscode('54321');
    vm.updateAccount('acc');
    vm.updatePassword('pwd');
    vm.togglePosTx();
    vm.setTxMsgSource();

    expect(vm.state.acnOn, isTrue);
    expect(vm.state.acnServer, 'new.acn.cn');
    expect(vm.state.acnPort, 14581);
    expect(vm.state.acnHttpPort, 8800);
    expect(vm.state.acnPasscode, '54321');
    expect(vm.state.acnAccount, 'acc');
    expect(vm.state.acnPassword, 'pwd');
    expect(vm.state.posTxAcn, isTrue);
    expect(vm.state.dataSourceMsg, DeviceSources.acn);
    expect(repo.dropCalls.length, 2);

    await vm.reconnectCommand.execute();
    expect(repo.reconnectCalls, 1);
    expect(vm.state.acnConnected, isTrue);

    await vm.syncStationsCommand.execute();
    expect(repo.syncCalls, 1);
    expect(vm.state.acnLast?.added, 3);

    vm.dispose();
    repo.acnServer = 'later.acn.cn';
    repo.publish();
    expect(vm.state.acnServer, 'new.acn.cn');

    repo.dispose();
  });

  testWidgets('AcnCards 完整模式通过 viewModel 拉取服务器信息与渲染', (tester) async {
    final repo = _FakeAcnRepository();
    final vm = AcnCardsViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SingleChildScrollView(
            child: AcnCards(full: true, viewModel: vm),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(repo.fetchInfoCalls, 1);
    expect(find.text('aprsnetcn-1'), findsOneWidget);
  });

  test('AprsIsCardsViewModel 维护参数、历史记录、防抖持久化与重连', () async {
    final repo = _FakeAprsIsRepository();
    final vm = AprsIsCardsViewModel(repo: repo);

    vm.toggleEnabled(true);
    vm.updateServer('china.aprs2.net');
    vm.updatePort('14580');
    vm.updatePasscode('');
    vm.updateWsUrl('wss://aprs.example/ws');
    vm.togglePosTx();
    vm.setTxMsgSource();

    expect(vm.state.aprsIsOn, isTrue);
    expect(vm.state.server, 'china.aprs2.net');
    expect(vm.state.port, 14580);
    expect(vm.state.passcode, '-1');
    expect(vm.state.wsUrl, 'wss://aprs.example/ws');
    expect(vm.state.posTxAprsIs, isTrue);
    expect(vm.state.dataSourceMsg, DeviceSources.aprsIs);

    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repo.persistCalls, 1);

    vm.rememberServer('asia.aprs2.net');
    expect(vm.state.serverHistory, contains('asia.aprs2.net'));
    vm.forgetServer('asia.aprs2.net');
    expect(vm.state.serverHistory, isNot(contains('asia.aprs2.net')));
    vm.clearServerHistory();
    expect(vm.state.serverHistory, isEmpty);

    await vm.reconnectCommand.execute();
    expect(repo.reconnectCalls, 1);
    expect((vm.reconnectCommand.result as Ok<bool>).value, isTrue);

    vm.dispose();
    repo.aprsIsOn = false;
    repo.publish();
    expect(vm.state.aprsIsOn, isTrue);

    repo.dispose();
  });

  testWidgets('AprsIsServerPage 传递 viewModel 给 AprsIsCards 并可交互重连', (
    tester,
  ) async {
    final repo = _FakeAprsIsRepository();
    repo.aprs.server = 'rotate.aprs2.net';
    final vm = AprsIsCardsViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(_app(AprsIsServerPage(viewModel: vm)));
    await tester.pump();

    expect(find.text(l10n.aprsIsServerTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'china.aprs2.net');
    await tester.pump();

    expect(find.text(l10n.configChanged), findsOneWidget);
    await tester.ensureVisible(find.byTooltip(l10n.reconnect));
    await tester.tap(find.byTooltip(l10n.reconnect));
    await tester.pumpAndSettle();

    expect(repo.reconnectCalls, 1);
    expect(find.text(l10n.reconnected), findsOneWidget);
  });
}
