import '../domain/repositories/identity_repository.dart';
import '../state.dart';

class AppIdentityRepository implements IdentityRepository {
  const AppIdentityRepository(this._state);

  final AppState _state;

  @override
  void addListener(void Function() listener) => _state.addListener(listener);

  @override
  void removeListener(void Function() listener) =>
      _state.removeListener(listener);

  @override
  String get myCall => _state.myCall;

  @override
  String get myFullCall => _state.myFullCall;

  @override
  String get myComment => _state.myComment;

  @override
  String get beaconSymbolNow => _state.beaconSymbolNow;

  @override
  String get mySymbol => _state.mySymbol;

  @override
  String get mySsid => _state.mySsid;

  @override
  void setCall(String call) => _state.setCall(call);

  @override
  void setComment(String comment) => _state.setComment(comment);

  @override
  bool setSsid(String raw) => _state.setSsid(raw);

  @override
  void applyCallsign(String call, String ssid) =>
      _state.applyCallsign(call, ssid);

  @override
  void applySymbol(String symbol) => _state.applySymbol(symbol);
}
