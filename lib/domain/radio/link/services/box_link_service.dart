import '../../../../model/log_entry.dart';
import '../../../device/device_sources.dart';
import '../ports/box_device_port.dart';
import '../ports/box_link_control_port.dart';
import '../ports/link_controller_port.dart';
import '../ports/link_environment.dart';

class BoxLinkService {
  BoxLinkService({
    required this.device,
    required this.control,
    required this.controller,
    required this.env,
  });

  static const String srcBox = DeviceSources.box;

  final BoxDevicePort device;
  final BoxLinkControlPort control;
  final LinkControllerPort controller;
  final LinkEnvironment env;

  bool get boxOn => control.boxOn;

  void adoptBoxLink(bool up) {
    controller.setLinkUp(srcBox, up);
    env.notify();
  }

  Future<void> connect() async {
    if (device.connected) return;
    final conflict = await control.guardDeviceConnect(srcBox);
    if (conflict != null) {
      device.lastError = conflict;
      env.log(LogLevel.warn, '盒子', '设备被别的链路占用，盒子暂不连接。');
      return;
    }
    final ok = await device.connect();
    controller.setLinkUp(srcBox, ok);
    if (ok) {
      env.log(LogLevel.info, '盒子', '已连接 ${device.deviceLabel ?? ''}');
    }
  }

  Future<void> load() async {
    await device.load();
  }
}
