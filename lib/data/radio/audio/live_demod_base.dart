import 'dart:typed_data';

class LiveDemodResult {
  const LiveDemodResult({
    required this.frames,
    required this.level,
    required this.peak,
    required this.synced,
    required this.badFrames,
  });

  final List<Uint8List> frames;
  final double level;
  final double peak;
  final bool synced;
  final int badFrames;
}

abstract class LiveDemodSession {
  void feed(Uint8List bytes);
  void reset();
  void dispose();
}

typedef LiveDemodResultHandler = void Function(LiveDemodResult result);
typedef LiveDemodErrorHandler = void Function(Object error);
