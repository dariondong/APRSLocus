import 'package:aprslocus/domain/radio/link/ports/external_fix_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_controller_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/ports/nmea_gps_device_port.dart';
import 'package:aprslocus/domain/radio/link/services/nmea_gps_link_service.dart';
import 'package:aprslocus/model/nmea_fix.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Device implements NmeaGpsDevicePort {
  @override
  bool connected = false;

  @override
  String? deviceId = 'dev-1';

  @override
  String? deviceLabel = 'GPS-1';

  @override
  String lastError = '';

  @override
  int fixes = 0;

  @override
  bool autoReconnect = true;

  bool connectOk = true;
  int connectCalls = 0;
  int inUseCalls = 0;

  @override
  Future<bool> connect() async {
    connectCalls++;
    connected = connectOk;
    return connectOk;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  void markDeviceInUse() {
    inUseCalls++;
    lastError = 'device-in-use';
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

class _FixPort implements ExternalFixPort {
  final calls = <(double, double)>[];
  final prevs = <(double?, double?)>[];
  bool result = false;

  @override
  bool ingest(
    double lat,
    double lng, {
    required String status,
    double? altM,
    double? speedKmh,
    double? courseDeg,
    double? prevLat,
    double? prevLng,
    int? hr,
    double accuracyM = 0,
    int? satellites,
  }) {
    calls.add((lat, lng));
    prevs.add((prevLat, prevLng));
    return result;
  }
}

NmeaGpsLinkService buildService({
  _Device? device,
  _Controller? controller,
  FakeLinkEnvironment? env,
  _FixPort? fixPort,
}) {
  final e = env ?? FakeLinkEnvironment();
  return NmeaGpsLinkService(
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
    fixes: fixPort ?? _FixPort(),
  );
}

NmeaFix fixAt(double lat, double lng) => NmeaFix(
      at: DateTime(2026, 12, 19),
      lat: lat,
      lng: lng,
      source: 'nmea',
      raw: '\$GPGGA',
      satellites: 8,
      accuracyM: 2.5,
    );

void main() {
  test('收到定位走入库端口，首帧或来自修复端口的首个结果才记日志', () {
    final device = _Device();
    final fixPort = _FixPort()..result = true;
    final env = FakeLinkEnvironment();
    final s = buildService(device: device, fixPort: fixPort, env: env);
    s.onFix(fixAt(31.2, 121.5));
    expect(fixPort.calls, [(31.2, 121.5)]);
    expect(env.logs.single.$2, '外接 GPS');
    expect(env.logs.single.$3, contains('收到定位'));

    env.logs.clear();
    fixPort.result = false;
    device.fixes = 1;
    s.onFix(fixAt(31.25, 121.55));
    expect(env.logs.single.$2, '外接 GPS');
    expect(env.logs.single.$3, contains('收到定位'));

    env.logs.clear();
    device.fixes = 2;
    s.onFix(fixAt(31.3, 121.6));
    expect(env.logs, isEmpty);
  });

  test('fix 的 prev 坐标来自上一帧', () {
    final fixPort = _FixPort();
    final s = buildService(fixPort: fixPort);
    s.onFix(fixAt(31.2, 121.5));
    s.onFix(fixAt(31.3, 121.6));
    expect(fixPort.calls.length, 2);
    expect(fixPort.prevs, [(null, null), (31.2, 121.5)]);
  });

  test('onChanged 仅在来源启用且未销毁时通知接收侧', () {
    final c = _Controller();
    final s = buildService(controller: c);
    s.onChanged();
    expect(c.rx, 0);
    c.enabled.add(NmeaGpsLinkService.srcNmeaGps);
    s.onChanged();
    expect(c.rx, 1);
    c.disposed = true;
    s.onChanged();
    expect(c.rx, 1);
  });

  test('closed 区分手动与自动重连', () {
    final c = _Controller();
    final d = _Device();
    final env = FakeLinkEnvironment();
    final s = buildService(device: d, controller: c, env: env);
    s.onClosed();
    expect(c.up[NmeaGpsLinkService.srcNmeaGps], isFalse);
    expect(c.reconnect, 1);
    expect(env.logs.single.$1.name, 'warn');

    c.reconnect = 0;
    env.logs.clear();
    c.userDisconnected = true;
    s.onClosed();
    expect(c.reconnect, 0);
    expect(env.logs.single.$1.name, 'info');
  });

  test('连接成功/失败/设备占用三条路径', () async {
    final c = _Controller();
    c.enabled.add(NmeaGpsLinkService.srcNmeaGps);
    final d = _Device();
    final env = FakeLinkEnvironment();
    final s = buildService(device: d, controller: c, env: env);

    await s.connect('tnc');
    expect(d.inUseCalls, 1);
    expect(d.connectCalls, 0);
    expect(c.up[NmeaGpsLinkService.srcNmeaGps], isFalse);

    await s.connect(null);
    expect(d.connectCalls, 1);
    expect(c.up[NmeaGpsLinkService.srcNmeaGps], isTrue);
    expect(c.reconnect, 1);

    d.connectOk = false;
    d.connected = false;
    await s.connect(null);
    expect(env.logs.last.$1.name, 'error');
  });

  test('resetFix 清空上一帧，下一帧不再带旧 prev', () {
    final fixPort = _FixPort();
    final s = buildService(fixPort: fixPort);
    s.onFix(fixAt(31.2, 121.5));
    s.resetFix();
    s.onFix(fixAt(31.3, 121.6));
    expect(fixPort.calls.length, 2);
    expect(fixPort.prevs, [(null, null), (null, null)]);
  });
}
