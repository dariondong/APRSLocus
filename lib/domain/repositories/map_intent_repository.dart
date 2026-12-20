import 'package:flutter/foundation.dart';

import '../../model/station.dart';

abstract class MapIntentRepository implements Listenable {
  Station? get mapFocus;
  int get mapFocusSeq;
  int get strategyJumpSeq;
  String get strategyJumpGroupCall;
  bool get pickMode;
  int get pickSeq;
  int get sheetExpandSeq;
  int get tabJumpSeq;
  int get tabJumpIndex;
  void clearMapFocus();
  void startPick();
  void finishPick();
  void requestTab(int index);
}
