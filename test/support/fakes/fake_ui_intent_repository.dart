import 'package:aprslocus/domain/repositories/ui_intent_repository.dart';
import 'package:aprslocus/model/station.dart';

class FakeUiIntentRepository implements UiIntentRepository {
  final List<Station> focused = <Station>[];
  int requestSheetExpandCalls = 0;
  final List<String> strategyMaps = <String>[];

  @override
  void focusOnMap(Station s) {
    focused.add(s);
  }

  @override
  void requestSheetExpand() {
    requestSheetExpandCalls++;
  }

  int startPickCalls = 0;

  @override
  void openStrategyMap([String groupCall = '']) {
    strategyMaps.add(groupCall);
  }

  @override
  void startPick() {
    startPickCalls++;
  }
}
