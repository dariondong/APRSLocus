import '../../../../model/log_entry.dart';
import '../../../../model/nmea_fix.dart';
import '../../../device/device_sources.dart';
import '../ports/external_fix_port.dart';
import '../ports/link_controller_port.dart';
import '../ports/link_environment.dart';
import '../ports/nmea_gps_device_port.dart';

class NmeaGpsLinkService {
  NmeaGpsLinkService({
    required this.device,
    required this.controller,
    required this.env,
    required this.fixes,
  });

  static const String srcNmeaGps = DeviceSources.nmeaGps;

  final NmeaGpsDevicePort device;
  final LinkControllerPort controller;
  final LinkEnvironment env;
  final ExternalFixPort fixes;

  NmeaFix? _lastFix;

  void resetFix() => _lastFix = null;

  bool get nmeaGpsOn => controller.isSourceEnabled(srcNmeaGps);

  void onChanged() {
    if (controller.disposed) return;
    if (nmeaGpsOn) controller.notifyRx();
  }

  void onFix(NmeaFix fix) {
    if (controller.disposed) return;
    final prev = _lastFix;
    _lastFix = fix;
    final first = fixes.ingest(
          fix.lat,
          fix.lng,
          status: '外接 GPS（蓝牙）',
          altM: fix.altM,
          speedKmh: fix.speedKmh,
          courseDeg: fix.courseDeg,
          prevLat: prev?.lat,
          prevLng: prev?.lng,
          accuracyM: fix.accuracyM ?? 0,
          satellites: fix.satellites,
        );
    if (first || device.fixes == 1) {
      env.log(
        LogLevel.info,
        '外接 GPS',
        '收到定位：${fix.lat.toStringAsFixed(5)}, '
            '${fix.lng.toStringAsFixed(5)}'
            '${fix.satellites == null ? '' : ' · ${fix.satellites} 颗星'}'
            '${fix.accuracyM == null ? '' : ' · ±${fix.accuracyM!.toStringAsFixed(0)}m'}',
      );
    }
  }

  void onClosed() {
    if (controller.disposed) return;
    controller.setLinkUp(srcNmeaGps, false);
    final manual = controller.userDisconnected;
    env.log(
      manual ? LogLevel.info : LogLevel.warn,
      '连接',
      manual ? '已手动断开外接 GPS 链路' : '外接 GPS 链路断开，稍后自动重连',
    );
    env.notify();
    controller.updateNotification();
    if (!manual && device.autoReconnect) {
      controller.scheduleReconnectIfNeeded();
    }
  }

  Future<void> connect(String? owner) async {
    if (device.connected) return;
    if (owner != null && owner != srcNmeaGps) {
      device.markDeviceInUse();
      controller.setLinkUp(srcNmeaGps, false);
      env.log(
        LogLevel.warn,
        '连接',
        '${device.deviceLabel} 正被 ${controller.sourceName(owner)} 占用，'
            '外接 GPS 暂不连接（两条链路同时连会互相抢走接收数据）。',
      );
      env.notify();
      controller.updateNotification();
      return;
    }
    controller.setConnecting(true);
    final name = device.deviceLabel ?? '未绑定设备';
    env.log(LogLevel.info, '连接', '正在连接外接 GPS：$name');
    env.notify();
    controller.updateNotification();
    final ok = await device.connect();
    controller.setConnecting(false);
    controller.setLinkUp(srcNmeaGps, ok);
    if (ok) {
      env.log(LogLevel.info, '连接', '外接 GPS 链路已建立 · $name（只收定位）');
    } else {
      env.log(
        LogLevel.error,
        '连接',
        '外接 GPS 连接失败（${device.lastError}），稍后自动重试',
      );
    }
    env.notify();
    controller.updateNotification();
    if (controller.isSourceEnabled(srcNmeaGps)) controller.scheduleReconnectIfNeeded();
  }
}
