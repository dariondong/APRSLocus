import 'package:aprslocus/domain/radio/link/ports/line_sender.dart';

class FakeLineSender implements LineSender {
  final List<String> sent = [];
  String? error;

  @override
  String? sendLine(String raw) {
    if (error != null) return error;
    sent.add(raw);
    return null;
  }
}
