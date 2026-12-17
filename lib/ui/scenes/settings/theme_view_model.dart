import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/app_theme_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../../model/theme.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class ThemeImportOutcome {
  final int importedCount;
  final int warningCount;
  final int skippedImages;
  final ThemeErrorCode? errorCode;

  const ThemeImportOutcome.ok({
    required this.importedCount,
    this.warningCount = 0,
    this.skippedImages = 0,
  }) : errorCode = null;

  const ThemeImportOutcome.fail(this.errorCode)
      : importedCount = 0,
        warningCount = 0,
        skippedImages = 0;

  bool get isOk => errorCode == null;
}

class ThemeState {
  final List<AppTheme> themes;
  final String activeId;
  final int revision;
  final bool darkMode;
  final bool withImages;
  final int imgBytes;
  final bool busy;

  const ThemeState({
    this.themes = const <AppTheme>[],
    this.activeId = 'builtin:default',
    this.revision = 0,
    this.darkMode = false,
    this.withImages = true,
    this.imgBytes = 0,
    this.busy = false,
  });

  AppTheme get activeTheme {
    for (final t in themes) {
      if (t.id == activeId) return t;
    }
    if (themes.isNotEmpty) return themes.first;
    return ThemeController.builtinPresets.first;
  }

  bool get editable => !activeTheme.builtin;

  bool get hasImgBytes => imgBytes > 0;

  bool get clipboardTooBig => withImages && imgBytes > 192 * 1024;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeState &&
          listEquals(other.themes, themes) &&
          other.activeId == activeId &&
          other.revision == revision &&
          other.darkMode == darkMode &&
          other.withImages == withImages &&
          other.imgBytes == imgBytes &&
          other.busy == busy;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(themes),
        activeId,
        revision,
        darkMode,
        withImages,
        imgBytes,
        busy,
      );
}

class ThemeViewModel extends ViewModel<ThemeState> {
  ThemeViewModel({
    required this._repo,
    ThemeController? controller,
    this._saveThemeFile,
  })  : _tc = controller ?? ThemeController.instance,
        super(const ThemeState()) {
    exportAllCommand = Command0<String?>(_exportAll);
    exportOneCommand = Command1<String?, AppTheme>(_exportOne);
    applyImportedCommand = Command1<ThemeImportOutcome, String>(_applyImported);
    exportAllCommand.addListener(_sync);
    exportOneCommand.addListener(_sync);
    applyImportedCommand.addListener(_sync);
    _repo.addListener(_sync);
    _tc.addListener(_sync);
    _sync();
    unawaited(refreshImageSize());
  }

  final AppThemeRepository _repo;
  final ThemeController _tc;
  final Future<String?> Function(String fileName, String content)?
      _saveThemeFile;

  late final Command0<String?> exportAllCommand;
  late final Command1<String?, AppTheme> exportOneCommand;
  late final Command1<ThemeImportOutcome, String> applyImportedCommand;

  bool _withImages = true;
  int _imgBytes = 0;
  bool _manualBusy = false;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = ThemeState(
      themes: List<AppTheme>.unmodifiable(_tc.all),
      activeId: _tc.activeId,
      revision: _tc.revision,
      darkMode: _repo.darkMode,
      withImages: _withImages,
      imgBytes: _imgBytes,
      busy: _manualBusy ||
          exportAllCommand.running ||
          exportOneCommand.running ||
          applyImportedCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> refreshImageSize() async {
    try {
      final n = await _tc.imagesTotalBytes();
      if (_disposed) return;
      _imgBytes = n;
      _sync();
    } on Object catch (error) {
      debugPrint('ThemeViewModel refreshImageSize failed: $error');
    }
  }

  void _commit() {
    final d = _tc.active.dark;
    if (d != null && d != _repo.darkMode) _repo.darkMode = d;
    _repo.applySavedTheme();
    _repo.persist();
    _repo.notifyChanged();
    _sync();
  }

  void selectTheme(String id) {
    if (_disposed) return;
    _tc.setActive(id);
    _commit();
  }

  void duplicateTheme(AppTheme src) {
    if (_disposed) return;
    final copy = _tc.duplicateOf(src);
    _tc.upsert(copy);
    _tc.setActive(copy.id);
    _commit();
  }

  void deleteTheme(String id) {
    if (_disposed) return;
    _tc.remove(id);
    _commit();
  }

  void renameActive(String name) {
    mutateActive((t) {
      t.name = _tc.uniqueName(name);
    });
  }

  void mutateActive(void Function(AppTheme t) f) {
    if (_disposed || !state.editable) return;
    final t = _tc.active;
    f(t);
    _tc.upsert(t);
    _commit();
  }

  void resetAllActive() {
    mutateActive((t) {
      t.colors.clear();
      t.texts.clear();
      t.icons.clear();
      t.radius = kThemeDefaultRadius;
    });
  }

  void setWithImages(bool value) {
    if (_disposed) return;
    _withImages = value;
    _sync();
  }

  void setBusy(bool value) {
    if (_disposed) return;
    _manualBusy = value;
    _sync();
  }

  Future<Result<String?>> _exportAll() async {
    final saver = _saveThemeFile;
    if (saver == null) return const Ok<String?>(null);
    try {
      final json = await _tc.exportBundleJson(includeImages: _withImages);
      if (_disposed) return const Ok<String?>(null);
      final path = await saver(themeFileName(DateTime.now()), json);
      return Ok<String?>(path);
    } on Object catch (error) {
      debugPrint('ThemeViewModel exportAll failed: $error');
      return const Ok<String?>(null);
    }
  }

  Future<Result<String?>> _exportOne(AppTheme t) async {
    final saver = _saveThemeFile;
    if (saver == null) return const Ok<String?>(null);
    try {
      final json = await _tc.exportOneJson(t, includeImages: _withImages);
      if (_disposed) return const Ok<String?>(null);
      final path = await saver(themeFileName(DateTime.now()), json);
      return Ok<String?>(path);
    } on Object catch (error) {
      debugPrint('ThemeViewModel exportOne failed: $error');
      return const Ok<String?>(null);
    }
  }

  Future<Result<ThemeImportOutcome>> _applyImported(String text) async {
    try {
      var absorb = const ThemeAbsorbResult({}, 0);
      try {
        absorb = await _tc.absorbImages(text);
      } on Object catch (error) {
        debugPrint('ThemeViewModel absorbImages failed: $error');
      }
      if (_disposed) {
        return const Ok<ThemeImportOutcome>(
          ThemeImportOutcome.fail(ThemeErrorCode.empty),
        );
      }
      final bundle = parseThemeJson(text, imageRemap: absorb.remap);
      for (final t in bundle.themes) {
        _tc.upsert(t);
      }
      _tc.setActive(bundle.themes.first.id);
      _commit();
      unawaited(refreshImageSize());
      return Ok<ThemeImportOutcome>(
        ThemeImportOutcome.ok(
          importedCount: bundle.themes.length,
          warningCount: bundle.warnings.length,
          skippedImages: absorb.skipped,
        ),
      );
    } on ThemeException catch (e) {
      return Ok<ThemeImportOutcome>(ThemeImportOutcome.fail(e.code));
    } on Object catch (error) {
      debugPrint('ThemeViewModel applyImported failed: $error');
      return const Ok<ThemeImportOutcome>(
        ThemeImportOutcome.fail(ThemeErrorCode.notTheme),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    _tc.removeListener(_sync);
    exportAllCommand.removeListener(_sync);
    exportOneCommand.removeListener(_sync);
    applyImportedCommand.removeListener(_sync);
    exportAllCommand.dispose();
    exportOneCommand.dispose();
    applyImportedCommand.dispose();
    super.dispose();
  }
}
