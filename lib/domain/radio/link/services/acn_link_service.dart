import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../../../services/clock.dart';
import '../ports/acn_link_control_port.dart';
import '../ports/acn_link_port.dart';
import '../ports/link_environment.dart';

class AcnLinkService {
  AcnLinkService({
    required this.link,
    required this.controller,
    required this.env,
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  static const String srcAcn = DeviceSources.acn;

  final AcnLinkPort link;
  final AcnLinkControlPort controller;
  final LinkEnvironment env;
  final Clock _clock;

  bool _connecting = false;
  bool _confWarned = false;
  int _attempt = 0;
  DateTime? retryAt;

  bool get connecting => _connecting;

  int get attempt => _attempt;

  void resetState() {
    _connecting = false;
    _confWarned = false;
    _attempt = 0;
    retryAt = null;
  }

  Future<void> connect() async {
    if (controller.isWeb) return;
    if (!controller.acnOn ||
        link.connected ||
        _connecting ||
        controller.disposed) {
      return;
    }
    if (controller.userDisconnected) return;
    final host = controller.acnServer.trim();
    if (host.isEmpty || controller.acnPort <= 0) {
      if (!_confWarned) {
        _confWarned = true;
        env.log(LogLevel.error, 'APRSNETCN', '没有填服务器地址，先填好再连');
        env.notify();
      }
      return;
    }
    _confWarned = false;
    _connecting = true;
    controller.clearAcnLogin();
    env.log(LogLevel.info, 'APRSNETCN', '正在连接 $host:${controller.acnPort}…');
    env.notify();
    link.server = host;
    link.port = controller.acnPort;
    link.callsign = controller.myFullCall;
    link.passcode = controller.acnPasscode.trim().isEmpty
        ? controller.aprsPasscode
        : controller.acnPasscode.trim();
    link.account = controller.acnAccount.trim();
    link.password = controller.acnPassword;
    link.filter = controller.filterString;
    final markText = await controller.installMarkPreview();
    final ok = await link.connect();
    _connecting = false;
    controller.setLinkUp(srcAcn, ok);
    if (ok) {
      _attempt = 0;
      retryAt = null;
      controller.cancelRetryTimer();
      env.log(LogLevel.info, 'APRSNETCN', '第二条链路已连接');
      if (markText != null &&
          link.send('${controller.myFullCall}>APALOC,TCPIP*:>$markText')) {
        controller.commitInstallMark(markText);
      }
    } else {
      env.log(LogLevel.error, 'APRSNETCN', '连接失败，稍后重试');
      scheduleRetry();
    }
    env.notify();
  }

  void scheduleRetry() {
    if (!controller.acnOn ||
        controller.userDisconnected ||
        controller.disposed) {
      return;
    }
    final backoff = [8, 16, 32, 60][_attempt.clamp(0, 3)];
    _attempt++;
    retryAt = _clock.now().add(Duration(seconds: backoff));
    controller.armRetryTimer();
  }

  void drop() {
    controller.setLinkUp(srcAcn, false);
    controller.clearAcnLogin();
    retryAt = null;
    _attempt = 0;
    controller.cancelRetryTimer();
    link.disconnect();
  }
}
