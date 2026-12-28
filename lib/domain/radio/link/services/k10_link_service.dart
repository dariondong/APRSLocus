import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../ports/k10_device_port.dart';
import '../ports/k10_link_control_port.dart';
import '../ports/link_environment.dart';

class K10LinkService {
  K10LinkService({
    required this.device,
    required this.controller,
    required this.env,
  });

  static const String srcK10 = DeviceSources.k10;

  final K10DevicePort device;
  final K10LinkControlPort controller;
  final LinkEnvironment env;

  void adoptK10Link(bool up) {
    if (up) controller.stopReconnect();
    if (!up) controller.emitSessionEnded(srcK10);
    controller.setLinkUp(srcK10, up);
    env.notify();
    controller.updateNotification();
  }

  void onClosed() {
    if (controller.disposed) return;
    controller.emitSessionEnded(srcK10);
    controller.setLinkUp(srcK10, false);
    final retry = controller.canRetry;
    env.log(
      controller.userDisconnected ? LogLevel.info : LogLevel.warn,
      'K10',
      retry ? 'K10 Pro 链路断开，稍后自动重连' : 'K10 Pro 链路断开',
    );
    env.notify();
    controller.updateNotification();
    if (retry) controller.startReconnect();
  }

  Future<void> connect({bool Function()? allowed}) async {
    if (device.connected || device.connecting) return;
    final conflict = await controller.guardDeviceConnect(srcK10);
    if (controller.disposed ||
        allowed?.call() == false ||
        device.connected ||
        device.connecting)
      return;
    if (conflict != null) {
      device.markConflict(conflict);
      controller.setLinkUp(srcK10, false);
      env.log(LogLevel.warn, 'K10', '设备被其它链路占用，暂时不连接 K10 Pro');
      return;
    }
    final ok = await device.connect();
    if (controller.disposed || device.connecting) return;
    controller.setLinkUp(srcK10, ok);
    if (ok) {
      env.log(
        LogLevel.info,
        'K10',
        '已连接 ${device.deviceLabel ?? ''}，只读接收 APRS',
      );
    } else {
      env.log(LogLevel.warn, 'K10', '连接失败：${device.lastError}');
    }
    env.notify();
  }
}
