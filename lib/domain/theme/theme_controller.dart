import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../contracts/persistable_section.dart';
import '../contracts/theme_asset_store.dart';
import '../../model/theme.dart';
import '../contracts/pref_writer.dart';
import '../contracts/pref_reader.dart';

class ThemeAbsorbResult {
  final Map<String, String> remap;

  final int skipped;

  const ThemeAbsorbResult(this.remap, this.skipped);

  bool get isEmpty => remap.isEmpty && skipped == 0;
}

class ThemeController extends ChangeNotifier implements PersistableSection {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  ThemeAssetStore get _assets => ThemeAssetStoreRegistry.current;

  static const String kPrefsKey = 'themeBundle';

  final List<AppTheme> _user = [];

  String _activeId = '';

  int revision = 0;

  bool _loaded = false;

  bool get loaded => _loaded;

  static final List<AppTheme> builtinPresets = [
    AppTheme(id: 'builtin:default', name: '默认', builtin: true),
    AppTheme(
      id: 'builtin:ocean',
      name: '海洋',
      builtin: true,
      colors: {
        'primary': '0E7490',
        'background': 'F0F6F9',
        'backgroundSoft': 'E4EFF4',
        'textPrimary': '17313A',
        'textSecondary': '48646E',
        'info': '0EA5A4',
      },
    ),
    AppTheme(
      id: 'builtin:forest',
      name: '森林',
      builtin: true,
      colors: {
        'primary': '15803D',
        'background': 'F1F7F2',
        'backgroundSoft': 'E6F0E8',
        'textPrimary': '1B2E20',
        'textSecondary': '4C6552',
        'success': '15803D',
      },
    ),
    AppTheme(
      id: 'builtin:midnight',
      name: '暗夜',
      builtin: true,
      dark: true,
      colors: {
        'primary': '818CF8',
        'surface': '131A26',
        'background': '0B1017',
        'backgroundSoft': '151D2B',
        'textPrimary': 'E8ECF5',
        'textSecondary': '9AA7BC',
        'divider': '232C3D',
      },
      radius: 12,
    ),
    AppTheme(
      id: 'builtin:sunset',
      name: '日落',
      builtin: true,
      colors: {
        'primary': 'EA580C',
        'background': 'FBF4EE',
        'backgroundSoft': 'F6E8DC',
        'textPrimary': '3A2416',
        'textSecondary': '6B5346',
        'warning': 'C2410C',
      },
    ),
    AppTheme(
      id: 'builtin:contrast',
      name: '高对比',
      builtin: true,
      colors: {
        'primary': '0B5FFF',
        'surface': 'FFFFFF',
        'background': 'FFFFFF',
        'backgroundSoft': 'F2F4F8',
        'textPrimary': '000000',
        'textSecondary': '2B3445',
        'textMuted': '4A5568',
        'divider': '9AA5B5',
        'dividerStrong': '6B7686',
        'success': '0F7A38',
        'warning': 'A65A00',
        'danger': 'C4103A',
      },
      radius: 8,
    ),
    AppTheme(
      id: 'builtin:graphite',
      name: '石墨',
      builtin: true,
      dark: true,
      colors: {
        'primary': '22D3EE',
        'accentFrom': '22D3EE',
        'accentTo': '0891B2',
        'surface': '171B21',
        'surfaceAlt': '1F242C',
        'background': '0E1116',
        'backgroundSoft': '171C23',
        'textPrimary': 'E7EBF0',
        'textSecondary': '9BA6B4',
        'textMuted': '6B7684',
        'divider': '262D36',
        'dividerStrong': '39424E',
        'scrim': '05070A',
      },
      radius: 10,
      uniformAccent: true,
    ),
    AppTheme(
      id: 'builtin:sakura',
      name: '樱花',
      builtin: true,
      colors: {
        'primary': 'DB2777',
        'accentFrom': 'F472B6',
        'accentTo': 'BE185D',
        'background': 'FDF4F8',
        'backgroundSoft': 'FAE8F1',
        'surface': 'FFFFFF',
        'surfaceAlt': 'F7E9F0',
        'textPrimary': '3B1F2B',
        'textSecondary': '7A5566',
        'textMuted': 'A98C99',
        'divider': 'F0DCE6',
        'dividerStrong': 'E0C3D1',
      },
      radius: 18,
      uniformAccent: true,
    ),
    AppTheme(
      id: 'builtin:terminal',
      name: '终端',
      builtin: true,
      dark: true,
      colors: {
        'primary': '4ADE80',
        'accentFrom': '4ADE80',
        'accentTo': '15803D',
        'surface': '101510',
        'surfaceAlt': '182018',
        'background': '080B08',
        'backgroundSoft': '101710',
        'textPrimary': 'D7F5DE',
        'textSecondary': '86A88E',
        'textMuted': '5E7A66',
        'divider': '1E2A1E',
        'dividerStrong': '2F4030',
        'scrim': '040604',
      },
      radius: 4,
      uniformAccent: true,
    ),
    AppTheme(
      id: 'builtin:amber',
      name: '琥珀',
      builtin: true,
      colors: {
        'primary': 'B45309',
        'accentFrom': 'F59E0B',
        'accentTo': '92400E',
        'background': 'FBF6EE',
        'backgroundSoft': 'F5EAD8',
        'surface': 'FFFDF8',
        'surfaceAlt': 'F3E7D3',
        'textPrimary': '33240F',
        'textSecondary': '6B5333',
        'textMuted': '9A8666',
        'divider': 'EBDFC9',
        'dividerStrong': 'D8C6A6',
      },
      radius: 14,
      uniformAccent: true,
    ),
    AppTheme(
      id: 'builtin:newyear',
      name: '新年',
      builtin: true,
      dark: true,
      description: '红金新年主题',
      colors: {
        'primary': 'E63946',
        'accentFrom': 'FFD166',
        'accentTo': 'E63946',
        'surface': '221013',
        'surfaceAlt': '2F151A',
        'background': '12070A',
        'backgroundSoft': '1C0C0F',
        'textPrimary': 'FFF4E1',
        'textSecondary': 'E7B9A6',
        'textMuted': 'B58A76',
        'divider': '3D1D23',
        'dividerStrong': '5E2A32',
        'scrim': '050203',
        'success': '3DDC97',
        'warning': 'FFB703',
        'danger': 'FF6B6B',
        'info': 'FFD166',
      },
      radius: 18,
    ),
  ];

  List<AppTheme> get all => [...builtinPresets, ..._user];

  List<AppTheme> get userThemes => List.unmodifiable(_user);

  String get activeId => _activeId;

  AppTheme? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  AppTheme get active => byId(_activeId) ?? all.first;

  bool get isDefault => active.id == 'builtin:default' && active.isEmpty;


  @override
  Set<String> get prefKeys => const {kPrefsKey};

  @override
  Future<void> load(PrefReader storage) async {
    try {
      final raw = storage.getString(kPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final absorbed = await absorbImages(raw);
        var effective = raw;
        if (!absorbed.isEmpty) {
          effective = _remapJson(raw, absorbed.remap);
          try {
            if (storage is PrefWriter) {
              await (storage as PrefWriter).setString(kPrefsKey, effective);
            }
          } catch (_) {}
        }
        final d = jsonDecode(effective);
        if (d is Map) {
          _user.clear();
          final list = d['themes'];
          if (list is List) {
            for (final e in list) {
              final t = AppTheme.fromJson(e);
              if (t != null) {
                t.builtin = false;
                _user.add(t);
              }
            }
          }
          _activeId = '${d['active'] ?? ''}';
        }
      }
    } catch (_) {
      _user.clear();
      _activeId = '';
    }
    if (byId(_activeId) == null) _activeId = builtinPresets.first.id;
    _loaded = true;
    unawaited(_warmIconStore());
    revision++;
    notifyListeners();
  }

  @override
  Future<void> resetToDefaults() async {
    _user.clear();
    _activeId = builtinPresets.first.id;
    revision++;
    notifyListeners();
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await saveTo(writer);
  }

  Future<void> _warmIconStore() async {
    if (!_assets.supportsFileIcons) return;
    try {
      await _assets.warmImageStore();
    } catch (_) {}
    if (_assets.iconStoreReady) {
      revision++;
      notifyListeners();
    }
  }

  Future<void> saveTo(PrefWriter storage) async {
    try {
      await storage.setString(
        kPrefsKey,
        jsonEncode({
          'active': _activeId,
          'themes': [for (final t in _user) t.toJson()],
        }),
      );
    } catch (_) {}
  }

  Future<String> exportBundleJson({bool includeImages = false}) async {
    final json = encodeThemeJson(
      ThemeBundle(themes: _user, activeId: _activeId)
          .toJson(includeBuiltin: false),
    );
    if (!includeImages) return json;
    return attachImages(json, await _collectImages(_user));
  }

  Future<String> exportOneJson(AppTheme t, {bool includeImages = false}) async {
    final json = encodeThemeJson({
      'kind': kThemeKind,
      'schema': kThemeSchema,
      'active': t.id,
      'theme': t.toJson(),
    });
    if (!includeImages) return json;
    return attachImages(json, await _collectImages([t]));
  }

  Future<Map<String, String>> collectImagesForExport() =>
      _collectImages(_user);

  Future<Map<String, String>> _collectImages(List<AppTheme> themes) async {
    final refs = <String>{};
    for (final t in themes) {
      final bg = t.background;
      if (bg != null) refs.add(bg);
      for (final v in t.icons.values) {
        if (v.startsWith('file:')) refs.add(v);
      }
    }
    final out = <String, String>{};
    for (final ref in refs) {
      final b64 = await _assets.readImageBase64(ref);
      if (b64 != null) out[ref.substring(5)] = b64;
    }
    return out;
  }

  Future<int> imagesTotalBytes() async {
    final refs = <String>{};
    for (final t in _user) {
      final bg = t.background;
      if (bg != null) refs.add(bg);
      for (final v in t.icons.values) {
        if (v.startsWith('file:')) refs.add(v);
      }
    }
    var total = 0;
    for (final ref in refs) {
      total += await _assets.imageByteSize(ref);
    }
    return total;
  }

  Future<ThemeAbsorbResult> absorbImages(String rawJson) async {
    final embedded = embeddedImages(rawJson);
    if (embedded.isEmpty) return const ThemeAbsorbResult({}, 0);
    final outcome = await _assets.storeEmbeddedImages(embedded);
    return ThemeAbsorbResult(outcome.remap, outcome.skipped);
  }

  String _remapJson(String json, Map<String, String> remap) {
    final effective = stripImages(json);
    if (remap.isEmpty) return effective;
    try {
      final bundle = parseThemeJson(effective);
      for (final t in bundle.themes) {
        t.background = remapRef(t.background, remap);
        for (final e in t.icons.entries.toList()) {
          t.icons[e.key] = remapRef(e.value, remap) ?? e.value;
        }
      }
      return encodeThemeJson(
        ThemeBundle(themes: bundle.themes, activeId: bundle.activeId)
            .toJson(includeBuiltin: false),
      );
    } catch (_) {
      return effective;
    }
  }


  void upsert(AppTheme t) {
    t.builtin = false;
    if (builtinPresets.any((b) => b.id == t.id)) {
      t.id = 'u${DateTime.now().millisecondsSinceEpoch}';
    }
    final i = _user.indexWhere((x) => x.id == t.id);
    if (i >= 0) {
      _user[i] = t;
    } else {
      _user.add(t);
    }
    revision++;
    notifyListeners();
  }

  void remove(String id) {
    _user.removeWhere((t) => t.id == id);
    if (_activeId == id) _activeId = builtinPresets.first.id;
    revision++;
    notifyListeners();
  }

  void setActive(String id) {
    if (byId(id) == null) return;
    _activeId = id;
    revision++;
    notifyListeners();
  }

  AppTheme duplicateOf(AppTheme src, {String? name}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return AppTheme(
      id: 'u$now',
      name: name ?? _uniqueName(src.name),
      colors: Map<String, String>.from(src.colors),
      radius: src.radius,
      texts: Map<String, String>.from(src.texts),
      icons: Map<String, String>.from(src.icons),
      dark: src.dark,
    );
  }

  String _uniqueName(String base) {
    final taken = all.map((t) => t.name).toSet();
    if (!taken.contains(base)) return base;
    for (var i = 2; i < 999; i++) {
      final n = '$base $i';
      if (!taken.contains(n)) return n;
    }
    return base;
  }

  String uniqueName(String base) => _uniqueName(base);

  bool hasFileIcon(String slot) {
    final ref = active.iconOf(slot);
    return ref != null && ref.startsWith('file:');
  }

  String? textFor(String key) => active.textOf(key);
}
