import '../data/platform/backup_io.dart'
    if (dart.library.html) '../data/platform/backup_io_web.dart'
    as backup_io;
import '../domain/repositories/backup_repository.dart';
import 'app_container.dart';

class AppBackupRepository implements BackupRepository {
  const AppBackupRepository(this._state);

  final AppContainer _state;

  @override
  Future<bool> shareTextFile(
    String filename,
    String content, {
    String mimeType = 'text/plain',
  }) =>
      backup_io.shareTextFile(filename, content, mimeType: mimeType);

  @override
  Future<void> persistNow() => _state.preferencesCoordinator.persistNow();

  @override
  Future<void> flushForBackup() => _state.wiring.flushForBackup();

  @override
  Set<String> dbBackupKeys() => _state.wiring.dbBackupKeys();

  @override
  Future<Map<String, Object?>> dbBackupEntries() =>
      _state.wiring.dbBackupEntries();

  @override
  Future<void> reloadFromPrefs() => _state.wiring.reloadFromPrefs();
}
