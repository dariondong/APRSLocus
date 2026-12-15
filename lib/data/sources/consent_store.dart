import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../model/consent.dart';

class ConsentStore {
  static const _kGranted = 'consentGranted';
  static const _kLog = 'consentLog';

  static const _kLogMax = 200;

  final Set<ConsentScope> _granted = {};
  final List<ConsentEvent> _events = [];

  Set<ConsentScope> get granted => {..._granted};

  List<ConsentEvent> get events => List.unmodifiable(_events.reversed);

  bool has(ConsentScope scope) => _granted.contains(scope);

  void debugGrant(Iterable<ConsentScope> scopes) => _granted.addAll(scopes);

  bool hasAll(Iterable<ConsentScope> scopes) =>
      scopes.every((s) => _granted.contains(s));

  bool get any => _granted.isNotEmpty;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _granted
      ..clear()
      ..addAll((p.getStringList(_kGranted) ?? const [])
          .map(ConsentScope.byId)
          .whereType<ConsentScope>());
    _events
      ..clear()
      ..addAll((p.getStringList(_kLog) ?? const [])
          .map(_decode)
          .whereType<ConsentEvent>());
  }

  static ConsentEvent? _decode(String raw) {
    try {
      return ConsentEvent.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> grant(Iterable<ConsentScope> scopes, String version,
      {DateTime? now}) async {
    final add = scopes.where((s) => !_granted.contains(s)).toList();
    if (add.isEmpty) return;
    final at = now ?? DateTime.now();
    _granted.addAll(add);
    for (final s in add) {
      _events.add(ConsentEvent(
          scope: s, granted: true, at: at, version: version));
    }
    await _save();
  }

  Future<void> revoke(ConsentScope scope, String version,
      {DateTime? now}) async {
    if (!_granted.remove(scope)) return;
    _events.add(ConsentEvent(
        scope: scope, granted: false, at: now ?? DateTime.now(), version: version));
    await _save();
  }

  Future<void> clearLog() async {
    if (_events.isEmpty) return;
    _events.clear();
    final p = await SharedPreferences.getInstance();
    await p.remove(_kLog);
  }

  void reset() {
    _granted.clear();
    _events.clear();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(
        _kGranted, _granted.map((s) => s.id).toList()..sort());
    if (_events.length > _kLogMax) {
      _events.removeRange(0, _events.length - _kLogMax);
    }
    await p.setStringList(
        _kLog, _events.map((e) => jsonEncode(e.toJson())).toList());
  }
}
