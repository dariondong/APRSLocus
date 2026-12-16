abstract class BackupRepository {
  Future<void> persistNow();
  Future<void> flushForBackup();
  Future<void> reloadFromPrefs();
}
