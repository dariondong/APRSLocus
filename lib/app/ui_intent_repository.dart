import '../domain/repositories/ui_intent_repository.dart';
import '../model/station.dart';
import '../state.dart';

class AppUiIntentRepository implements UiIntentRepository {
  const AppUiIntentRepository(this._state);

  final AppState _state;

  @override
  void focusOnMap(Station s) => _state.focusOnMap(s);

  @override
  void requestSheetExpand() => _state.requestSheetExpand();

  @override
  void openStrategyMap([String groupCall = '']) =>
      _state.openStrategyMap(groupCall);

  @override
  void startPick() => _state.startPick();
}
