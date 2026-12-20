const int kThemeAssetMaxReadBytes = 8 * 1024 * 1024;

class ThemeAssetImportOutcome {
  final Map<String, String> remap;
  final int skipped;

  const ThemeAssetImportOutcome({
    required this.remap,
    required this.skipped,
  });

  bool get isEmpty => remap.isEmpty && skipped == 0;
}

abstract class ThemeAssetStore {
  bool get supportsFileIcons;

  bool get iconStoreReady;

  Future<void> warmImageStore();

  Future<String?> readImageBase64(
    String ref, {
    int maxBytes = kThemeAssetMaxReadBytes,
  });

  Future<int> imageByteSize(String ref);

  Future<ThemeAssetImportOutcome> storeEmbeddedImages(
    Map<String, String> base64ByName,
  );
}

class NoopThemeAssetStore implements ThemeAssetStore {
  const NoopThemeAssetStore();

  @override
  bool get supportsFileIcons => false;

  @override
  bool get iconStoreReady => true;

  @override
  Future<void> warmImageStore() async {}

  @override
  Future<String?> readImageBase64(
    String ref, {
    int maxBytes = kThemeAssetMaxReadBytes,
  }) async =>
      null;

  @override
  Future<int> imageByteSize(String ref) async => 0;

  @override
  Future<ThemeAssetImportOutcome> storeEmbeddedImages(
    Map<String, String> base64ByName,
  ) async =>
      ThemeAssetImportOutcome(
        remap: const {},
        skipped: base64ByName.length,
      );
}

class ThemeAssetStoreRegistry {
  static ThemeAssetStore current = const NoopThemeAssetStore();
}
