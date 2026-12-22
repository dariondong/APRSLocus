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
  final double pressure;
  final bool hasPressure;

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
    this.pressure = -1,
    this.hasPressure = false,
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
    pressure: -1,
    hasPressure: false,
    crashSeq: 0,
    hasCrashSensor: false,
    impactPending: false,
    crashKind: '',
    sensitivity: 'standard',
  );
}
