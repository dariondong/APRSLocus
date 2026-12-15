import '../../model/station.dart';

class UiIntentController {
  UiIntentController({required this.onChanged});

  final void Function() onChanged;

  Station? mapFocus;
  int mapFocusSeq = 0;
  int strategyJumpSeq = 0;
  String strategyJumpGroupCall = '';
  int sheetExpandSeq = 0;
  int tabJumpSeq = 0;
  int tabJumpIndex = 0;
  bool pickMode = false;
  int pickSeq = 0;

  void focusOnMap(Station station) {
    mapFocus = station;
    mapFocusSeq++;
    onChanged();
  }

  void openStrategyMap([String groupCall = '']) {
    strategyJumpGroupCall = groupCall.toUpperCase();
    strategyJumpSeq++;
    onChanged();
  }

  void requestSheetExpand() {
    sheetExpandSeq++;
    onChanged();
  }

  void requestTab(int index) {
    tabJumpIndex = index;
    tabJumpSeq++;
    onChanged();
  }

  void startPick() {
    pickMode = true;
    pickSeq++;
    onChanged();
  }

  void finishPick() {
    pickMode = false;
    onChanged();
  }
}
