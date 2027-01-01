import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

class DemTileCachePlatform {
  DemTileCachePlatform({required this.maxMemEntries});

  final int maxMemEntries;
  final Map<String, Float32List> _mem = <String, Float32List>{};
  Directory? _dir;

  String _key(int z, int x, int y) => '$z/$x/$y';

  Future<Directory> _cacheDir() async {
    final existing = _dir;
    if (existing != null) return existing;
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/demcache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  void _putMem(String key, Float32List tile) {
    _mem.remove(key);
    _mem[key] = tile;
    while (_mem.length > maxMemEntries) {
      _mem.remove(_mem.keys.first);
    }
  }

  Future<Float32List?> getDecodedTile(int z, int x, int y) async {
    final key = _key(z, x, y);
    final hit = _mem.remove(key);
    if (hit != null) {
      _mem[key] = hit;
      return hit;
    }
    return null;
  }

  Future<Uint8List?> getRawPng(int z, int x, int y) async {
    final dir = await _cacheDir();
    final file = File('${dir.path}/$z/$x/$y.png');
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length < 24) return null;
    return bytes;
  }

  Future<void> putTile(
    int z,
    int x,
    int y,
    Uint8List pngBytes,
    Float32List elev,
  ) async {
    _putMem(_key(z, x, y), elev);
    final dir = await _cacheDir();
    final parent = Directory('${dir.path}/$z/$x');
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    final target = File('${parent.path}/$y.png');
    final part = File('${parent.path}/$y.png.part');
    await part.writeAsBytes(pngBytes, flush: true);
    await part.rename(target.path);
  }
}
