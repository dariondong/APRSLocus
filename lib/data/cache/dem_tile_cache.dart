import 'dart:typed_data';

import 'dem_tile_cache_io.dart'
    if (dart.library.html) 'dem_tile_cache_web.dart' as impl;

class DemTileCache {
  DemTileCache({int maxMemEntries = 128})
      : _delegate = impl.DemTileCachePlatform(maxMemEntries: maxMemEntries);

  final impl.DemTileCachePlatform _delegate;

  static bool isValidPng(Uint8List bytes) {
    return bytes.length >= 24 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;
  }

  Future<Float32List?> getDecodedTile(int z, int x, int y) =>
      _delegate.getDecodedTile(z, x, y);

  Future<Uint8List?> getRawPng(int z, int x, int y) =>
      _delegate.getRawPng(z, x, y);

  Future<void> putTile(int z, int x, int y, Uint8List pngBytes, Float32List elev) =>
      _delegate.putTile(z, x, y, pngBytes, elev);
}
