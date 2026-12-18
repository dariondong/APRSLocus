import 'dart:async';

import '../contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

/// 统一管理 [PersistableSection] 注册表与 100ms 防抖落盘的偏好协调器。
class PreferencesCoordinator {
  PreferencesCoordinator({
    required PreferencesDao prefs,
    PrefWriteCache? writer,
    List<PersistableSection> sections = const [],
    Future<void> Function(PreferencesDao prefs)? onWriteLegacy,
    bool Function()? canPersist,
  })  : _prefs = prefs,
        _writer = writer ?? PrefWriteCache(prefs),
        _onWriteLegacy = onWriteLegacy,
        _canPersist = canPersist {
    _sections.addAll(sections);
  }

  final PreferencesDao _prefs;
  final PrefWriteCache _writer;
  final List<PersistableSection> _sections = [];
  final Future<void> Function(PreferencesDao prefs)? _onWriteLegacy;
  final bool Function()? _canPersist;

  Timer? _persistTimer;
  int _generation = 0;
  bool _disposed = false;

  void register(PersistableSection section) {
    if (!_sections.contains(section)) {
      _sections.add(section);
    }
  }

  void cancelPending() {
    _generation++;
    _persistTimer?.cancel();
    _persistTimer = null;
  }

  void schedulePersist() {
    if (_disposed) return;
    if (_canPersist != null && !_canPersist()) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 100), () {
      _persistTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
  }

  Future<void> persistNow() async {
    if (_disposed) return;
    final generation = _generation;
    try {
      await _prefs.ensureReady();
      if (generation != _generation) return;
      for (final section in _sections) {
        await section.save(_writer);
      }
      if (_onWriteLegacy != null) {
        await _onWriteLegacy(_prefs);
      }
    } catch (_) {}
  }

  Future<void> loadAll() async {
    await _prefs.ensureReady();
    for (final section in _sections) {
      await section.load(_prefs);
    }
  }

  Future<void> resetAll() async {
    cancelPending();
    for (final section in _sections) {
      await section.resetToDefaults();
    }
  }

  void dispose() {
    if (_disposed) return;
    final hadPending = _persistTimer != null;
    _persistTimer?.cancel();
    _persistTimer = null;
    if (hadPending) unawaited(persistNow());
    _disposed = true;
  }
}
