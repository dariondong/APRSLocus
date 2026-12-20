import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/ports/tnc_device_port.dart';
import 'package:aprslocus/domain/radio/link/ports/tnc_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/services/tnc_link_service.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';
import 'support/fakes/fake_timers.dart';

class _Device implements TncDevicePort {
  @override
  bool connected = false;
  @override
  String? deviceLabel = 'TNC-1';
  @override
  String lastError = 'timeout';
  @override
  bool autoReconnect = true;
  @override
  bool rfBeacon = false;
  @override
  DateTime? lastTxAckAt;
  @override
  int txFrames = 0;
  @override
  int txAckedBytes = 0;
  @override
  int txErrors = 0;
  @override
  String lastTxError = '';

  bool connectResult = true;
  int connectCalls = 0;
  int loadCalls = 0;

  @override
  Future<bool> connect() async {
    connectCalls++;
    connected = connectResult;
    return connectResult;
  }

  @override
  Future<void> disconnect({bool manual = true}) async {
    connected = false;
  }

  @override
  Future<void> load() async => loadCalls++;
}

class _Controller implements TncLinkControlPort {
  @override
  bool userDisconnected = false;
  @override
  bool disposed = false;
  @override
  bool usingTnc = true;
  @override
  bool multiSource = false;
  @override
  bool tncPkwdwplConflict = false;
  @override
  bool beaconEnabled = false;
  @override
  int reconnectAttempt = 0;

  final up = <String, bool>{};
  final ended = <String>[];
  ConnPhase? lastPhase;
  int preemptCalls = 0;
  int connectedNotes = 0;
  int flushCalls = 0;
  int reconnectCalls = 0;
  int reconnectIfNeededCalls = 0;
  int notifCalls = 0;

  bool sourceEnabled = true;

  @override
  bool isSourceEnabled(String src) => sourceEnabled && src == DeviceSources.tnc;

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void setConnecting(bool value) {}

  @override
  Future<void> preemptPkwdwpl() async => preemptCalls++;

  @override
  void emitSessionEnded(String src) => ended.add(src);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    lastPhase = phase;
  }

  @override
  void noteConnected() => connectedNotes++;

  @override
  void flushPendingTx() => flushCalls++;

  @override
  void scheduleReconnect() => reconnectCalls++;

  @override
  void scheduleReconnectIfNeeded() => reconnectIfNeededCalls++;

  @override
  void updateNotification() => notifCalls++;

  @override
  void notifyRx() {}

  @override
  String sourceName(String src) => src;
}

void main() {
  test('connect 成功：先抢占 PKWDWPL，再连接并刷新待发与信标提示', () async {
    final d = _Device();
    final c = _Controller()
      ..tncPkwdwplConflict = true
      ..beaconEnabled = true;
    final env = FakeLinkEnvironment();
    final s = TncLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.connect();
    expect(c.preemptCalls, 1);
    expect(d.connectCalls, 1);
    expect(c.up[DeviceSources.tnc], isTrue);
    expect(c.lastPhase, ConnPhase.tncConnected);
    expect(c.connectedNotes, 1);
    expect(c.flushCalls, 1);
    expect(c.reconnectIfNeededCalls, 1);
    expect(env.logs.any((l) => l.$1 == LogLevel.warn && l.$3.contains('射频信标')),
        isTrue);
  });

  test('手动连接（来源尚未启用）成功后不触发全局重连', () async {
    final d = _Device();
    final c = _Controller()..sourceEnabled = false;
    final env = FakeLinkEnvironment();
    final s = TncLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.connect();
    expect(c.up[DeviceSources.tnc], isTrue);
    expect(c.reconnectIfNeededCalls, 0);
  });

  test('connect 失败：进入 retryTnc 并记录错误退避日志', () async {
    final d = _Device()..connectResult = false;
    final c = _Controller()..reconnectAttempt = 1;
    final env = FakeLinkEnvironment();
    final s = TncLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.connect();
    expect(c.up[DeviceSources.tnc], isFalse);
    expect(c.lastPhase, ConnPhase.retryTnc);
    expect(env.logs.last.$1, LogLevel.error);
    expect(env.logs.last.$3, contains('16 秒后自动重试'));
  });

  test('onClosed 区分手动与异常断开并在 5s 内记录发射后断开诊断', () {
    final clock = FakeClock();
    final d = _Device()
      ..lastTxAckAt = clock.now()
      ..txFrames = 3
      ..txAckedBytes = 120;
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = TncLinkService(
      device: d,
      controller: c,
      clock: clock,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    clock.advance(const Duration(seconds: 2));
    s.onClosed();
    expect(c.ended, [DeviceSources.tnc]);
    expect(c.up[DeviceSources.tnc], isFalse);
    expect(c.lastPhase, ConnPhase.linkLostTnc);
    expect(c.reconnectCalls, 1);
    expect(env.logs.any((l) => l.$3.contains('累计发 3 帧')), isTrue);
  });

  test('load 委托设备端口', () async {
    final d = _Device();
    final env = FakeLinkEnvironment();
    final s = TncLinkService(
      device: d,
      controller: _Controller(),
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.load();
    expect(d.loadCalls, 1);
  });
}
