import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../../../services/clock.dart';
import '../../tnc/conn_phase.dart';
import '../ports/link_environment.dart';
import '../ports/tnc_device_port.dart';
import '../ports/tnc_link_control_port.dart';

class TncLinkService {
  TncLinkService({
    required this.device,
    required this.controller,
    required this.env,
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  static const String srcTnc = DeviceSources.tnc;

  final TncDevicePort device;
  final TncLinkControlPort controller;
  final LinkEnvironment env;
  final Clock _clock;

  void onClosed() {
    if (controller.disposed) return;
    controller.emitSessionEnded(srcTnc);
    controller.setLinkUp(srcTnc, false);
    final manual = controller.userDisconnected;
    final bannerRelevant = controller.usingTnc || controller.multiSource;
    if (bannerRelevant) {
      controller.setConnStatus(
        manual ? ConnPhase.manual : ConnPhase.linkLostTnc,
        seconds: 8,
      );
      env.log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开 TNC' : 'TNC 链路断开，稍后自动重连',
      );
    } else if (!manual) {
      env.log(LogLevel.warn, '连接', 'TNC 链路断开（当前不是发射来源），稍后自动重连');
    }
    final ack = device.lastTxAckAt;
    if (!manual && ack != null) {
      final gap = _clock.now().difference(ack);
      if (gap.inSeconds <= 5) {
        env.log(
          LogLevel.warn,
          '连接',
          '链路在发射后 ${gap.inMilliseconds}ms 断开'
              '（累计发 ${device.txFrames} 帧 / 确认写出 ${device.txAckedBytes} 字节'
              '${device.txErrors > 0 ? ' / 写失败 ${device.txErrors} 次' : ''}'
              '${device.lastTxError.isEmpty ? '' : ' / 最后错误：${device.lastTxError}'}）',
        );
      }
    }
    env.notify();
    controller.updateNotification();
    if (!manual && device.autoReconnect) {
      controller.scheduleReconnect();
    }
  }

  Future<void> connect() async {
    if (controller.tncPkwdwplConflict) {
      env.log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${device.deviceLabel}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await controller.preemptPkwdwpl();
    }
    controller.setConnecting(true);
    final name = device.deviceLabel ?? '未绑定设备';
    controller.setConnStatus(ConnPhase.connectingTnc, arg: name);
    env.log(LogLevel.info, '连接', '正在连接 TNC：$name');
    env.notify();
    controller.updateNotification();
    final ok = await device.connect();
    controller.setConnecting(false);
    controller.setLinkUp(srcTnc, ok);
    if (ok) {
      controller.noteConnected();
      controller.setConnStatus(ConnPhase.tncConnected, arg: name);
      env.log(LogLevel.info, '连接', 'TNC 已连接 · $name（KISS 参数已下发）');
      controller.flushPendingTx();
      if (controller.beaconEnabled && !device.rfBeacon) {
        env.log(
          LogLevel.warn,
          '信标',
          'TNC 模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）',
        );
      }
    } else {
      final backoff = [8, 16, 32, 60][controller.reconnectAttempt.clamp(0, 3)];
      controller.setConnStatus(
        ConnPhase.retryTnc,
        arg: device.lastError,
        seconds: backoff,
      );
      env.log(
        LogLevel.error,
        '连接',
        'TNC 连接失败（${device.lastError}），$backoff 秒后自动重试',
      );
    }
    env.notify();
    controller.updateNotification();
    if (controller.isSourceEnabled(srcTnc)) controller.scheduleReconnectIfNeeded();
  }

  Future<void> load() => device.load();
}
