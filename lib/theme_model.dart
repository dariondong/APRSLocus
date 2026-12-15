import 'dart:convert';

import 'package:flutter/material.dart' show Color;


const String kThemeKind = 'aprslocus-theme';

const int kThemeSchema = 1;

class ThemeColorToken {
  final String id;
  final Color light;
  final Color dark;

  const ThemeColorToken(this.id, this.light, this.dark);
}

const List<ThemeColorToken> kThemeColorTokens = [
  ThemeColorToken('primary', Color(0xFF2563EB), Color(0xFF2563EB)),
  ThemeColorToken('surface', Color(0xFFFFFFFF), Color(0xFF1E2530)),
  ThemeColorToken('background', Color(0xFFF3F5F9), Color(0xFF12161E)),
  ThemeColorToken('backgroundSoft', Color(0xFFEDF1F7), Color(0xFF1B2230)),
  ThemeColorToken('textPrimary', Color(0xFF253044), Color(0xFFE6EAF2)),
  ThemeColorToken('textSecondary', Color(0xFF637083), Color(0xFFAAB4C5)),
  ThemeColorToken('textMuted', Color(0xFF94A0B2), Color(0xFF7A8699)),
  ThemeColorToken('divider', Color(0xFFE5E9F0), Color(0xFF2A3344)),
  ThemeColorToken('success', Color(0xFF16A34A), Color(0xFF16A34A)),
  ThemeColorToken('warning', Color(0xFFD97706), Color(0xFFD97706)),
  ThemeColorToken('danger', Color(0xFFE11D48), Color(0xFFE11D48)),
  ThemeColorToken('info', Color(0xFF0E7490), Color(0xFF0E7490)),
  ThemeColorToken('surfaceAlt', Color(0xFFEDF0F5), Color(0xFF232B39)),
  ThemeColorToken('dividerStrong', Color(0xFFD2DAE4), Color(0xFF39445A)),
  ThemeColorToken('scrim', Color(0xFF141A26), Color(0xFF0C0F14)),
  ThemeColorToken('accentFrom', Color(0xFF2563EB), Color(0xFF2563EB)),
  ThemeColorToken('accentTo', Color(0xFF1D4ED8), Color(0xFF1D4ED8)),
];

ThemeColorToken? themeColorToken(String id) {
  for (final t in kThemeColorTokens) {
    if (t.id == id) return t;
  }
  return null;
}

const double kThemeMinRadius = 0.0;
const double kThemeMaxRadius = 28.0;
const double kThemeDefaultRadius = 16.0;

const double kThemeBgOpacityMin = 0.05;
const double kThemeBgOpacityMax = 0.6;
const double kThemeBgOpacityDefault = 0.3;
const double kThemeBgBlurMax = 30.0;
const double kThemeBgBlurDefault = 6.0;

const List<String> kThemeBgFits = ['cover', 'contain', 'stretch', 'tile'];

const List<String> kThemeBgAligns = [
  'center', 'top', 'bottom', 'left', 'right',
  'topLeft', 'topRight', 'bottomLeft', 'bottomRight',
];

const double kThemeBgScaleMin = 0.5;
const double kThemeBgScaleMax = 2.0;

const List<String> kThemeDensities = ['compact', 'normal', 'comfortable'];
const Map<String, double> kThemeDensityScale = {
  'compact': 0.85,
  'normal': 1.0,
  'comfortable': 1.2,
};

class ThemeFontOption {
  final String id;

  final String? family;

  const ThemeFontOption(this.id, this.family);
}

const List<ThemeFontOption> kThemeFonts = [
  ThemeFontOption('default', null),
  ThemeFontOption('systemUi', 'system-ui'),
  ThemeFontOption('segoe', 'Segoe UI'),
  ThemeFontOption('pingfang', 'PingFang SC'),
  ThemeFontOption('yahei', 'Microsoft YaHei'),
  ThemeFontOption('notoSans', 'Noto Sans'),
  ThemeFontOption('mono', 'monospace'),
];

ThemeFontOption? themeFontOption(String id) {
  for (final f in kThemeFonts) {
    if (f.id == id) return f;
  }
  return null;
}

const List<String> kThemeTabKeys = [
  'tabMap', 'tabStations', 'tabMessages', 'tabPackets', 'tabSettings',
];

Color? parseHexColor(String? raw) {
  final h = (raw ?? '').trim().replaceAll('#', '').toUpperCase();
  if (h.length != 6 && h.length != 8) return null;
  final v = int.tryParse(h, radix: 16);
  if (v == null) return null;
  return Color(h.length == 6 ? (0xFF000000 | v) : v);
}

String hexOfColor(Color c) {
  final r = (c.r * 255).round().clamp(0, 255);
  final g = (c.g * 255).round().clamp(0, 255);
  final b = (c.b * 255).round().clamp(0, 255);
  return ((r << 16) | (g << 8) | b).toRadixString(16).padLeft(6, '0').toUpperCase();
}

class AppTheme {
  String id;

  String name;

  bool builtin;

  bool? dark;

  final Map<String, String> colors;

  double radius;

  final Map<String, String> texts;

  final Map<String, String> icons;

  String? background;

  double bgOpacity;

  double bgBlur;

  String bgFit;

  String bgAlign;

  double bgScale;

  double surfaceAlpha;

  String density;

  String font;

  final Map<String, String> tabColors;

  String author;
  String description;

  bool uniformAccent;

  List<String> previewSwatches;

  AppTheme({
    required this.id,
    required this.name,
    this.builtin = false,
    this.dark,
    Map<String, String>? colors,
    double? radius,
    Map<String, String>? texts,
    Map<String, String>? icons,
    this.background,
    double? bgOpacity,
    double? bgBlur,
    String? bgFit,
    String? bgAlign,
    double? bgScale,
    double? surfaceAlpha,
    String? density,
    String? font,
    Map<String, String>? tabColors,
    this.author = '',
    this.description = '',
    bool? uniformAccent,
    List<String>? previewSwatches,
  })  : colors = colors ?? <String, String>{},
        radius = radius ?? kThemeDefaultRadius,
        texts = texts ?? <String, String>{},
        icons = icons ?? <String, String>{},
        bgOpacity = bgOpacity ?? kThemeBgOpacityDefault,
        bgBlur = bgBlur ?? kThemeBgBlurDefault,
        bgFit = (bgFit != null && kThemeBgFits.contains(bgFit)) ? bgFit : 'cover',
        bgAlign =
            (bgAlign != null && kThemeBgAligns.contains(bgAlign)) ? bgAlign : 'center',
        bgScale = (bgScale ?? 1.0).clamp(kThemeBgScaleMin, kThemeBgScaleMax),
        surfaceAlpha = (surfaceAlpha ?? 0.85).clamp(0.3, 1.0),
        density =
            (density != null && kThemeDensities.contains(density)) ? density : 'normal',
        font = (font != null && themeFontOption(font) != null) ? font : 'default',
        tabColors = tabColors ?? <String, String>{},
        uniformAccent = uniformAccent ?? false,
        previewSwatches = previewSwatches ?? <String>[];

  bool get isEmpty =>
      colors.isEmpty &&
      texts.isEmpty &&
      icons.isEmpty &&
      radius == kThemeDefaultRadius &&
      background == null &&
      tabColors.isEmpty &&
      density == 'normal' &&
      font == 'default' &&
      surfaceAlpha == 0.85;

  bool get hasBackground => background != null && background!.startsWith('file:');

  AppTheme copy() => AppTheme(
        id: id,
        name: name,
        builtin: builtin,
        dark: dark,
        colors: Map<String, String>.from(colors),
        radius: radius,
        texts: Map<String, String>.from(texts),
        icons: Map<String, String>.from(icons),
        background: background,
        bgOpacity: bgOpacity,
        bgBlur: bgBlur,
        bgFit: bgFit,
        bgAlign: bgAlign,
        bgScale: bgScale,
        surfaceAlpha: surfaceAlpha,
        density: density,
        font: font,
        tabColors: Map<String, String>.from(tabColors),
        author: author,
        description: description,
        uniformAccent: uniformAccent,
        previewSwatches: List<String>.from(previewSwatches),
      );

  Color colorOf(String tokenId, {required bool isDark}) {
    final t = themeColorToken(tokenId);
    final fallback = t == null
        ? const Color(0xFF000000)
        : (isDark ? t.dark : t.light);
    final hex = colors[tokenId];
    if (hex == null) return fallback;
    return parseHexColor(hex) ?? fallback;
  }

  bool overridesColor(String tokenId) => colors.containsKey(tokenId);

  String? textOf(String key) {
    final v = texts[key];
    if (v == null || v.isEmpty) return null;
    return v;
  }

  String? iconOf(String slot) {
    final v = icons[slot];
    if (v == null || v.isEmpty) return null;
    return v;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        if (builtin) 'builtin': true,
        if (dark != null) 'dark': dark,
        if (colors.isNotEmpty) 'colors': colors,
        if (radius != kThemeDefaultRadius) 'radius': radius,
        if (texts.isNotEmpty) 'texts': texts,
        if (icons.isNotEmpty) 'icons': icons,
        if (tabColors.isNotEmpty) 'tabColors': tabColors,
        if (density != 'normal') 'density': density,
        if (font != 'default') 'font': font,
        if (surfaceAlpha != 0.85) 'surfaceAlpha': surfaceAlpha,
        if (author.isNotEmpty) 'author': author,
        if (description.isNotEmpty) 'description': description,
        if (uniformAccent) 'uniformAccent': true,
        if (previewSwatches.isNotEmpty) 'previewSwatches': previewSwatches,
        if (background != null) ...{
          'background': background,
          'bgOpacity': bgOpacity,
          'bgBlur': bgBlur,
          'bgFit': bgFit,
          if (bgAlign != 'center') 'bgAlign': bgAlign,
          if (bgScale != 1.0) 'bgScale': bgScale,
        },
      };

  static AppTheme? fromJson(Object? raw, {List<String>? warnings}) {
    if (raw is! Map) return null;
    final id = '${raw['id'] ?? ''}'.trim();
    if (id.isEmpty) return null;
    final t = AppTheme(
      id: id,
      name: '${raw['name'] ?? id}'.trim(),
      builtin: raw['builtin'] == true,
      dark: raw['dark'] is bool ? raw['dark'] as bool : null,
    );
    final r = raw['radius'];
    if (r is num) {
      t.radius = r.toDouble().clamp(kThemeMinRadius, kThemeMaxRadius);
    }
    final c = raw['colors'];
    if (c is Map) {
      for (final e in c.entries) {
        final key = '${e.key}';
        final val = '${e.value}';
        if (themeColorToken(key) == null || parseHexColor(val) == null) {
          warnings?.add('colors.$key');
          continue;
        }
        t.colors[key] = val.trim().replaceAll('#', '').toUpperCase();
      }
    }
    final tx = raw['texts'];
    if (tx is Map) {
      for (final e in tx.entries) {
        final key = '${e.key}';
        if (!kThemeTextKeys.contains(key)) {
          warnings?.add('texts.$key');
          continue;
        }
        final v = '${e.value}';
        if (v.trim().isEmpty) continue;
        t.texts[key] = v;
      }
    }
    final bg = raw['background'];
    if (bg is String && isValidIconRef(bg) && bg.startsWith('file:')) {
      t.background = bg;
      final o = raw['bgOpacity'];
      if (o is num) {
        t.bgOpacity = o.toDouble().clamp(kThemeBgOpacityMin, kThemeBgOpacityMax);
      }
      final b = raw['bgBlur'];
      if (b is num) {
        t.bgBlur = b.toDouble().clamp(0.0, kThemeBgBlurMax);
      }
      final f = raw['bgFit'];
      if (f is String && kThemeBgFits.contains(f)) t.bgFit = f;
      final al = raw['bgAlign'];
      if (al is String && kThemeBgAligns.contains(al)) t.bgAlign = al;
      final sc = raw['bgScale'];
      if (sc is num) {
        t.bgScale = sc.toDouble().clamp(kThemeBgScaleMin, kThemeBgScaleMax);
      }
    } else if (bg != null) {
      warnings?.add('background');
    }
    final tc = raw['tabColors'];
    if (tc is Map) {
      for (final e in tc.entries) {
        final key = '${e.key}';
        final val = '${e.value}';
        if (!kThemeTabKeys.contains(key) || parseHexColor(val) == null) {
          warnings?.add('tabColors.$key');
          continue;
        }
        t.tabColors[key] = val.trim().replaceAll('#', '').toUpperCase();
      }
    }
    final dn = raw['density'];
    if (dn is String && kThemeDensities.contains(dn)) t.density = dn;
    final fn = raw['font'];
    if (fn is String && themeFontOption(fn) != null) t.font = fn;
    final sa = raw['surfaceAlpha'];
    if (sa is num) t.surfaceAlpha = sa.toDouble().clamp(0.3, 1.0);
    final au = raw['author'];
    if (au is String) t.author = au.trim();
    final de = raw['description'];
    if (de is String) t.description = de.trim();
    if (raw['uniformAccent'] is bool) {
      t.uniformAccent = raw['uniformAccent'] as bool;
    }
    final pv = raw['previewSwatches'];
    if (pv is List) {
      for (final e in pv) {
        final v = '$e';
        if (parseHexColor(v) != null) t.previewSwatches.add(v.toUpperCase());
        if (t.previewSwatches.length >= 5) break;
      }
    }
    final ic = raw['icons'];
    if (ic is Map) {
      for (final e in ic.entries) {
        final slot = '${e.key}';
        final v = '${e.value}';
        if (!kThemeIconSlots.any((s) => s.id == slot)) {
          warnings?.add('icons.$slot');
          continue;
        }
        if (!isValidIconRef(v)) {
          warnings?.add('icons.$slot');
          continue;
        }
        t.icons[slot] = v;
      }
    }
    return t;
  }
}

const String kThemeImagesField = 'images';

const int kThemePackMaxBytes = 24 * 1024 * 1024;

String attachImages(String json, Map<String, String> images) {
  if (images.isEmpty) return json;
  Object? raw;
  try {
    raw = jsonDecode(json);
  } catch (_) {
    return json;
  }
  if (raw is! Map) return json;
  final out = <String, Object?>{};
  raw.forEach((k, v) => out['$k'] = v);
  out[kThemeImagesField] = images;
  return encodeThemeJson(out);
}

Map<String, String> embeddedImages(String json) {
  final out = <String, String>{};
  Object? raw;
  try {
    raw = jsonDecode(json);
  } catch (_) {
    return out;
  }
  if (raw is! Map) return out;
  final m = raw[kThemeImagesField];
  if (m is! Map) return out;
  m.forEach((k, v) {
    final name = '$k';
    final data = '$v';
    if (data.isEmpty) return;
    if (!isValidIconRef('file:$name')) return;
    out[name] = data;
  });
  return out;
}

String stripImages(String json) {
  Object? raw;
  try {
    raw = jsonDecode(json);
  } catch (_) {
    return json;
  }
  if (raw is! Map) return json;
  if (!raw.containsKey(kThemeImagesField)) return json;
  final out = <String, Object?>{};
  raw.forEach((k, v) {
    if ('$k' != kThemeImagesField) out['$k'] = v;
  });
  return encodeThemeJson(out);
}

String? remapRef(String? ref, Map<String, String> oldToNew) {
  if (ref == null) return null;
  if (!ref.startsWith('file:')) return ref;
  final name = ref.substring(5);
  final hit = oldToNew[name];
  return hit == null ? ref : 'file:$hit';
}

bool isValidIconRef(String ref) {
  if (ref.startsWith('lib:')) {
    return RegExp(r'^lib:[A-Za-z][A-Za-z0-9_]*$').hasMatch(ref);
  }
  if (ref.startsWith('file:')) {
    final name = ref.substring(5);
    return RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name) && name.contains('.');
  }
  return false;
}

class ThemeBundle {
  final List<AppTheme> themes;
  String activeId;
  final List<String> warnings;

  ThemeBundle({
    required this.themes,
    required this.activeId,
    this.warnings = const [],
  });

  AppTheme? get active {
    for (final t in themes) {
      if (t.id == activeId) return t;
    }
    return themes.isEmpty ? null : themes.first;
  }

  AppTheme? byId(String id) {
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }

  Map<String, Object?> toJson({bool includeBuiltin = true}) => {
        'kind': kThemeKind,
        'schema': kThemeSchema,
        'active': activeId,
        'themes': [
          for (final t in themes)
            if (includeBuiltin || !t.builtin) t.toJson(),
        ],
      };
}

String encodeThemeJson(Object payload) =>
    const JsonEncoder.withIndent('  ').convert(payload);

enum ThemeErrorCode { notJson, notTheme, schemaNewer, empty, noThemes }

class ThemeException implements Exception {
  final ThemeErrorCode code;
  final String? detail;

  const ThemeException(this.code, [this.detail]);

  @override
  String toString() =>
      'ThemeException($code${detail == null ? '' : ': $detail'})';
}

ThemeBundle parseThemeJson(String text, {Map<String, String> imageRemap = const {}}) {
  Object? raw;
  try {
    raw = jsonDecode(text);
  } catch (e) {
    throw ThemeException(ThemeErrorCode.notJson, '$e');
  }
  if (raw is! Map) throw const ThemeException(ThemeErrorCode.notTheme);
  if (raw['kind'] != kThemeKind) {
    throw const ThemeException(ThemeErrorCode.notTheme);
  }
  final schema = raw['schema'];
  if (schema is! int) throw const ThemeException(ThemeErrorCode.notTheme);
  if (schema > kThemeSchema) {
    throw ThemeException(ThemeErrorCode.schemaNewer, 'schema=$schema');
  }

  final warnings = <String>[];
  final themes = <AppTheme>[];

  final one = raw['theme'];
  if (one is Map) {
    final t = AppTheme.fromJson(one, warnings: warnings);
    if (t != null) themes.add(t);
  }
  final many = raw['themes'];
  if (many is List) {
    for (final e in many) {
      final t = AppTheme.fromJson(e, warnings: warnings);
      if (t != null) themes.add(t);
    }
  }
  if (themes.isEmpty) {
    throw const ThemeException(ThemeErrorCode.noThemes);
  }

  if (imageRemap.isNotEmpty) {
    for (final t in themes) {
      t.background = remapRef(t.background, imageRemap);
      for (final e in t.icons.entries.toList()) {
        t.icons[e.key] = remapRef(e.value, imageRemap) ?? e.value;
      }
    }
  }

  for (final t in themes) {
    t.builtin = false;
  }

  var active = '${raw['active'] ?? ''}';
  if (!themes.any((t) => t.id == active)) active = themes.first.id;
  return ThemeBundle(themes: themes, activeId: active, warnings: warnings);
}

String themeFileName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'APRSLocus_theme_${now.year}${two(now.month)}${two(now.day)}'
      '_${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
}


class ThemeIconSlot {
  final String id;
  final String defaultIcon;

  final String? defaultIconActive;

  const ThemeIconSlot(this.id, this.defaultIcon, {this.defaultIconActive});
}

const List<ThemeIconSlot> kThemeIconSlots = [
  ThemeIconSlot('navMap', 'map_rounded', defaultIconActive: 'map_rounded'),
  ThemeIconSlot('navStations', 'cell_tower_rounded',
      defaultIconActive: 'cell_tower_rounded'),
  ThemeIconSlot('navMessages', 'chat_bubble_rounded',
      defaultIconActive: 'chat_bubble_rounded'),
  ThemeIconSlot('navPackets', 'cable_rounded', defaultIconActive: 'cable_rounded'),
  ThemeIconSlot('navSettings', 'settings_rounded',
      defaultIconActive: 'settings_rounded'),
  ThemeIconSlot('catRadio', 'person_rounded'),
  ThemeIconSlot('catBeacon', 'my_location_rounded'),
  ThemeIconSlot('catConnection', 'wifi_rounded'),
  ThemeIconSlot('catDisplay', 'palette_rounded'),
  ThemeIconSlot('catDevice', 'radio_rounded'),
  ThemeIconSlot('catData', 'storage_rounded'),
  ThemeIconSlot('catAdvanced', 'tune_rounded'),
  ThemeIconSlot('catUpdate', 'system_update_rounded'),
];

ThemeIconSlot? themeIconSlot(String id) {
  for (final s in kThemeIconSlots) {
    if (s.id == id) return s;
  }
  return null;
}

const Set<String> kThemeTextKeys = {
  'map', 'stations', 'messages', 'packets', 'settings',
  'radioCat', 'radioCatDesc',
  'beaconCat', 'beaconCatDesc',
  'connectionCat', 'connectionCatDesc',
  'displayCat', 'displayCatDesc',
  'deviceCat', 'deviceCatDesc',
  'dataCat', 'dataCatDesc',
  'advancedCat', 'advancedCatDesc',
  'updateCat', 'updateCatDesc',
  'honorWall', 'translateSettings', 'exportAdif', 'backupTitle', 'about',
};
