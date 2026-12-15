import 'dart:typed_data';

class TileCacheImpl {
  TileCacheImpl._();

  static Future<void> ensureInit() async {}

  static bool get available => false;

  static Future<Uint8List?> get(String source, int z, int x, int y) async =>
      null;

  static Future<bool> put(
          String source, int z, int x, int y, Uint8List bytes) async =>
      false;

  static Future<void> remove(String source, int z, int x, int y) async {}

  static Future<(int, int)> stats() async => (0, 0);

  static Future<void> clear() async {}
}

bool looksLikeImage(Uint8List b) {
  if (b.length < 12) return false;
  if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return true;
  if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return true;
  if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x38) return true;
  return false;
}
