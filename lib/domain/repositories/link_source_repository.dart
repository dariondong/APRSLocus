import 'package:flutter/foundation.dart';

abstract class LinkSourceRepository implements Listenable {
  bool get connected;
  bool get connecting;
  bool get usingTnc;
  bool get usingAudio;
  bool get isIcomLanTx;
  bool get txSourceUp;
  bool get readOnlyMode;
  Future<void> toggleConnect();
}
