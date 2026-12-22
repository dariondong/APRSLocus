import 'package:aprslocus/domain/radio/link/ports/audio_mode_port.dart';
import 'package:aprslocus/domain/radio/link/ports/heard_port.dart';
import 'package:aprslocus/domain/radio/link/ports/k10_route_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/ports/path_config_port.dart';
import 'package:aprslocus/domain/radio/link/ports/rf_relay_port.dart';
import 'package:aprslocus/domain/radio/link/ports/source_reconcile_port.dart';
import 'package:aprslocus/domain/radio/link/ports/messaging_link_port.dart';
import 'package:aprslocus/domain/radio/link/services/link_source_router.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/domain/services/station_directory.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_link_environment.dart';
import 'support/fakes/fake_link_status.dart';

class _FakeK10 implements K10RoutePort {
  bool globalTxReady = false;
  bool on = false;
  bool receiving = false;
  String? previousPos;
  String? previousMsg;
  List<String>? previousExtras;
  String pathValue = '';
  String? k10RadioCall;

  @override
  bool get k10GlobalTxReady => globalTxReady;

  @override
  bool get k10On => on;

  @override
  bool get k10ReceivingAprs => receiving;

  @override
  String? get k10PreviousPos => previousPos;

  @override
  String? get k10PreviousMsg => previousMsg;

  @override
  List<String>? get k10PreviousExtras => previousExtras;

  @override
  set k10PreviousPos(String? value) => previousPos = value;

  @override
  set k10PreviousMsg(String? value) => previousMsg = value;

  @override
  set k10PreviousExtras(List<String>? value) => previousExtras = value;

  @override
  String k10Path(String src) => pathValue;
}

class _FakePath implements PathConfigPort {
  String myCall = 'BG7LZQ-9';
  bool satMode = false;
  String sat = '';
  final Map<String, String> paths = {};
  final Map<String, String> toCalls = {};

  @override
  String get myFullCall => myCall;

  @override
  bool get satelliteMode => satMode;

  @override
  String get satPath => sat;

  @override
  String rfPath(String src) => paths[src] ?? '';

  @override
  String toCallOf(String src) => toCalls[src] ?? 'APALOC';
}

class _FakeReconcile implements SourceReconcilePort {
  int reconcileCalls = 0;
  int refreshCalls = 0;
  int disarmCalls = 0;
  int resetBeaconCalls = 0;
  int resetWorkModeCalls = 0;

  @override
  Future<void> reconcileSources() async => reconcileCalls++;

  @override
  void refreshConnected() => refreshCalls++;

  @override
  void disarmK10({bool restoreRoutes = false}) => disarmCalls++;

  @override
  void resetK10BeaconState() => resetBeaconCalls++;

  @override
  void resetK10WorkMode() => resetWorkModeCalls++;
}

class _NoopAudio implements AudioModePort {
  @override
  bool get icomLanSelected => false;

  @override
  bool get deviceSelected => true;
}

class _NoopMessaging implements MessagingLinkPort {
  @override
  (String, String?)? parseIncomingMessage(String src, String body) => null;

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) => true;

  @override
  void flushPendingTx() {}

  @override
  void clearPendingTx() {}

  @override
  void stopAllMsgResend() {}
}

LinkSourceRouter buildRouter({
  required FakeLinkStatus status,
  required FakeLinkEnvironment env,
  K10RoutePort? k10,
  PathConfigPort? path,
  SourceReconcilePort? reconcile,
}) {
  final e = env;
  return LinkSourceRouter(
    hub: status,
    env: LinkEnvironment(
      l10n: e.l10n,
      log: e.log,
      persist: e.persist,
      notify: e.notify,
      notifyRx: e.notifyRx,
      reloadUi: e.reloadUi,
    ),
    messaging: _NoopMessaging(),
    stations: _FakeStationDirectory(),
    audioMode: _NoopAudio(),
    heard: _NoopHeard(),
    rfRelay: _NoopRfRelay(),
    k10Route: k10 ?? _FakeK10(),
    pathConfig: path ?? _FakePath(),
    reconcile: reconcile ?? _FakeReconcile(),
    onUpdateNotification: () {},
  );
}

class _FakeStationDirectory implements StationDirectory {
  @override
  List<Station> get stations => const [];

  @override
  void bumpStationsVersion() {}

  @override
  void saveStations() {}
}

class _NoopHeard implements HeardPort {
  @override
  void clearHeard() {}
}

class _NoopRfRelay implements RfRelayPort {
  @override
  void clearRfSession() {}

  @override
  void rfSessionEnded(String source) {}

  @override
  void noteRfTx(String raw) {}

  @override
  void noteK10Tx(String preview, {required String kind, required String info}) {}

  @override
  void recordRfRelay(String event) {}

  @override
  int get rfEpoch => 0;

  @override
  void clearK10Acks() {}

  @override
  void clearIgateDedupe() {}
}

void main() {
  late FakeLinkStatus status;
  late FakeLinkEnvironment env;

  setUp(() {
    status = FakeLinkStatus();
    env = FakeLinkEnvironment();
  });

  test('prefKeys 只拥有五个来源键', () {
    final r = buildRouter(status: status, env: env);
    expect(r.prefKeys, {
      'dataSource',
      'dataSourceMsg',
      'enabledSources',
      'posTxExtra',
      'advChannels',
    });
  });

  test('可以关闭最后一条来源进入零来源离线状态', () async {
    final rec = _FakeReconcile();
    final r = buildRouter(status: status, env: env, reconcile: rec);
    await r.toggleSource(LinkSourceRouter.srcTnc, true);
    r.setTxSource(LinkSourceRouter.srcTnc);
    r.setTxMsgSource(LinkSourceRouter.srcTnc);
    expect(r.dataSource, LinkSourceRouter.srcTnc);
    expect(r.dataSourceMsg, LinkSourceRouter.srcTnc);

    await r.toggleSource(LinkSourceRouter.srcTnc, false);
    expect(r.dataSource, LinkSourceRouter.srcAprsIs);
    expect(r.dataSourceMsg, LinkSourceRouter.srcAprsIs);

    await r.toggleSource(LinkSourceRouter.srcAprsIs, false);
    expect(r.enabledSources, isEmpty);
    expect(r.readOnlyMode, isTrue);
    expect(r.posTxTargets, isEmpty);
    expect(rec.reconcileCalls, greaterThan(0));
  });

  test('从 K10 切走发射源时复位 beacon 与工作模式', () {
    final rec = _FakeReconcile();
    final r = buildRouter(status: status, env: env, reconcile: rec);
    r.dataSource = LinkSourceRouter.srcK10;
    r.setTxSource(LinkSourceRouter.srcAprsIs);
    expect(r.dataSource, LinkSourceRouter.srcAprsIs);
    expect(rec.resetBeaconCalls, 1);
    expect(rec.resetWorkModeCalls, 1);
  });

  test('anyLinkUp 只统计已启用的来源', () {
    final r = buildRouter(status: status, env: env);
    status.up.add(LinkSourceRouter.srcTnc);
    expect(r.anyLinkUp, isFalse);
    r.enabledSources.add(LinkSourceRouter.srcTnc);
    expect(r.anyLinkUp, isTrue);
  });

  test('posTxTargets 按主源/高级通道/在线链推导', () {
    final r = buildRouter(status: status, env: env);
    status.up.add(LinkSourceRouter.srcAprsIs);
    expect(r.posTxTargets, [LinkSourceRouter.srcAprsIs]);
    r.advChannels = true;
    expect(r.posTxTargets, [LinkSourceRouter.srcAprsIs]);
  });

  test('pathFor 网络源与射频源格式', () {
    final path = _FakePath()
      ..paths[LinkSourceRouter.srcTnc] = 'WIDE1-1'
      ..toCalls[LinkSourceRouter.srcTnc] = 'N0CALL';
    final r = buildRouter(status: status, env: env, path: path);
    expect(r.pathFor(LinkSourceRouter.srcAprsIs), 'APALOC,TCPIP*');
    expect(r.pathFor(LinkSourceRouter.srcTnc), 'N0CALL,WIDE1-1');
    expect(r.lineForLink(LinkSourceRouter.srcTnc, 'BG7LZQ-9>APALOC:>hi'),
        'BG7LZQ-9>N0CALL,WIDE1-1:>hi');
  });

  test('显式保存的空 enabledSources 可恢复为零来源', () async {
    final r = buildRouter(status: status, env: env);
    await r.load(PreferencesDao(FakeKeyValueStore({
      'enabledSources': <String>[],
      'dataSource': LinkSourceRouter.srcAprsIs,
    })));
    expect(r.enabledSources, isEmpty);
    expect(r.readOnlyMode, isTrue);
  });

  test('load 归一化与旧键回退', () async {
    final r = buildRouter(status: status, env: env);
    await r.load(PreferencesDao(FakeKeyValueStore({
      'dataSource': 'bogus',
      'enabledSources': ['tnc', 'k10'],
      'posTxExtra': ['k10', 'tnc'],
      'acnOn': true,
    })));
    expect(r.dataSource, LinkSourceRouter.srcTnc);
    expect(r.enabledSources, contains(LinkSourceRouter.srcAcn));
    expect(r.enabledSources.contains(LinkSourceRouter.srcK10), isFalse);
    expect(r.posTxExtra.contains(LinkSourceRouter.srcK10), isFalse);
  });
}
