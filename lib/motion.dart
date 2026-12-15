import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';

class MotionSample {
  final bool available;

  final bool moving;

  final bool hasCompass;

  final double heading;

  final double pitch;

  final double roll;

  final double accel;

  final int steps;

  final bool stepsPermission;

  final bool hasSteps;

  const MotionSample({
    required this.available,
    required this.moving,
    required this.hasCompass,
    required this.heading,
    required this.accel,
    this.pitch = 0,
    this.roll = 0,
    this.steps = -1,
    this.hasSteps = false,
    this.stepsPermission = false,
    this.crashSeq = 0,
    this.hasCrashSensor = false,
    this.impactPending = false,
    this.crashKind = '',
    this.sensitivity = 'standard',
  });

  final int crashSeq;

  final String crashKind;

  final String sensitivity;

  final bool hasCrashSensor;

  final bool impactPending;

  static const MotionSample unknown = MotionSample(
    available: false,
    moving: false,
    hasCompass: false,
    heading: -1,
    accel: 0,
    steps: -1,
    hasSteps: false,
    stepsPermission: false,
    crashSeq: 0,
    hasCrashSensor: false,
    impactPending: false,
    crashKind: '',
    sensitivity: 'standard',
  );
}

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
        crashSeq: (r['crashSeq'] as num?)?.toInt() ?? 0,
        hasCrashSensor: r['hasCrashSensor'] == true,
        impactPending: r['impactPending'] == true,
        crashKind: r['lastKind'] as String? ?? '',
        sensitivity: r['sensitivity'] as String? ?? 'standard',
      );
    } catch (_) {}
    return sample;
  }

  Future<void> setSensitivity(String value) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod('setSensitivity', {'value': value});
    } catch (_) {}
  }
}
