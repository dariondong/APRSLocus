import 'dart:async';

import '../../model/log_entry.dart';
import '../../domain/contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

typedef PrefsMigration = Future<void> Function(PreferencesDao prefs);

class PreferencesCoordinator {
  factory PreferencesCoordinator({
    required PreferencesDao prefs,
    PrefWriteCache? writer,
    List<PersistableSection> sections = const [],
    bool Function()? canPersist,
    void Function(LogLevel level, String source, String message)? onLog,
    List<PrefsMigration> migrations = const [],
    int currentVersion = 1,
    Duration retryDelay = const Duration(milliseconds: 500),
    Duration maxRetryDelay = const Duration(seconds: 5),
  }) {
    assert(currentVersion >= 0);
    assert(migrations.length <= currentVersion);
    return PreferencesCoordinator._(
      prefs,
      writer ?? PrefWriteCache(prefs),
      List<PersistableSection>.of(sections),
      canPersist,
      onLog,
      migrations,
      currentVersion,
      retryDelay,
      maxRetryDelay,
    );
  }

  PreferencesCoordinator._(
    this._prefs,
    this._writer,
    List<PersistableSection> sections,
    this._canPersist,
    this._onLog,
    this._migrations,
    this._currentVersion,
    this._retryDelay,
    this._maxRetryDelay,
  ) {
    _sections.addAll(sections);
    _dirty.addAll(sections);
  }

  static const String prefsVersionKey = 'prefsVersion';
  static const String logSource = '偏好';

  final PreferencesDao _prefs;
  final PrefWriteCache _writer;
  final List<PersistableSection> _sections = [];
  final Set<PersistableSection> _dirty = {};
  final bool Function()? _canPersist;
  final void Function(LogLevel level, String source, String message)? _onLog;
  final List<PrefsMigration> _migrations;
  final int _currentVersion;
  final Duration _retryDelay;
  final Duration _maxRetryDelay;

  Timer? _persistTimer;
  Timer? _retryTimer;
  int _retryAttempt = 0;
  int _generation = 0;
  bool _disposed = false;
  bool _loading = false;

  int get currentVersion => _currentVersion;

  bool get hasDirty => _dirty.isNotEmpty;

  void register(PersistableSection section) {
    if (!_sections.contains(section)) {
      _sections.add(section);
      _dirty.add(section);
    }
  }

  void markDirty(PersistableSection section) {
    if (_sections.contains(section)) _dirty.add(section);
  }

  void markAllDirty() {
    _dirty.addAll(_sections);
  }

  void cancelPending() {
    _generation++;
    _retryAttempt = 0;
    _persistTimer?.cancel();
    _persistTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void schedulePersist([PersistableSection? section]) {
    if (section != null) {
      markDirty(section);
    } else {
      markAllDirty();
    }
    _schedule();
  }

  void scheduleSection(PersistableSection section) {
    markDirty(section);
    _schedule();
  }

  void _schedule() {
    if (_disposed || _loading) return;
    if (_canPersist != null && !_canPersist()) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 100), () {
      _persistTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
  }

  void _log(String message) {
    _onLog?.call(LogLevel.warn, logSource, message);
  }

  void _scheduleRetry() {
    if (_disposed || _retryTimer != null) return;
    final shift = _retryAttempt > 4 ? 4 : _retryAttempt;
    var delay = Duration(
      microseconds: _retryDelay.inMicroseconds * (1 << shift),
    );
    if (delay > _maxRetryDelay) delay = _maxRetryDelay;
    _retryAttempt++;
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
  }

  Future<void> persistNow() async {
    if (_disposed) return;
    final generation = _generation;
    try {
      await _prefs.ensureReady();
    } catch (e) {
      _log('偏好存储未就绪：$e');
      _scheduleRetry();
      return;
    }
    if (generation != _generation) return;
    final targets = _dirty.toList();
    if (targets.isEmpty) return;
    var failed = false;
    for (final section in targets) {
      if (!_dirty.contains(section)) continue;
      try {
        await section.save(_writer);
        _dirty.remove(section);
      } catch (e) {
        failed = true;
        _log('保存失败：$e');
      }
      if (generation != _generation) return;
    }
    if (failed) {
      _scheduleRetry();
    } else {
      _retryAttempt = 0;
    }
  }

  int _readVersion() {
    int? raw;
    try {
      raw = _prefs.getInt(prefsVersionKey);
    } catch (e) {
      _log('偏好版本无效：$e');
      return 0;
    }
    if (raw == null || raw < 0) return 0;
    if (raw > _currentVersion) {
      _log('偏好版本高于当前支持：$raw');
      return _currentVersion;
    }
    return raw;
  }

  Future<void> _runMigrations() async {
    var version = _readVersion();
    if (version >= _currentVersion) return;
    for (var v = version; v < _currentVersion; v++) {
      if (v < _migrations.length) {
        try {
          await _migrations[v](_prefs);
        } catch (e) {
          _log('迁移失败（版本 ${v + 1}）：$e');
          return;
        }
      }
      version = v + 1;
    }
    try {
      await _writer.setInt(prefsVersionKey, version);
    } catch (e) {
      _log('写入偏好版本失败：$e');
    }
  }

  Future<void> loadAll() async {
    try {
      await _prefs.ensureReady();
    } catch (e) {
      _log('偏好存储未就绪：$e');
      return;
    }
    final initiallyDirty = Set<PersistableSection>.of(_dirty);
    _loading = true;
    try {
      await _runMigrations();
      for (final section in _sections) {
        try {
          await section.load(_prefs);
        } catch (e) {
          _log('加载偏好段失败：$e');
        }
      }
    } finally {
      _loading = false;
      _dirty.removeAll(initiallyDirty);
    }
  }

  Future<void> resetAll() async {
    cancelPending();
    for (final section in _sections) {
      try {
        await section.resetToDefaults();
      } catch (e) {
        _log('重置偏好段失败：$e');
      }
    }
    markAllDirty();
  }

  void dispose() {
    if (_disposed) return;
    final hadPending = _persistTimer != null;
    _persistTimer?.cancel();
    _persistTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    if (hadPending) unawaited(persistNow());
    _disposed = true;
  }
}
