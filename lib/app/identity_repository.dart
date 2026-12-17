import '../domain/repositories/identity_repository.dart';
import '../state.dart';

class AppIdentityRepository implements IdentityRepository {
  const AppIdentityRepository(this._state);

  final AppState _state;

  @override
  String get myCall => _state.myCall;

  @override
  String get myFullCall => _state.myFullCall;

  @override
  String get myComment => _state.myComment;

  @override
  String get beaconSymbolNow => _state.beaconSymbolNow;
}
