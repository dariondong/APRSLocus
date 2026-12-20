import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../../tnc/conn_phase.dart';
import '../ports/audio_device_port.dart';
import '../ports/audio_link_control_port.dart';
import '../ports/link_environment.dart';

class AudioLinkService {
  AudioLinkService({
    required this.device,
    required this.controller,
    required this.env,
  });

  static const String srcAudio = DeviceSources.audio;

  final AudioDevicePort device;
  final AudioLinkControlPort controller;
  final LinkEnvironment env;

  void onClosed() {
    if (controller.disposed) return;
    controller.emitSessionEnded(srcAudio);
    controller.setLinkUp(srcAudio, false);
    if (!controller.usingAudio && !controller.multiSource) return;
    final manual = controller.userDisconnected;
    controller.setConnStatus(
      manual ? ConnPhase.manual : ConnPhase.linkLostAudio,
      seconds: 8,
    );
    env.log(
      manual ? LogLevel.info : LogLevel.warn,
      '连接',
      manual ? '已手动断开音频链路' : '音频采集被中断，稍后自动重连',
    );
    env.notify();
    controller.updateNotification();
    if (!manual && device.autoReconnect) {
      controller.scheduleReconnect();
    }
  }

  Future<void> connect() async {
    final isIcom = device.isIcomLan;
    final radioName = device.icomModelId;
    controller.setConnecting(true);
    controller.setConnStatus(
      ConnPhase.connectingAudio,
      arg: isIcom ? '$radioName 直连' : device.backendName,
    );
    env.log(
      LogLevel.info,
      '连接',
      isIcom
          ? '正在连接 $radioName 电台（${device.icomHost.isNotEmpty ? device.icomHost : "未配IP"}）…'
          : '正在打开音频采集（${device.backendName}）…',
    );
    env.notify();
    controller.updateNotification();
    final ok = await device.connect();
    controller.setConnecting(false);
    controller.setLinkUp(srcAudio, ok);
    if (ok) {
      controller.noteConnected();
      final rate = device.sampleRate;
      controller.setConnStatus(
        ConnPhase.audioConnected,
        arg: isIcom ? '$radioName 直连' : '${rate}Hz',
      );
      env.log(
        LogLevel.info,
        '连接',
        isIcom
            ? '$radioName 直连链路已建立（${device.icomHost}:${device.icomControlPort}）'
            : '音频链路已建立 · AFSK 1200 @${rate}Hz（${device.backendName}）',
      );
      controller.flushPendingTx();
      if (controller.beaconEnabled && !device.rfBeacon) {
        env.log(
          LogLevel.warn,
          '信标',
          '${isIcom ? radioName : "音频"}模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）',
        );
      }
    } else {
      final backoff = [8, 16, 32, 60][controller.reconnectAttempt.clamp(0, 3)];
      controller.setConnStatus(
        ConnPhase.retryAudio,
        arg: device.lastError,
        seconds: backoff,
      );
      env.log(
        LogLevel.error,
        '连接',
        isIcom
            ? '$radioName 连接失败（${device.lastError}），$backoff 秒后自动重试'
            : '音频链路打开失败（${device.lastError}），$backoff 秒后自动重试',
      );
    }
    env.notify();
    controller.updateNotification();
    if (controller.isSourceEnabled(srcAudio)) controller.scheduleReconnectIfNeeded();
  }

  Future<void> load() => device.load();
}
