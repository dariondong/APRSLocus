import 'dart:typed_data';

class DemTileCachePlatform {
  DemTileCachePlatform({required this.maxMemEntries});

  final int maxMemEntries;
  final Map<String, Float32List> _mem = <String, Float32List>{};

  String _key(int z, int x, int y) => '$z/$x/$y';

  Future<Float32List?> getDecodedTile(int z, int x, int y) async {
    final key = _key(z, x, y);
    final hit = _mem.remove(key);
    if (hit != null) {
      _mem[key] = hit;
      return hit;
    }
    return null;
  }

  Future<Uint8List?> getRawPng(int z, int x, int y) async => null;

  Future<void> putTile(
    int z,
    int x,
    int y,
    Uint8List pngBytes,
    Float32List elev,
  ) async {
    final key = _key(z, x, y);
    _mem.remove(key);
    _mem[key] = elev;
    while (_mem.length > maxMemEntries) {
      _mem.remove(_mem.keys.first);
    }
  }
}
