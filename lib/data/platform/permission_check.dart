import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:shared_preferences/shared_preferences.dart';

class PermissionCheck {
  PermissionCheck._();

  static const _channel = MethodChannel('com.aprslocus/location');

  static const List<String> watched = ['location', 'notifications'];

  static const _kSeen = 'permGrantedV1';

  static Future<Map<String, bool>?> _report() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final r = await _channel.invokeMapMethod<String, Object?>(
        'permissionReport',
      );
      if (r == null) return null;
      return {
        for (final k in watched)
          if (r[k] is bool) k: r[k] == true,
      };
    } catch (_) {
      return null;
    }
  }

  static Future<List<String>> revoked() async {
    final report = await _report();
    if (report == null) return const [];
    final prefs = await SharedPreferences.getInstance();
    final seen = <String>{...?prefs.getStringList(_kSeen)};
    final gone = [
      for (final k in watched)
        if (report[k] == false && seen.contains(k)) k,
    ];
    final grantedNow = <String>{
      ...seen,
      ...watched.where((k) => report[k] == true),
    };
    if (grantedNow.length != seen.length) {
      await prefs.setStringList(_kSeen, grantedNow.toList()..sort());
    }
    return gone;
  }

  static Future<void> stopReminding(Iterable<String> ids) async {
    try {
      final drop = ids.toSet();
      if (drop.isEmpty) return;
      final prefs = await SharedPreferences.getInstance();
      final left = <String>{
        ...?prefs.getStringList(_kSeen),
      }..removeAll(drop);
      await prefs.setStringList(_kSeen, left.toList()..sort());
    } catch (_) {}
  }

  static Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<bool>('openAppSettings');
    } catch (_) {}
  }
}
