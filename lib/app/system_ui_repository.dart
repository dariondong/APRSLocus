import '../domain/repositories/system_ui_repository.dart';
import '../state.dart';

class AppSystemUiRepository implements SystemUiRepository {
  const AppSystemUiRepository(this._state);

  final AppState _state;

  @override
  String get locale => _state.locale;

  @override
  void setLocale(String lang) => _state.setLocale(lang);

  @override
  Future<void> unlockLandscape() => _state.unlockLandscape();

  @override
  Future<void> restoreOrientation() => _state.restoreOrientation();
}
