import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../model/device/k10_history.dart';

class K10AprsHistoryStore {
  static const _kHistory = 'k10AprsHistoryJson';

  Future<List<K10HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonDecode(prefs.getString(_kHistory) ?? '[]');
    if (raw is List) {
      return raw.map(K10HistoryEntry.fromJson).whereType<K10HistoryEntry>().toList();
    }
    return const [];
  }

  Future<void> save(List<K10HistoryEntry> archive) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      _kHistory,
      jsonEncode(archive.map((entry) => entry.toJson()).toList()),
    )) {
      throw StateError('history persistence failed');
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kHistory);
  }
}
