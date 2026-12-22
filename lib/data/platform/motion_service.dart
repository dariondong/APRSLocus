import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';

import '../../model/motion_sample.dart';

class MotionService {
  MotionService._();
  static final MotionService instance = MotionService._();

  static const _channel = MethodChannel('com.aprslocus/motion');

  MotionSample sample = MotionSample.unknown;

  bool _started = false;

  bool _motion = true;

  int _leases = 0;

  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get running => _started;

  Future<bool> start({bool motion = true}) async {
    if (!supported) return false;
    if (_started && _motion == motion) return true;
    try {
      final ok =
          await _channel.invokeMethod<bool>('start', {'motion': motion}) ??
              false;
      _motion = motion;
      _started = ok;
      return ok;
    } catch (_) {
      _started = false;
      return false;
    }
  }

  Future<bool> requestActivityPermission() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('requestActivityPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    if (!supported) return;
    final was = _started;
    _started = false;
    sample = MotionSample.unknown;
    if (!was) return;
    try {
      await _channel.invokeMethod('stop');
    } catch (_) {}
  }

  Future<void> acquire({bool motion = true}) async {
    _leases++;
    if (supported) await start(motion: motion);
  }

  Future<void> release() async {
    if (_leases <= 0) return;
    _leases--;
    if (_leases > 0) return;
    await stop();
  }

  Future<MotionSample> refresh() async {
    if (!supported || !_started) return sample;
    try {
      final r = await _channel.invokeMethod<Map<Object?, Object?>>('sample');
      if (r == null) return sample;
      sample = MotionSample(
        available: r['available'] == true,
        moving: r['moving'] == true,
        hasCompass: r['hasCompass'] == true,
        heading: (r['heading'] as num?)?.toDouble() ?? -1,
        pitch: (r['pitch'] as num?)?.toDouble() ?? 0,
        roll: (r['roll'] as num?)?.toDouble() ?? 0,
        accel: (r['accel'] as num?)?.toDouble() ?? 0,
        steps: (r['steps'] as num?)?.toInt() ?? -1,
        hasSteps: r['hasSteps'] == true,
        stepsPermission: r['stepsPermission'] == true,
        pressure: (r['pressure'] as num?)?.toDouble() ?? -1,
        hasPressure: r['hasPressure'] == true,
        crashSeq: (r['crashSeq'] as num?)?.toInt() ?? 0,
        hasCrashSensor: r['hasCrashSensor'] == true,
        impactPending: r['impactPending'] == true,
        crashKind: r['lastKind'] as String? ?? '',
        sensitivity: r['sensitivity'] as String? ?? 'standard',
      );
    } catch (_) {}
    return sample;
  }

  double? get pressureHpa {
    final s = sample;
    if (!s.hasPressure || !s.pressure.isFinite || s.pressure <= 0) return null;
    return s.pressure;
  }

  Future<void> setSensitivity(String value) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod('setSensitivity', {'value': value});
    } catch (_) {}
  }
}
