import 'package:flutter/foundation.dart';

import '../../model/station.dart';
import '../repositories/map_intent_repository.dart';
import '../repositories/ui_intent_repository.dart';

class UiIntentController
    with ChangeNotifier
    implements UiIntentRepository, MapIntentRepository {
  UiIntentController({this.onChanged});

  final void Function()? onChanged;

  @override
  Station? mapFocus;
  @override
  int mapFocusSeq = 0;
  @override
  int strategyJumpSeq = 0;
  @override
  String strategyJumpGroupCall = '';
  @override
  int sheetExpandSeq = 0;
  @override
  int tabJumpSeq = 0;
  @override
  int tabJumpIndex = 0;
  @override
  bool pickMode = false;
  @override
  int pickSeq = 0;

  @override
  void focusOnMap(Station s) {
    mapFocus = s;
    mapFocusSeq++;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void clearMapFocus() {
    if (mapFocus == null) return;
    mapFocus = null;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void openStrategyMap([String groupCall = '']) {
    strategyJumpGroupCall = groupCall.toUpperCase();
    strategyJumpSeq++;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void requestSheetExpand() {
    sheetExpandSeq++;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void requestTab(int index) {
    tabJumpIndex = index;
    tabJumpSeq++;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void startPick() {
    pickMode = true;
    pickSeq++;
    notifyListeners();
    onChanged?.call();
  }

  @override
  void finishPick() {
    pickMode = false;
    notifyListeners();
    onChanged?.call();
  }
}
