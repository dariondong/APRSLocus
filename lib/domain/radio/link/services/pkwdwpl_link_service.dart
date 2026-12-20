import '../../../../model/device/pkwdwpl_config.dart';
import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../../tnc/conn_phase.dart';
import '../ports/link_environment.dart';
import '../ports/pkwdwpl_device_port.dart';
import '../ports/pkwdwpl_link_control_port.dart';

class PkwdwplLinkService {
  PkwdwplLinkService({
    required this.device,
    required this.controller,
    required this.env,
    required this.waypoints,
  });

  static const String srcPkwdwpl = DeviceSources.pkwdwpl;

  final PkwdwplDevicePort device;
  final PkwdwplLinkControlPort controller;
  final LinkEnvironment env;
  final WaypointSinkPort waypoints;

  bool get pkwdwplOn => controller.isSourceEnabled(srcPkwdwpl);

  void onChanged() {
    if (controller.disposed) return;
    if (pkwdwplOn) controller.notifyRx();
  }

  void onFix(PkwdwplFix fix) {
    if (controller.disposed) return;
    waypoints.add(fix);
  }

  void onClosed() {
    if (controller.disposed) return;
    controller.setLinkUp(srcPkwdwpl, false);
    final manual = controller.userDisconnected;
    env.log(
      manual ? LogLevel.info : LogLevel.warn,
      '连接',
      manual ? '已手动断开航点链路' : '航点链路断开，稍后自动重连',
    );
    env.notify();
    controller.updateNotification();
    if (!manual && device.autoReconnect) {
      controller.scheduleReconnectIfNeeded();
    }
  }

  Future<void> connect() async {
    if (controller.tncPkwdwplConflict) {
      device.markDeviceInUse();
      controller.setLinkUp(srcPkwdwpl, false);
      env.log(
        LogLevel.warn,
        '连接',
        '航点链路与 TNC 绑定了同一台设备（${controller.tncDeviceLabel}），已拒绝连接：'
            '两条链路同时连会互相抢走接收数据（发送正常、收不到报文）。'
            '请到设备页给航点链路换一台设备。',
      );
      env.notify();
      controller.updateNotification();
      return;
    }
    controller.setConnecting(true);
    final name = device.deviceLabel ?? '未绑定设备';
    controller.setConnStatus(ConnPhase.connectingPkwdwpl, arg: name);
    env.log(LogLevel.info, '连接', '正在连接航点链路：$name');
    env.notify();
    controller.updateNotification();
    final ok = await device.connect();
    controller.setConnecting(false);
    controller.setLinkUp(srcPkwdwpl, ok);
    if (ok) {
      controller.noteConnected();
      controller.setConnStatus(ConnPhase.pkwdwplConnected, arg: name);
      env.log(LogLevel.info, '连接', '航点链路已建立 · $name（只收不发）');
    } else {
      env.log(LogLevel.error, '连接', '航点连接失败（${device.lastError}），稍后自动重试');
    }
    env.notify();
    controller.updateNotification();
    if (controller.isSourceEnabled(srcPkwdwpl)) controller.scheduleReconnectIfNeeded();
  }

  Future<void> load() => device.load();
}
