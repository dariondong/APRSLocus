import '../../domain/contracts/theme_asset_store.dart';
import 'theme_icon_io.dart'
    if (dart.library.html) 'theme_icon_io_web.dart' as icon_io;

class PlatformThemeAssetStore implements ThemeAssetStore {
  const PlatformThemeAssetStore();

  @override
  bool get supportsFileIcons => icon_io.supportsFileIcons;

  @override
  bool get iconStoreReady => icon_io.iconStoreReady;

  @override
  Future<void> warmImageStore() => icon_io.warmImageStore();

  @override
  Future<String?> readImageBase64(
    String ref, {
    int maxBytes = kThemeAssetMaxReadBytes,
  }) =>
      icon_io.readImageBase64(ref, maxBytes: maxBytes);

  @override
  Future<int> imageByteSize(String ref) => icon_io.imageByteSize(ref);

  @override
  Future<ThemeAssetImportOutcome> storeEmbeddedImages(
    Map<String, String> base64ByName,
  ) async {
    final outcome = await icon_io.storeEmbeddedImages(base64ByName);
    return ThemeAssetImportOutcome(
      remap: outcome.remap,
      skipped: outcome.skipped,
    );
  }
}
