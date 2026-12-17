import '../domain/repositories/system_ui_repository.dart';
import '../state.dart';

class AppSystemUiRepository implements SystemUiRepository {
  const AppSystemUiRepository(this._state);

  final AppState _state;

  @override
  Future<void> unlockLandscape() => _state.unlockLandscape();

  @override
  Future<void> restoreOrientation() => _state.restoreOrientation();
}
