import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class UpdateInstaller {
  UpdateInstaller._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/installer');

  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;

  static const String prefix = 'APRSLocus_';

  static Future<String?> publish(String path, String fileName) async {
    if (!isAndroid) return null;
    try {
      final r = await _ch.invokeMethod<String>('copyToDownloads', {
        'path': path,
        'filename': fileName,
      });
      return (r == null || r.isEmpty) ? null : r;
    } catch (_) {
      return null;
    }
  }

  static Future<List<MapEntry<String, int>>> packages() async {
    if (!isAndroid) return const [];
    try {
      final list = await _ch.invokeMethod<List>('listDownloads', {
        'prefix': prefix,
      });
      if (list == null) return const [];
      final out = <MapEntry<String, int>>[];
      for (final e in list) {
        if (e is Map) {
          final n = (e['name'] ?? '').toString();
          if (n.toLowerCase().endsWith('.apk')) {
            out.add(MapEntry(n, ((e['size'] as num?) ?? 0).toInt()));
          }
        }
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> remove(String fileName) async {
    if (!isAndroid) return false;
    try {
      final ok = await _ch.invokeMethod<bool>('deleteDownloads', {
        'name': fileName,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String> installFromDownloads(String fileName) async {
    if (!isAndroid) return 'failed';
    try {
      final r = await _ch.invokeMethod<String>('installApkFromDownloads', {
        'name': fileName,
      });
      return r ?? 'failed';
    } catch (_) {
      return 'failed';
    }
  }

  static Future<bool> canRequestInstall() async {
    if (!isAndroid) return false;
    try {
      return await _ch.invokeMethod<bool>('canRequestInstall') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openInstallSettings() async {
    if (!isAndroid) return;
    try {
      await _ch.invokeMethod('openInstallSettings');
    } catch (_) {}
  }

  static Future<void> cleanCache() async {
    if (!isAndroid) return;
    try {
      await _ch.invokeMethod('cleanUpdateCache');
    } catch (_) {}
  }

  static Future<bool> installPath(String path) async {
    if (!isAndroid) return false;
    try {
      return await _ch.invokeMethod<bool>('installApk', {'path': path}) ?? false;
    } catch (_) {
      return false;
    }
  }
}
