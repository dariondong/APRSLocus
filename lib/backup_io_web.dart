class PickedBackup {
  final String name;
  final String content;

  const PickedBackup(this.name, this.content);
}

enum BackupPickError { cancelled, unsupported, tooLarge, readFailed }

class BackupPickResult {
  final PickedBackup? file;
  final BackupPickError? error;

  const BackupPickResult.ok(PickedBackup this.file) : error = null;
  const BackupPickResult.fail(BackupPickError this.error) : file = null;

  bool get isOk => file != null;
}

Future<BackupPickResult> pickBackupFile() async =>
    const BackupPickResult.fail(BackupPickError.unsupported);

Future<String?> saveBackupFile(
  String filename,
  String content, {
  String mimeType = 'application/json',
}) async =>
    null;

bool get shareToSystemSupported => false;

Future<String?> saveImageBytes(String filename, List<int> bytes) async => null;

bool get shareImageSupported => false;

Future<bool> shareImageBytes(String filename, List<int> bytes) async => false;

Future<bool> shareTextFile(
  String filename,
  String content, {
  String mimeType = 'text/plain',
}) async =>
    false;

Future<Map<String, Object?>> loadTrackDays() async => const {};

Future<int> applyTrackDays(Map<String, Object?> raw) async => 0;
