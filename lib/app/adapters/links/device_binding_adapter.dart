import '../../../data/devices/audio_link.dart';
import '../../../data/devices/box_link.dart';
import '../../../data/devices/k10/k10_link.dart';
import '../../../data/devices/nmea_gps_link.dart';
import '../../../data/devices/pkwdwpl_link.dart';
import '../../../data/devices/tnc_link.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link/ports/device_binding_port.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/radio/tnc/tnc_base.dart';

class DeviceBindingAdapter implements DeviceBindingPort {
  DeviceBindingAdapter({
    required this.tnc,
    required this.pkwdwpl,
    required this.nmeaGps,
    required this.box,
    required this.k10,
    this.audio,
    required this.log,
    required this.notify,
  });

  final TncLink tnc;
  final PkwdwplLink pkwdwpl;
  final NmeaGpsLink nmeaGps;
  final BoxLink box;
  final K10Link k10;
  final AudioLink? audio;

  final void Function(String source, String message) log;
  final void Function() notify;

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
    final owner = deviceBoundBy(device.id);
    if (owner == null || owner == src) return true;
    final radioPorts = (src == DeviceSources.tnc && owner == DeviceSources.pkwdwpl) ||
        (src == DeviceSources.pkwdwpl && owner == DeviceSources.tnc);
    final ownerBusy = owner == DeviceSources.tnc ? tnc.connected : pkwdwpl.connected;
    if (!radioPorts || ownerBusy) return false;
    if (owner == DeviceSources.tnc) {
      tnc.bind(null);
    } else {
      pkwdwpl.bind(null);
    }
    notify();
    return true;
  }

  @override
  Future<String?> guardDeviceConnect(String src) async {
    if (src == DeviceSources.k10) {
      final owner = deviceBoundBy(k10.device?.id);
      if (owner != null && owner != DeviceSources.k10) {
        k10.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (src == DeviceSources.box) {
      final owner = deviceBoundBy(box.device?.id);
      if (owner != null && owner != DeviceSources.box) {
        box.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (src == DeviceSources.nmeaGps) {
      final owner = deviceBoundBy(nmeaGps.device?.id);
      if (owner != null && owner != DeviceSources.nmeaGps) {
        nmeaGps.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (!tncPkwdwplConflict) return null;
    if (src == DeviceSources.tnc) {
      await pkwdwpl.disconnect(manual: false);
      return null;
    }
    if (src == DeviceSources.pkwdwpl) {
      pkwdwpl.lastError = 'device-in-use';
      return 'device-in-use';
    }
    return null;
  }

  @override
  void adoptDeviceLink(String src, bool up) {
    notify();
  }

  @override
  void reloadUi() {
    notify();
  }

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    notify();
  }
}
