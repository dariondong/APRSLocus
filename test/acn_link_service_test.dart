import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/acn_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/ports/acn_link_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/acn_link_service.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';
import 'support/fakes/fake_timers.dart';

class _Link implements AcnLinkPort {
  @override
  bool connected = false;
  @override
  String server = '';
  @override
  int port = 0;
  @override
  String callsign = '';
  @override
  String passcode = '';
  @override
  String account = '';
  @override
  String password = '';
  @override
  String filter = '';

  bool connectResult = true;
  int disconnectCalls = 0;
  final sent = <String>[];

  @override
  Future<bool> connect() async {
    connected = connectResult;
    return connectResult;
  }

  @override
  bool send(String raw) {
    sent.add(raw);
    return true;
  }

  @override
  void disconnect() {
    disconnectCalls++;
    connected = false;
  }
}

class _Controller implements AcnLinkControlPort {
  @override
  bool isWeb = false;
  @override
  bool acnOn = true;
  @override
  bool disposed = false;
  @override
  bool userDisconnected = false;
  @override
  String acnServer = 'aprs.cn';
  @override
  int acnPort = 14580;
  @override
  String acnPasscode = '';
  @override
  String aprsPasscode = '12345';
  @override
  String acnAccount = 'user';
  @override
  String acnPassword = 'pw';
  @override
  String myFullCall = 'BG7LZQ-9';
  @override
  String filterString = 'r/31/121/50';

  final up = <String, bool>{};
  int cancelCalls = 0;
  int armCalls = 0;
  int commitCalls = 0;
  String? mark;

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void clearAcnLogin() {}

  @override
  void cancelRetryTimer() => cancelCalls++;

  @override
  void armRetryTimer() => armCalls++;

  @override
  Future<String?> installMarkPreview() async => mark;

  @override
  bool commitInstallMark(String text) {
    commitCalls++;
    return true;
  }
}

void main() {
  test('connect 成功：缺省 passcode 回退 aprsPasscode 并发送安装标记', () async {
    final link = _Link();
    final c = _Controller()..mark = 'mark1';
    final env = FakeLinkEnvironment();
    final s = AcnLinkService(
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
    expect(c.up[DeviceSources.acn], isTrue);
    expect(link.passcode, '12345');
    expect(link.sent, ['BG7LZQ-9>APALOC,TCPIP*:>mark1']);
    expect(c.commitCalls, 1);
    expect(c.cancelCalls, 1);
  });

  test('空地址仅告警一次；失败进入指数退避重连', () async {
    final link = _Link()..connectResult = false;
    final c = _Controller()..acnServer = ' ';
    final env = FakeLinkEnvironment();
    final clock = FakeClock();
    final s = AcnLinkService(
      link: link,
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
    await s.connect();
    await s.connect();
    expect(env.logs.where((l) => l.$1 == LogLevel.error).length, 1);

    c.acnServer = 'aprs.cn';
    await s.connect();
    expect(c.up[DeviceSources.acn], isFalse);
    expect(c.armCalls, 1);
    expect(s.attempt, 1);
    expect(s.retryAt, clock.now().add(const Duration(seconds: 8)));

    s.drop();
    expect(link.disconnectCalls, 1);
    expect(s.attempt, 0);
    expect(s.retryAt, isNull);
  });
}
