import 'dart:typed_data';

import 'tile_cache_io.dart' if (dart.library.html) 'tile_cache_web.dart' as impl;

class TileCache {
  TileCache._();

  static Future<void> ensureInit() async {
    try {
      await impl.TileCacheImpl.ensureInit();
    } catch (_) {}
  }

  static bool get available => impl.TileCacheImpl.available;

  static Future<Uint8List?> get(String source, int z, int x, int y) =>
      impl.TileCacheImpl.get(source, z, x, y);

  static Future<bool> put(
          String source, int z, int x, int y, Uint8List bytes) =>
      impl.TileCacheImpl.put(source, z, x, y, bytes);

  static Future<void> remove(String source, int z, int x, int y) =>
      impl.TileCacheImpl.remove(source, z, x, y);

  static Future<(int, int)> stats() => impl.TileCacheImpl.stats();

  static Future<void> clear() => impl.TileCacheImpl.clear();
}

bool looksLikeImage(Uint8List b) => impl.looksLikeImage(b);

class TileMem {
  TileMem._();

  static const int maxEntries = 320;

  static final Map<String, Uint8List> _m = <String, Uint8List>{};

  static String _key(String src, int z, int x, int y) => '$src/$z/$x/$y';

  static Uint8List? get(String src, int z, int x, int y) {
    final k = _key(src, z, x, y);
    final v = _m.remove(k);
    if (v == null) return null;
    _m[k] = v;
    return v;
  }

  static void put(String src, int z, int x, int y, Uint8List bytes) {
    if (bytes.isEmpty) return;
    final k = _key(src, z, x, y);
    _m.remove(k);
    _m[k] = bytes;
    while (_m.length > maxEntries) {
      _m.remove(_m.keys.first);
    }
  }

  static void clear() => _m.clear();
}
