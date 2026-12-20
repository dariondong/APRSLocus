import 'package:aprslocus/domain/radio/link/ports/frame_sender.dart';

class FakeFrameSender implements FrameSender {
  final List<String> sent = [];
  String? error;
  bool lastResult = true;

  @override
  int txFrames = 0;

  @override
  int rxFrames = 0;

  @override
  String? sendFrame(
    String raw, {
    bool Function()? allowed,
    void Function(bool ok)? onResult,
  }) {
    if (allowed != null && !allowed()) return 'not-connected';
    if (error != null) return error;
    sent.add(raw);
    txFrames++;
    onResult?.call(lastResult);
    return null;
  }
}
