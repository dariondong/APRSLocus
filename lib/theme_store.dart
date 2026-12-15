import 'dart:async';
import 'dart:convert';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/contracts/key_value_store.dart';

import 'theme.dart';
import 'theme_icon_io.dart' if (dart.library.html) 'theme_icon_io_web.dart'
    as icon_io;
import 'theme_icons.dart';
import 'theme_model.dart';

class ThemeAbsorbResult {
  final Map<String, String> remap;

  final int skipped;

  const ThemeAbsorbResult(this.remap, this.skipped);

  bool get isEmpty => remap.isEmpty && skipped == 0;
}

class ThemeController extends ChangeNotifier {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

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


  Future<void> load(Object storage) async {
    String? readString(String key) {
      if (storage is KeyValueStore) return storage.getString(key);
      if (storage is SharedPreferences) return storage.getString(key);
      throw ArgumentError('Unsupported store');
    }

    Future<void> writeString(String key, String value) async {
      if (storage is KeyValueStore) {
        await storage.setString(key, value);
        return;
      }
      if (storage is SharedPreferences) {
        await storage.setString(key, value);
        return;
      }
      throw ArgumentError('Unsupported store');
    }

    try {
      final raw = readString(kPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final absorbed = await absorbImages(raw);
        var effective = raw;
        if (!absorbed.isEmpty) {
          effective = _remapJson(raw, absorbed.remap);
          try {
            await writeString(kPrefsKey, effective);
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

  void resetToDefaults() {
    _user.clear();
    _activeId = builtinPresets.first.id;
    revision++;
    notifyListeners();
  }

  Future<void> _warmIconStore() async {
    if (!icon_io.supportsFileIcons) return;
    try {
      await icon_io.warmImageStore();
    } catch (_) {}
    if (icon_io.iconStoreReady) {
      revision++;
      notifyListeners();
    }
  }

  Future<void> saveTo(Object storage) async {
    Future<void> writeString(String key, String value) async {
      if (storage is KeyValueStore) {
        await storage.setString(key, value);
        return;
      }
      if (storage is SharedPreferences) {
        await storage.setString(key, value);
        return;
      }
      throw ArgumentError('Unsupported store');
    }

    try {
      await writeString(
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
      final b64 = await icon_io.readImageBase64(ref);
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
      total += await icon_io.imageByteSize(ref);
    }
    return total;
  }

  Future<ThemeAbsorbResult> absorbImages(String rawJson) async {
    final embedded = embeddedImages(rawJson);
    if (embedded.isEmpty) return const ThemeAbsorbResult({}, 0);
    final outcome = await icon_io.storeEmbeddedImages(embedded);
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


  void applyColors({required bool isDark, Color? legacyPrimary}) {
    final t = active;
    final tokens = <String, Color>{};
    for (final token in kThemeColorTokens) {
      if (t.overridesColor(token.id)) {
        tokens[token.id] = t.colorOf(token.id, isDark: isDark);
      }
    }
    if (!t.overridesColor('accentFrom') && t.uniformAccent) {
      tokens['accentFrom'] = t.colorOf('primary', isDark: isDark);
    }
    if (!t.overridesColor('accentTo') && t.uniformAccent) {
      tokens['accentTo'] = t.colorOf('primary', isDark: isDark);
    }
    C.applyTheme(
      isDark: isDark,
      primary: tokens['primary'] ?? legacyPrimary,
      tokens: tokens,
      radius: t.radius,
    );
    C.density = kThemeDensityScale[t.density] ?? 1.0;
    final fm = themeFontOption(t.font);
    C.uiFont = fm?.family;
    C.uniformAccent = t.uniformAccent;
    C.surfaceAlpha = t.surfaceAlpha;

    final had = C.hasBackground;
    C.hasBackground = t.hasBackground;
    if (had != C.hasBackground) {
      revision++;
    }
  }


  Widget? buildBackdrop() => buildAppBackground() ?? buildMaterialWallpaper();

  Widget? buildMaterialWallpaper() {
    if (!C.materialWallpaper) return null;
    final base = C.materialBase;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.materialAccent, base, base],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
            child: CustomPaint(
              painter: _BackdropGrainPainter(C.dark ? Colors.white : Colors.black),
              size: Size.infinite,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -0.55),
                radius: 1.15,
                colors: [C.materialAccent, base.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: ColoredBox(
            color: (C.dark ? C.black : C.white).withValues(alpha: 0.10),
          ),
        ),
      ],
    );
  }

  Widget? buildAppBackground() {
    final t = active;
    if (!t.hasBackground) return null;
    final ref = t.background!;

    final layer = icon_io.buildBackgroundLayer(
      ref,
      fit: _boxFit(t.bgFit),
      tile: t.bgFit == 'tile',
      alignment: _align(t.bgAlign),
      scale: t.bgScale,
      fallback: () => const SizedBox.shrink(),
    );
    if (layer == null) return null;

    Widget w = layer;
    if (t.bgBlur > 0) {
      w = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: t.bgBlur, sigmaY: t.bgBlur),
        child: w,
      );
    }
    final veil = (C.dark ? C.black : C.white)
        .withValues(alpha: t.bgOpacity.clamp(kThemeBgOpacityMin, kThemeBgOpacityMax));
    return Stack(
      children: [
        Positioned.fill(child: w),
        Positioned.fill(child: ColoredBox(color: veil)),
      ],
    );
  }

  Widget? buildBgThumb(String ref) =>
      icon_io.buildFileImage(ref, fit: BoxFit.cover);

  Alignment _align(String a) {
    switch (a) {
      case 'top':
        return Alignment.topCenter;
      case 'bottom':
        return Alignment.bottomCenter;
      case 'left':
        return Alignment.centerLeft;
      case 'right':
        return Alignment.centerRight;
      case 'topLeft':
        return Alignment.topLeft;
      case 'topRight':
        return Alignment.topRight;
      case 'bottomLeft':
        return Alignment.bottomLeft;
      case 'bottomRight':
        return Alignment.bottomRight;
    }
    return Alignment.center;
  }

  BoxFit _boxFit(String fit) {
    switch (fit) {
      case 'contain':
        return BoxFit.contain;
      case 'stretch':
        return BoxFit.fill;
      case 'tile':
        return BoxFit.none;
    }
    return BoxFit.cover;
  }

  IconData iconFor(String slot, {bool active2 = false}) {
    final def = themeIconSlot(slot);
    final ref = active.iconOf(slot);
    if (ref != null && ref.startsWith('lib:')) {
      final ic = themeIconByName(ref.substring(4));
      if (ic != null) return ic;
    }
    final name = active2 && def?.defaultIconActive != null
        ? def!.defaultIconActive!
        : (def?.defaultIcon ?? 'help_outline_rounded');
    return themeIconByName(name) ?? Icons.help_outline_rounded;
  }

  Future<icon_io.IconImportResult> importBackground() =>
      icon_io.importBackgroundFromPicker();

  Color? tabAccent(String tabKey, {required bool isDark}) {
    final t = active;
    final hex = t.tabColors[tabKey];
    if (hex == null) return null;
    return parseHexColor(hex);
  }

  bool hasFileIcon(String slot) {
    final ref = active.iconOf(slot);
    return ref != null && ref.startsWith('file:');
  }

  String? textFor(String key) => active.textOf(key);

  Widget buildSlotIcon(
    String slot, {
    required double size,
    required Color color,
    IconData? fallbackIcon,
    bool selected = false,
  }) {
    final t = active;
    final ref = t.iconOf(slot);
    if (ref != null && ref.startsWith('lib:')) {
      final ic = themeIconByName(ref.substring(4));
      if (ic != null) return Icon(ic, size: size, color: color);
    }
    Widget libIcon() => Icon(
          fallbackIcon ?? iconFor(slot, active2: selected),
          size: size,
          color: color,
        );
    if (ref != null && ref.startsWith('file:')) {
      final w = icon_io.buildFileIcon(
        ref.substring(5),
        size: size,
        fallback: libIcon,
      );
      if (w != null) return w;
    }
    return libIcon();
  }
}

class _BackdropGrainPainter extends CustomPainter {
  final Color color;
  const _BackdropGrainPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = color.withValues(alpha: 0.022);
    const step = 22.0;
    var i = 0;
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = 0.0; x < size.width; x += step) {
        final dx = (i % 3) * (step / 3);
        canvas.drawCircle(Offset(x + dx, y), 0.7, paint);
        i++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropGrainPainter old) => old.color != color;
}
