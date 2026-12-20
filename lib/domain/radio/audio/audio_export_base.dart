library;

class AudioExportResult {
  final String? path;
  final String? error;

  const AudioExportResult.ok(String this.path) : error = null;
  const AudioExportResult.fail(String this.error) : path = null;

  bool get isOk => path != null;
}

const int kAudioImportMaxBytes = 32 * 1024 * 1024;
