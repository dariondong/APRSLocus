import '../domain/repositories/backup_repository.dart';
import '../state.dart';

class AppBackupRepository implements BackupRepository {
  const AppBackupRepository(this._state);

  final AppState _state;

  @override
  Future<void> persistNow() => _state.persistNow();

  @override
  Future<void> flushForBackup() => _state.flushForBackup();

  @override
  Future<void> reloadFromPrefs() => _state.reloadFromPrefs();
}
