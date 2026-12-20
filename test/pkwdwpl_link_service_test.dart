import 'package:aprslocus/domain/radio/link/ports/link_controller_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/ports/pkwdwpl_device_port.dart';
import 'package:aprslocus/domain/radio/link/ports/pkwdwpl_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/services/pkwdwpl_link_service.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/model/device/pkwdwpl_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Device implements PkwdwplDevicePort {
  @override
  bool connected = false;

  @override
  String? deviceLabel = 'WPL-1';

  @override
  String lastError = '';

  @override
  bool autoReconnect = true;

  bool connectOk = true;
  int connectCalls = 0;
  int inUseCalls = 0;
  int loadCalls = 0;

  @override
  Future<bool> connect() async {
    connectCalls++;
    connected = connectOk;
    if (!connectOk) lastError = 'open-failed';
    return connectOk;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  void markDeviceInUse() {
    inUseCalls++;
    lastError = 'device-in-use';
  }

  @override
  Future<void> load() async => loadCalls++;
}

class _Controller implements PkwdwplLinkControlPort {
  @override
  bool userDisconnected = false;

  @override
  bool disposed = false;

  @override
  bool tncPkwdwplConflict = false;

  @override
  String? tncDeviceLabel = 'TNC-1';

  final enabled = <String>{};
  final up = <String, bool>{};
  final phases = <(ConnPhase, String?)>[];
  var connecting = false;
  var reconnect = 0;
  var updates = 0;
  var rx = 0;
  var noted = 0;
  final names = <String>[];

  @override
  bool isSourceEnabled(String src) => enabled.contains(src);

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void setConnecting(bool value) => connecting = value;

  @override
  void scheduleReconnectIfNeeded() => reconnect++;

  @override
  void updateNotification() => updates++;

  @override
  void notifyRx() => rx++;

  @override
  String sourceName(String src) {
    names.add(src);
    return '其它来源';
  }

  @override
  void setConnStatus(ConnPhase phase, {String arg = ''}) {
    phases.add((phase, arg));
  }

  @override
  void noteConnected() {
    noted++;
    userDisconnected = false;
  }
}

class _Waypoints implements WaypointSinkPort {
  final fixes = <PkwdwplFix>[];

  @override
  void add(PkwdwplFix fix) => fixes.add(fix);
}

PkwdwplLinkService buildService({
  _Device? device,
  _Controller? controller,
  FakeLinkEnvironment? env,
  _Waypoints? waypoints,
}) {
  final e = env ?? FakeLinkEnvironment();
  return PkwdwplLinkService(
    device: device ?? _Device(),
    controller: controller ?? _Controller(),
    env: LinkEnvironment(
      l10n: e.l10n,
      log: e.log,
      persist: e.persist,
      notify: e.notify,
      notifyRx: e.notifyRx,
      reloadUi: e.reloadUi,
    ),
    waypoints: waypoints ?? _Waypoints(),
  );
}

PkwdwplFix waypointAt(double lat, double lng) => PkwdwplFix(
  raw: r'$PKWDWPL',
  callsign: 'N0CALL',
  latitude: lat,
  longitude: lng,
  icon: '/',
  statusRaw: 'test',
  utcTime: '120000',
  utcDate: '190426',
  receivedAt: DateTime(2026, 12, 19),
);

void main() {
  test('连接成功保留连接态文案、ConnPhase 与通知次数', () async {
    final c = _Controller();
    c.enabled.add(PkwdwplLinkService.srcPkwdwpl);
    final d = _Device();
    final env = FakeLinkEnvironment();
    final s = buildService(device: d, controller: c, env: env);

    await s.connect();

    expect(d.connectCalls, 1);
    expect(d.inUseCalls, 0);
    expect(c.connecting, isFalse);
    expect(c.up[PkwdwplLinkService.srcPkwdwpl], isTrue);
    expect(c.noted, 1);
    expect(c.phases, [
      (ConnPhase.connectingPkwdwpl, 'WPL-1'),
      (ConnPhase.pkwdwplConnected, 'WPL-1'),
    ]);
    expect(env.logs.map((e) => e.$3), [
      '正在连接航点链路：WPL-1',
      '航点链路已建立 · WPL-1（只收不发）',
    ]);
    expect(env.notifyCalls, 2);
    expect(c.updates, 2);
    expect(c.reconnect, 1);
  });

  test('TNC 设备冲突拒绝连接并写入 device-in-use', () async {
    final c = _Controller()..tncPkwdwplConflict = true;
    final d = _Device();
    final env = FakeLinkEnvironment();
    final s = buildService(device: d, controller: c, env: env);

    await s.connect();

    expect(d.inUseCalls, 1);
    expect(d.connectCalls, 0);
    expect(d.lastError, 'device-in-use');
    expect(c.up[PkwdwplLinkService.srcPkwdwpl], isFalse);
    expect(c.connecting, isFalse);
    expect(c.phases, isEmpty);
    expect(env.logs.single.$1.name, 'warn');
    expect(
      env.logs.single.$3,
      '航点链路与 TNC 绑定了同一台设备（TNC-1），已拒绝连接：'
      '两条链路同时连会互相抢走接收数据（发送正常、收不到报文）。'
      '请到设备页给航点链路换一台设备。',
    );
    expect(env.notifyCalls, 1);
    expect(c.updates, 1);
    expect(c.reconnect, 0);
  });

  test('连接失败保留 lastError 文案并触发重连', () async {
    final c = _Controller();
    c.enabled.add(PkwdwplLinkService.srcPkwdwpl);
    final d = _Device()..connectOk = false;
    final env = FakeLinkEnvironment();
    final s = buildService(device: d, controller: c, env: env);

    await s.connect();

    expect(c.up[PkwdwplLinkService.srcPkwdwpl], isFalse);
    expect(c.noted, 0);
    expect(env.logs.last.$1.name, 'error');
    expect(env.logs.last.$3, '航点连接失败（open-failed），稍后自动重试');
    expect(c.phases.length, 1);
    expect(c.reconnect, 1);
  });

  test('onChanged 仅在来源启用且未销毁时通知接收侧', () {
    final c = _Controller();
    final s = buildService(controller: c);
    s.onChanged();
    expect(c.rx, 0);
    c.enabled.add(PkwdwplLinkService.srcPkwdwpl);
    s.onChanged();
    expect(c.rx, 1);
    c.disposed = true;
    s.onChanged();
    expect(c.rx, 1);
  });

  test('fix 经 waypoint 端口汇出，销毁后不再汇出', () {
    final c = _Controller();
    final w = _Waypoints();
    final s = buildService(controller: c, waypoints: w);
    s.onFix(waypointAt(31.2, 121.5));
    expect(w.fixes.length, 1);
    expect(w.fixes.single.latitude, 31.2);
    c.disposed = true;
    s.onFix(waypointAt(31.3, 121.6));
    expect(w.fixes.length, 1);
  });

  test('closed 区分手动与自动重连', () {
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = buildService(controller: c, env: env);
    s.onClosed();
    expect(c.up[PkwdwplLinkService.srcPkwdwpl], isFalse);
    expect(c.reconnect, 1);
    expect(env.logs.single.$1.name, 'warn');
    expect(env.logs.single.$3, '航点链路断开，稍后自动重连');

    c.reconnect = 0;
    env.logs.clear();
    c.userDisconnected = true;
    s.onClosed();
    expect(c.reconnect, 0);
    expect(env.logs.single.$1.name, 'info');
    expect(env.logs.single.$3, '已手动断开航点链路');
  });

  test('关闭自动重连后 closed 不再触发重连', () {
    final c = _Controller();
    final d = _Device()..autoReconnect = false;
    final s = buildService(device: d, controller: c);
    s.onClosed();
    expect(c.reconnect, 0);
  });

  test('load 委托设备端口', () async {
    final d = _Device();
    final s = buildService(device: d);
    await s.load();
    expect(d.loadCalls, 1);
  });
}
