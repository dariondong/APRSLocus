import 'package:flutter/foundation.dart';

import '../../data/devices/audio_link.dart';
import '../../data/devices/tnc_link.dart';

abstract class LinkTestRepository implements Listenable {
  AudioLink get audio;
  TncLink get tnc;
  String? sendTestFrame();
  bool get connected;
}
