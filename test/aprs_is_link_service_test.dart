import 'dart:async';

import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/aprs_is_control_port.dart';
import 'package:aprslocus/domain/radio/link/ports/aprs_is_link_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/aprs_is_link_service.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Link implements AprsIsLinkPort {
  @override
  String server = 'rotate.aprs2.net';
  @override
  int port = 14580;
  @override
  String filter = '';
  @override
  String callsign = '';

  bool connectResult = true;
  int disconnectCalls = 0;

  @override
  Future<bool> connect() async => connectResult;

  @override
  void disconnect() => disconnectCalls++;

  @override
  bool send(String raw) => true;
}

class _BlockingLink implements AprsIsLinkPort {
  @override
  String server = 'rotate.aprs2.net';
  @override
  int port = 14580;
  @override
  String filter = '';
  @override
  String callsign = '';

  final started = Completer<void>();
  final finish = Completer<bool>();
  int disconnectCalls = 0;

  @override
  Future<bool> connect() {
    started.complete();
    return finish.future;
  }

  @override
  void disconnect() => disconnectCalls++;

  @override
  bool send(String raw) => true;
}

class _Controller implements AprsIsControlPort {
  @override
  bool isUp = false;
  @override
  bool connecting = false;
  @override
  bool sourceEnabled = true;
  @override
  String myCall = 'BG7LZQ';
  @override
  String myFullCall = 'BG7LZQ-9';
  @override
  String filterString = 'r/31/121/50';
  @override
  int reconnectAttempt = 0;

  final sent = <String>[];
  final up = <String, bool>{};
  ConnPhase? lastPhase;
  String? mark;
  String? custom;
  bool customLost = false;
  int commitCalls = 0;
  int flushCalls = 0;
  int reconnectCalls = 0;

  @override
  void setConnecting(bool value) => connecting = value;

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    lastPhase = phase;
  }

  @override
  void resetVerified() {}

  @override
  void noteConnected(String filter) {}

  @override
  Future<String?> installMarkPreview() async => mark;

  @override
  bool commitInstallMark(String text) {
    commitCalls++;
    return true;
  }

  @override
  bool sendAprs(String raw) {
    sent.add(raw);
    return true;
  }

  @override
  String defaultStatusFrame() => 'STATUS';

  @override
  String? customStatusFrame() => custom;

  @override
  void setCustomStatusLost(bool value) => customLost = value;

  @override
  void flushPendingTx() => flushCalls++;

  @override
  void updateNotification() {}

  @override
  void scheduleReconnectIfNeeded() => reconnectCalls++;
}

void main() {
  test('connect 成功：发送安装标记、默认状态与自定义状态并刷新待发', () async {
    final c = _Controller()
      ..mark = 'm1'
      ..custom = 'CUSTOM';
    final env = FakeLinkEnvironment();
    final s = AprsIsLinkService(
      link: _Link(),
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
    expect(c.up[DeviceSources.aprsIs], isTrue);
    expect(c.lastPhase, ConnPhase.online);
    expect(c.commitCalls, 1);
    expect(c.flushCalls, 1);
    expect(c.customLost, isFalse);
    expect(c.sent, ['BG7LZQ-9>APALOC,TCPIP*:>m1', 'STATUS', 'CUSTOM']);
  });

  test('connect 失败：进入 retryServer 并按退避记录错误日志', () async {
    final c = _Controller()..reconnectAttempt = 3;
    final env = FakeLinkEnvironment();
    final s = AprsIsLinkService(
      link: _Link()..connectResult = false,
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
    expect(c.up[DeviceSources.aprsIs], isFalse);
    expect(c.lastPhase, ConnPhase.retryServer);
    expect(env.logs.last.$1, LogLevel.error);
    expect(env.logs.last.$3, contains('60 秒后自动重试'));
    expect(c.reconnectCalls, 1);
  });

  test('连接期间来源被关闭：取消连接、不置在线、不排重连', () async {
    final link = _BlockingLink();
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = AprsIsLinkService(
      link: link,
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
    final running = s.connect();
    await link.started.future;
    c.sourceEnabled = false;
    link.finish.complete(true);
    await running;
    expect(link.disconnectCalls, 1);
    expect(c.up[DeviceSources.aprsIs], isFalse);
    expect(c.lastPhase, ConnPhase.manual);
    expect(c.reconnectCalls, 0);
  });

  test('连接超时：断开底层连接、恢复 connecting 并安排重试', () async {
    final link = _BlockingLink();
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = AprsIsLinkService(
      link: link,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
      connectTimeout: const Duration(milliseconds: 20),
    );
    await s.connect().timeout(const Duration(seconds: 2));
    expect(link.disconnectCalls, 1);
    expect(c.connecting, isFalse);
    expect(c.lastPhase, ConnPhase.retryServer);
    expect(c.reconnectCalls, 1);
    expect(env.logs.last.$1, LogLevel.error);
  });

  test('来源已关闭时不会发起连接', () async {
    final link = _BlockingLink();
    final c = _Controller()..sourceEnabled = false;
    final env = FakeLinkEnvironment();
    final s = AprsIsLinkService(
      link: link,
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
    expect(link.started.isCompleted, isFalse);
    expect(c.up[DeviceSources.aprsIs], isNot(isTrue));
    expect(c.reconnectCalls, 0);
  });
}
