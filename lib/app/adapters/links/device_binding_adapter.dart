import '../../../data/devices/box_link.dart';
import '../../../data/devices/k10/k10_link.dart';
import '../../../data/devices/nmea_gps_link.dart';
import '../../../data/devices/pkwdwpl_link.dart';
import '../../../data/devices/tnc_link.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link/ports/device_binding_port.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../model/log_entry.dart';

class DeviceBindingAdapter implements DeviceBindingPort {
  DeviceBindingAdapter({
    required this.tnc,
    required this.pkwdwpl,
    required this.nmeaGps,
    required this.box,
    required this.k10,
    required this.log,
    required this.notify,
    required this.setLinkUp,
    required this.sourceName,
    required this.normalizeSrc,
    this.onAdoptDeviceLink,
    this.onReloadUi,
    this.onSetConnStatus,
  });

  final TncLink tnc;
  final PkwdwplLink pkwdwpl;
  final NmeaGpsLink nmeaGps;
  final BoxLink box;
  final K10Link k10;

  final void Function(LogLevel level, String source, String message) log;
  final void Function() notify;
  final void Function(String src, bool up) setLinkUp;
  final String Function(String src) sourceName;
  final String Function(String src) normalizeSrc;
  final void Function(String src, bool up)? onAdoptDeviceLink;
  final void Function()? onReloadUi;
  final void Function(ConnPhase phase, {String arg, int seconds})?
      onSetConnStatus;

  String? _targetDeviceId(String src) {
    switch (src) {
      case DeviceSources.tnc:
        return tnc.device?.id;
      case DeviceSources.pkwdwpl:
        return pkwdwpl.device?.id;
      case DeviceSources.nmeaGps:
        return nmeaGps.device?.id;
      case DeviceSources.box:
        return box.device?.id;
      case DeviceSources.k10:
        return k10.device?.id;
      default:
        return null;
    }
  }

  @override
  String? deviceBoundBy(String? deviceId) {
    if (deviceId == null || deviceId.isEmpty) return null;
    if (tnc.device?.id == deviceId) return DeviceSources.tnc;
    if (pkwdwpl.device?.id == deviceId) return DeviceSources.pkwdwpl;
    if (nmeaGps.device?.id == deviceId) return DeviceSources.nmeaGps;
    if (box.device?.id == deviceId) return DeviceSources.box;
    if (k10.device?.id == deviceId) return DeviceSources.k10;
    return null;
  }

  @override
  bool get tncPkwdwplConflict {
    final a = tnc.device?.id;
    return a != null && a.isNotEmpty && a == pkwdwpl.device?.id;
  }

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) {
    if (device == null || device.id.isEmpty) return false;
    final s0 = normalizeSrc(src);
    final owner = deviceBoundBy(device.id);
    if (owner == null || owner == s0) return true;
    final radioPorts =
        (s0 == DeviceSources.tnc && owner == DeviceSources.pkwdwpl) ||
            (s0 == DeviceSources.pkwdwpl && owner == DeviceSources.tnc);
    final ownerBusy =
        owner == DeviceSources.tnc ? tnc.connected : pkwdwpl.connected;
    if (!radioPorts || ownerBusy) return false;
    if (owner == DeviceSources.tnc) {
      tnc.bind(null);
    } else {
      pkwdwpl.bind(null);
    }
    log(
      LogLevel.info,
      '设备',
      '${sourceName(owner)} 已断开：${device.label} 的绑定转给 '
          '${sourceName(s0)}（无需手动解绑）',
    );
    notify();
    return true;
  }

  @override
  Future<String?> guardDeviceConnect(String src) async {
    final s0 = normalizeSrc(src);
    final wantId = _targetDeviceId(s0);
    if (s0 != DeviceSources.box &&
        wantId != null &&
        box.connected &&
        box.device?.id == wantId) {
      log(
        LogLevel.info,
        '连接',
        '盒子正占用 ${box.device?.label}：已先断开盒子，把设备让给 '
            '${sourceName(s0)}。',
      );
      await box.disconnect(manual: false);
      setLinkUp(DeviceSources.box, false);
    }
    if (s0 != DeviceSources.nmeaGps &&
        wantId != null &&
        nmeaGps.connected &&
        nmeaGps.device?.id == wantId) {
      log(
        LogLevel.info,
        '连接',
        '外接 GPS 正占用 ${nmeaGps.device?.label}：已先断开它，把设备让给 '
            '${sourceName(s0)}。',
      );
      await nmeaGps.disconnect(manual: false);
      setLinkUp(DeviceSources.nmeaGps, false);
    }
    if (s0 != DeviceSources.k10 &&
        wantId != null &&
        k10.connected &&
        k10.device?.id == wantId) {
      log(
        LogLevel.info,
        '连接',
        'K10 Pro 正占用 ${k10.device?.label}：已先断开它，把设备让给 '
            '${sourceName(s0)}。',
      );
      await k10.disconnect(manual: false);
      setLinkUp(DeviceSources.k10, false);
    }
    if (s0 == DeviceSources.k10) {
      final owner = deviceBoundBy(k10.device?.id);
      if (owner != null && owner != DeviceSources.k10) {
        k10.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == DeviceSources.box) {
      final owner = deviceBoundBy(box.device?.id);
      if (owner != null && owner != DeviceSources.box) {
        box.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == DeviceSources.nmeaGps) {
      final owner = deviceBoundBy(nmeaGps.device?.id);
      if (owner != null && owner != DeviceSources.nmeaGps) {
        nmeaGps.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (!tncPkwdwplConflict) return null;
    if (s0 == DeviceSources.tnc) {
      log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      setLinkUp(DeviceSources.pkwdwpl, false);
      return null;
    }
    if (s0 == DeviceSources.pkwdwpl) {
      pkwdwpl.lastError = 'device-in-use';
      return 'device-in-use';
    }
    return null;
  }

  @override
  void adoptDeviceLink(String src, bool up) {
    final handler = onAdoptDeviceLink;
    if (handler != null) {
      handler(src, up);
    } else {
      setLinkUp(src, up);
      notify();
    }
  }

  @override
  void reloadUi() {
    final handler = onReloadUi;
    if (handler != null) {
      handler();
    } else {
      notify();
    }
  }

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    final handler = onSetConnStatus;
    if (handler != null) {
      handler(phase, arg: arg, seconds: seconds);
    } else {
      notify();
    }
  }
}
