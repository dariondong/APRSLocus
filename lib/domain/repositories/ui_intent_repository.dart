import '../../model/station.dart';

abstract class UiIntentRepository {
  void focusOnMap(Station s);
  void requestSheetExpand();
  void openStrategyMap([String groupCall = '']);
  void startPick();
}
