import 'dart:convert';

import '../utils/version_compare.dart';

class MinVersion {
  final String minVersion;

  final String reason;

  final String updated;

  const MinVersion({this.minVersion = '', this.reason = '', this.updated = ''});

  bool get active => minVersion.isNotEmpty;

  bool blocks(String current) =>
      active && compareVersions(current, minVersion) < 0;

  static String _norm(Object? v) =>
      (v?.toString() ?? '').trim().replaceFirst(RegExp('^[Vv]'), '');

  static MinVersion? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map) return null;
      return MinVersion(
        minVersion: _norm(j['minVersion'] ?? j['min_version']),
        reason: (j['reason'] ?? '').toString().trim(),
        updated: (j['updated'] ?? '').toString().trim(),
      );
    } catch (_) {
      return null;
    }
  }
}
