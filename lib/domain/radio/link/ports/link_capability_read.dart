import 'frame_sender.dart';
import 'line_sender.dart';

abstract interface class LinkCapabilityRead {
  LineSender? lineSender(String src);

  FrameSender? frameSender(String src);

  bool isConnected(String src);

  int maxFrame(String src);
}
