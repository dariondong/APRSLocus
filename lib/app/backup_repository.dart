import '../domain/repositories/backup_repository.dart';
import 'app_container.dart';

class AppBackupRepository implements BackupRepository {
  const AppBackupRepository(this._state);

  final AppContainer _state;

  @override
  Future<void> persistNow() => _state.preferencesCoordinator.persistNow();

  @override
  Future<void> flushForBackup() => _state.wiring.flushForBackup();

  @override
  Future<void> reloadFromPrefs() => _state.wiring.reloadFromPrefs();
}
