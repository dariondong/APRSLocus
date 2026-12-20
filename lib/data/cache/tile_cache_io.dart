import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

class TileCacheImpl {
  TileCacheImpl._();

  static Future<void> ensureInit() async {
    if (_dir != null) return;
    final base = await getApplicationSupportDirectory();
    final d = Directory('${base.path}${Platform.pathSeparator}tilecache');
    if (!await d.exists()) {
      await d.create(recursive: true);
    }
    _dir = d;
  }

  static Directory? _dir;

  static bool get available => _dir != null;

  static Directory get root {
    final d = _dir;
    if (d == null) throw StateError('tilecache-not-initialized');
    return d;
  }

  static final Map<String, File> _fileCache = {};
  static final Map<String, Uint8List> _mem = {};
  static final List<String> _memOrder = [];
  static const int _memMax = 320;

  static String _key(String source, int z, int x, int y) =>
      '$source/$z/$x/$y';

  static File _file(String source, int z, int x, int y) {
    final k = _key(source, z, x, y);
    final cached = _fileCache[k];
    if (cached != null) return cached;
    final f = File('${root.path}${Platform.pathSeparator}'
        '${source.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}'
        '${Platform.pathSeparator}$z${Platform.pathSeparator}$x'
        '${Platform.pathSeparator}$y.tile');
    if (_fileCache.length > 4000) _fileCache.clear();
    _fileCache[k] = f;
    return f;
  }

  static void _remember(String k, Uint8List bytes) {
    _mem[k] = bytes;
    _memOrder.remove(k);
    _memOrder.add(k);
    while (_memOrder.length > _memMax) {
      final old = _memOrder.removeAt(0);
      _mem.remove(old);
    }
  }

  static Future<Uint8List?> get(String source, int z, int x, int y) async {
    if (!available) return null;
    final k = _key(source, z, x, y);
    final hit = _mem[k];
    if (hit != null) return hit;
    try {
      final f = _file(source, z, x, y);
      if (!await f.exists()) return null;
      final bytes = await f.readAsBytes();
      if (!looksLikeImage(bytes)) return null;
      _remember(k, bytes);
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> put(
      String source, int z, int x, int y, Uint8List bytes) async {
    if (!available) return false;
    if (!looksLikeImage(bytes)) return false;
    try {
      final f = _file(source, z, x, y);
      final dir = f.parent;
      if (!await dir.exists()) await dir.create(recursive: true);
      final tmp = File('${f.path}.part');
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(f.path);
      _remember(_key(source, z, x, y), bytes);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> remove(String source, int z, int x, int y) async {
    if (!available) return;
    final k = _key(source, z, x, y);
    _mem.remove(k);
    _memOrder.remove(k);
    try {
      final f = _file(source, z, x, y);
      if (await f.exists()) await f.delete();
      final tmp = File('${f.path}.part');
      if (await tmp.exists()) await tmp.delete();
    } catch (_) {}
  }

  static Future<(int, int)> stats() async {
    if (!available) return (0, 0);
    var count = 0;
    var bytes = 0;
    try {
      await for (final e in root.list(recursive: true, followLinks: false)) {
        if (e is File && e.path.endsWith('.tile')) {
          count++;
          try {
            bytes += await e.length();
          } catch (_) {}
        }
      }
    } catch (_) {}
    return (count, bytes);
  }

  static Future<void> clear() async {
    if (!available) return;
    _mem.clear();
    _memOrder.clear();
    _fileCache.clear();
    try {
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    } catch (_) {}
    try {
      await root.create(recursive: true);
    } catch (_) {}
  }
}

bool looksLikeImage(Uint8List b) {
  if (b.length < 12) return false;
  if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return true;
  if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return true;
  if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x38) return true;
  if (b[0] == 0x52 &&
      b[1] == 0x49 &&
      b[2] == 0x46 &&
      b[3] == 0x46 &&
      b[8] == 0x57 &&
      b[9] == 0x45 &&
      b[10] == 0x42 &&
      b[11] == 0x50) {
    return true;
  }
  if (b[0] == 0x42 && b[1] == 0x4D) return true;
  return false;
}
