import 'package:aprslocus/domain/radio/link/ports/box_device_port.dart';
import 'package:aprslocus/domain/radio/link/ports/box_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_controller_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/box_link_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Device implements BoxDevicePort {
  @override
  bool connected = false;

  @override
  String? deviceLabel = 'Box-1';

  @override
  String lastError = '';

  bool connectOk = true;
  int connectCalls = 0;
  int loadCalls = 0;

  @override
  Future<bool> connect() async {
    connectCalls++;
    connected = connectOk;
    return connectOk;
  }

  @override
  Future<void> load() async => loadCalls++;
}

class _Control implements BoxLinkControlPort {
  @override
  bool boxOn = true;

  String? conflict;
  final guarded = <String>[];

  @override
  Future<String?> guardDeviceConnect(String src) async {
    guarded.add(src);
    return conflict;
  }
}

class _Controller implements LinkControllerPort {
  @override
  bool userDisconnected = false;

  @override
  bool disposed = false;

  final enabled = <String>{};
  final up = <String, bool>{};
  var connecting = false;
  var reconnect = 0;
  var updates = 0;
  var rx = 0;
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
}

BoxLinkService buildService({
  _Device? device,
  _Control? control,
  _Controller? controller,
  FakeLinkEnvironment? env,
}) {
  final e = env ?? FakeLinkEnvironment();
  return BoxLinkService(
    device: device ?? _Device(),
    control: control ?? _Control(),
    controller: controller ?? _Controller(),
    env: LinkEnvironment(
      l10n: e.l10n,
      log: e.log,
      persist: e.persist,
      notify: e.notify,
      notifyRx: e.notifyRx,
      reloadUi: e.reloadUi,
    ),
  );
}

void main() {
  test('connect 成功：guard 收到 srcBox，连接后 setLinkUp 且不额外通知', () async {
    final device = _Device();
    final control = _Control();
    final controller = _Controller();
    final env = FakeLinkEnvironment();
    final s = buildService(
      device: device,
      control: control,
      controller: controller,
      env: env,
    );

    await s.connect();

    expect(control.guarded, [BoxLinkService.srcBox]);
    expect(device.connectCalls, 1);
    expect(controller.up[BoxLinkService.srcBox], isTrue);
    expect(env.logs.length, 1);
    expect(env.logs.single.$1.name, 'info');
    expect(env.logs.single.$2, '盒子');
    expect(env.logs.single.$3, '已连接 Box-1');
    expect(env.notifyCalls, 0);
    expect(controller.updates, 0);
  });

  test('设备冲突：写 lastError 并记 warn，不调用 connect 与 setLinkUp', () async {
    final device = _Device();
    final control = _Control()..conflict = 'device-in-use';
    final controller = _Controller();
    final env = FakeLinkEnvironment();
    final s = buildService(
      device: device,
      control: control,
      controller: controller,
      env: env,
    );

    await s.connect();

    expect(control.guarded, [BoxLinkService.srcBox]);
    expect(device.connectCalls, 0);
    expect(device.lastError, 'device-in-use');
    expect(controller.up, isEmpty);
    expect(env.logs.single.$1.name, 'warn');
    expect(env.logs.single.$2, '盒子');
    expect(env.logs.single.$3, '设备被别的链路占用，盒子暂不连接。');
  });

  test('connect 失败：只 setLinkUp(false)，不记成功日志', () async {
    final device = _Device()..connectOk = false;
    final controller = _Controller();
    final env = FakeLinkEnvironment();
    final s = buildService(device: device, controller: controller, env: env);

    await s.connect();

    expect(device.connectCalls, 1);
    expect(controller.up[BoxLinkService.srcBox], isFalse);
    expect(env.logs, isEmpty);
    expect(env.notifyCalls, 0);
  });

  test('已连接时直接返回，不 guard 也不 connect', () async {
    final device = _Device()..connected = true;
    final control = _Control();
    final s = buildService(device: device, control: control);

    await s.connect();

    expect(control.guarded, isEmpty);
    expect(device.connectCalls, 0);
  });

  test('adoptBoxLink 只 setLinkUp 加一次通知', () {
    final controller = _Controller();
    final env = FakeLinkEnvironment();
    final s = buildService(controller: controller, env: env);

    s.adoptBoxLink(true);
    expect(controller.up[BoxLinkService.srcBox], isTrue);
    expect(env.notifyCalls, 1);
    expect(controller.updates, 0);

    s.adoptBoxLink(false);
    expect(controller.up[BoxLinkService.srcBox], isFalse);
    expect(env.notifyCalls, 2);
  });

  test('boxOn 来自控制端口的 box config enabled', () {
    final control = _Control();
    final s = buildService(control: control);
    expect(s.boxOn, isTrue);
    control.boxOn = false;
    expect(s.boxOn, isFalse);
  });

  test('load 委托设备端口', () async {
    final device = _Device();
    final s = buildService(device: device);

    await s.load();

    expect(device.loadCalls, 1);
  });
}
