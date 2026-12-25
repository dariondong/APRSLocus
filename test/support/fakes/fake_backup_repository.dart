import 'package:aprslocus/domain/repositories/backup_repository.dart';

class FakeBackupRepository implements BackupRepository {
  int shareCalls = 0;
  int persistNowCalls = 0;
  int flushCalls = 0;
  int reloadCalls = 0;
  Future<void> Function()? onReload;

  @override
  Future<bool> shareTextFile(
    String filename,
    String content, {
    String mimeType = 'text/plain',
  }) async {
    shareCalls++;
    return true;
  }

  @override
  Future<void> persistNow() async {
    persistNowCalls++;
  }

  @override
  Future<void> flushForBackup() async {
    flushCalls++;
  }

  @override
  Set<String> dbBackupKeys() => const {};

  @override
  Future<Map<String, Object?>> dbBackupEntries() async => const {};

  @override
  Future<void> reloadFromPrefs() async {
    reloadCalls++;
    final callback = onReload;
    if (callback != null) await callback();
  }
}
