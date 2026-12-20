import 'package:aprslocus/domain/repositories/map_intent_repository.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter/foundation.dart';

class FakeMapIntentRepository extends ChangeNotifier
    implements MapIntentRepository {
  @override
  Station? mapFocus;

  @override
  int mapFocusSeq = 0;

  @override
  int strategyJumpSeq = 0;

  @override
  String strategyJumpGroupCall = '';

  @override
  bool pickMode = false;

  @override
  int pickSeq = 0;

  @override
  int sheetExpandSeq = 0;

  @override
  int tabJumpSeq = 0;

  @override
  int tabJumpIndex = 0;

  void publish() => notifyListeners();

  int startPickCalls = 0;
  int finishPickCalls = 0;
  final List<int> tabRequests = <int>[];

  @override
  void clearMapFocus() {
    if (mapFocus == null) return;
    mapFocus = null;
    notifyListeners();
  }

  @override
  void startPick() {
    startPickCalls++;
    pickMode = true;
    pickSeq++;
    notifyListeners();
  }

  @override
  void finishPick() {
    finishPickCalls++;
    pickMode = false;
    notifyListeners();
  }

  @override
  void requestTab(int index) {
    tabRequests.add(index);
    notifyListeners();
  }
}
