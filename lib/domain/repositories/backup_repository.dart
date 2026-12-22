abstract class BackupRepository {
  Future<bool> shareTextFile(
    String filename,
    String content, {
    String mimeType = 'text/plain',
  });
  Future<void> persistNow();
  Future<void> flushForBackup();
  Future<void> reloadFromPrefs();
}
