import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/k10_device_port.dart';
import 'package:aprslocus/domain/radio/link/ports/k10_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/k10_link_service.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Device implements K10DevicePort {
  @override
  bool connected = false;
  @override
  bool connecting = false;
  @override
  String? deviceLabel = 'K10-Pro';
  @override
  String lastError = 'err';

  bool connectResult = true;
  String? markedConflict;

  @override
  Future<bool> connect() async {
    connected = connectResult;
    return connectResult;
  }

  @override
  void markConflict(String conflict) => markedConflict = conflict;
}

class _Controller implements K10LinkControlPort {
  @override
  bool disposed = false;
  @override
  bool userDisconnected = false;
  @override
  bool canRetry = false;

  String? conflict;
  final up = <String, bool>{};
  final ended = <String>[];
  int stopCalls = 0;
  int startCalls = 0;

  @override
  Future<String?> guardDeviceConnect(String src) async => conflict;

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void emitSessionEnded(String src) => ended.add(src);

  @override
  void stopReconnect() => stopCalls++;

  @override
  void startReconnect() => startCalls++;

  @override
  void updateNotification() {}
}

void main() {
  test('connect 成功、冲突与失败三条路径', () async {
    final d = _Device();
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = K10LinkService(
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
    c.conflict = 'device-in-use';
    await s.connect();
    expect(d.markedConflict, 'device-in-use');
    expect(c.up[DeviceSources.k10], isFalse);

    c.conflict = null;
    await s.connect();
    expect(c.up[DeviceSources.k10], isTrue);
    expect(env.logs.last.$3, contains('只读接收 APRS'));

    d.connected = false;
    d.connectResult = false;
    await s.connect();
    expect(env.logs.last.$1, LogLevel.warn);
    expect(env.logs.last.$3, contains('连接失败'));
  });

  test('adoptK10Link 与 onClosed 正确管理会话结束与重连', () {
    final c = _Controller()..canRetry = true;
    final env = FakeLinkEnvironment();
    final s = K10LinkService(
      device: _Device(),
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
    s.adoptK10Link(true);
    expect(c.stopCalls, 1);
    s.adoptK10Link(false);
    expect(c.ended, [DeviceSources.k10]);

    s.onClosed();
    expect(c.startCalls, 1);
    expect(env.logs.last.$3, contains('稍后自动重连'));
  });
}
