import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum ApkTrust {
  ok,

  mismatch,

  unknown,

  skip,
}

class UpdateInstaller {
  UpdateInstaller._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/installer');

  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;

  static const String prefix = 'APRSLocus_';

  static Future<Map<String, dynamic>?> info(String path) async {
    if (!isAndroid) return null;
    try {
      final r = await _ch.invokeMethod<Map>('apkInfo', {'path': path});
      if (r == null) return null;
      return r.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {
      return null;
    }
  }

  static Future<String?> ownSignature() async {
    if (!isAndroid) return null;
    try {
      final r = await _ch.invokeMethod<Map>('ownSignature');
      if (r == null) return null;
      final sig = r['sig'];
      return sig is String && sig.isNotEmpty ? sig : null;
    } catch (_) {
      return null;
    }
  }

  static Future<ApkTrust> verify(String path) async {
    if (!isAndroid) return ApkTrust.skip;
    try {
      final mine = await _ch.invokeMethod<Map>('ownSignature');
      if (mine == null) return ApkTrust.unknown;
      final mySig = (mine['sig'] ?? '').toString();
      final myPkg = (mine['package'] ?? '').toString();
      if (mySig.isEmpty) return ApkTrust.unknown;
      final got = await info(path);
      if (got == null) return ApkTrust.unknown;
      if (myPkg.isNotEmpty && (got['package'] ?? '').toString() != myPkg) {
        return ApkTrust.mismatch;
      }
      final sig = (got['sig'] ?? '').toString();
      if (sig.isEmpty) return ApkTrust.unknown;
      return sig == mySig ? ApkTrust.ok : ApkTrust.mismatch;
    } catch (_) {
      return ApkTrust.unknown;
    }
  }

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

  static Future<String> verifyDownloads(String fileName) async {
    if (!isAndroid) return 'failed';
    try {
      final r = await _ch.invokeMethod<String>('verifyDownloads', {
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
