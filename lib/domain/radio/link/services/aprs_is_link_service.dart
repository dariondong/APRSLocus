import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../../tnc/conn_phase.dart';
import '../ports/aprs_is_control_port.dart';
import '../ports/aprs_is_link_port.dart';
import '../ports/link_environment.dart';

class AprsIsLinkService {
  AprsIsLinkService({
    required this.link,
    required this.controller,
    required this.env,
    this.connectTimeout = const Duration(seconds: 12),
  });

  static const String srcAprsIs = DeviceSources.aprsIs;

  final AprsIsLinkPort link;
  final AprsIsControlPort controller;
  final LinkEnvironment env;
  final Duration connectTimeout;

  Future<void> connect() async {
    if (!controller.sourceEnabled) return;
    if (controller.isUp || controller.connecting) return;
    controller.setConnecting(true);
    controller.setConnStatus(
      ConnPhase.connectingServer,
      arg: '${link.server}:${link.port}',
    );
    env.log(LogLevel.info, '连接', '正在连接 ${link.server}:${link.port}…');
    env.notify();
    controller.updateNotification();
    link.callsign = controller.myFullCall;
    link.filter = controller.filterString;
    var ok = false;
    String? markText;
    try {
      markText = await controller.installMarkPreview();
      controller.resetVerified();
      ok = await link.connect().timeout(
        connectTimeout,
        onTimeout: () {
          link.disconnect();
          return false;
        },
      );
    } catch (e) {
      env.log(LogLevel.error, '连接', '连接异常：$e');
      ok = false;
    } finally {
      controller.setConnecting(false);
    }
    if (ok && !controller.sourceEnabled) {
      link.disconnect();
      controller.setLinkUp(srcAprsIs, false);
      controller.setConnStatus(ConnPhase.manual);
      env.log(LogLevel.info, '连接', 'APRS-IS 来源已关闭，取消本次连接');
      env.notify();
      controller.updateNotification();
      return;
    }
    controller.setLinkUp(srcAprsIs, ok);
    if (ok) {
      controller.noteConnected(link.filter);
      controller.setConnStatus(ConnPhase.online, arg: controller.myCall);
      env.log(
        LogLevel.info,
        '连接',
        '已连接 · ${controller.myCall} 在线 (过滤: ${controller.filterString})',
      );
      if (markText != null &&
          controller.sendAprs('${controller.myFullCall}>APALOC,TCPIP*:>$markText')) {
        controller.commitInstallMark(markText);
      }
      controller.sendAprs(controller.defaultStatusFrame());
      controller.flushPendingTx();
      final customFrame = controller.customStatusFrame();
      if (customFrame != null) {
        controller.setCustomStatusLost(!controller.sendAprs(customFrame));
      }
    } else {
      final backoff = [8, 16, 32, 60][controller.reconnectAttempt.clamp(0, 3)];
      controller.setConnStatus(ConnPhase.retryServer, seconds: backoff);
      env.log(LogLevel.error, '连接', '连接失败，$backoff 秒后自动重试');
    }
    env.notify();
    controller.updateNotification();
    if (controller.sourceEnabled) controller.scheduleReconnectIfNeeded();
  }
}
