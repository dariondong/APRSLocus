import 'dart:io';

import 'package:flutter/material.dart';

import '../../model/theme.dart';

enum UiMaterial {
  none,

  glass,

  mica,

  glassFull;
}

UiMaterial uiMaterialOf(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'glass':
      return UiMaterial.glass;
    case 'mica':
      return UiMaterial.mica;
    case 'glass_full':
      return UiMaterial.glassFull;
  }
  return UiMaterial.none;
}

enum UiLayout {
  classic,

  sheet;
}

UiLayout uiLayoutOf(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'sheet':
      return UiLayout.sheet;
  }
  return UiLayout.classic;
}

String uiLayoutName(UiLayout l) =>
    l == UiLayout.sheet ? 'sheet' : '';

double uiMaterialAlphaOf(UiMaterial m) {
  switch (m) {
    case UiMaterial.glass:
      return 0.55;
    case UiMaterial.mica:
      return 0.78;
    case UiMaterial.glassFull:
      return 0.42;
    case UiMaterial.none:
      return 1.0;
  }
}

double uiMaterialBlurOf(UiMaterial m) {
  switch (m) {
    case UiMaterial.glass:
      return 24.0;
    case UiMaterial.mica:
      return 16.0;
    case UiMaterial.glassFull:
      return 40.0;
    case UiMaterial.none:
      return 0.0;
  }
}

String uiMaterialName(UiMaterial m) {
  switch (m) {
    case UiMaterial.glass:
      return 'glass';
    case UiMaterial.mica:
      return 'mica';
    case UiMaterial.glassFull:
      return 'glass_full';
    case UiMaterial.none:
      return '';
  }
}

String? get _uiFont {
  if (Platform.isWindows) return 'Segoe UI';
  if (Platform.isLinux) return 'Noto Sans';
  if (Platform.isMacOS) return null;
  return 'Roboto';
}

class C {
  C._();
  static Color bg = const Color(0xFFF3F5F9);
  static Color bgSoft = const Color(0xFFEDF1F7);
  static Color white = Colors.white;
  static Color black = const Color(0xFF141A26);
  static Color ink = const Color(0xFF253044);
  static Color slate = const Color(0xFF637083);
  static Color grey = const Color(0xFF94A0B2);
  static Color greyLight = const Color(0xFFC3CCD9);
  static Color greyBg = const Color(0xFFEDF0F5);
  static Color border = const Color(0xFFE5E9F0);
  static Color borderStrong = const Color(0xFFD2DAE4);

  static Color blue = const Color(0xFF2563EB);
  static Color blueDark = const Color(0xFF1D4ED8);
  static Color blueBg = const Color(0xFFEAF1FE);
  static Color indigo = const Color(0xFF4F46E5);

  static Color green = const Color(0xFF16A34A);
  static Color greenBg = const Color(0xFFE9F9EF);
  static Color red = const Color(0xFFE11D48);
  static Color redBg = const Color(0xFFFEEDF0);
  static Color yellow = const Color(0xFFD97706);
  static Color yellowBg = const Color(0xFFFFF6E5);
  static Color cyan = const Color(0xFF0E7490);
  static Color cyanBg = const Color(0xFFE4F5F9);
  static Color purple = const Color(0xFF7C3AED);
  static Color purpleBg = const Color(0xFFF2EDFE);
  static Color orange = const Color(0xFFEA580C);
  static Color orangeBg = const Color(0xFFFFF1E7);

  static Color mapBg = const Color(0xFFF4F7FC);
  static Color mapGrid = const Color(0xFFE2E9F2);
  static Color mapGridStrong = const Color(0xFFD0DAE8);
  static Color mapLand = const Color(0xFFEAF0F8);
  static Color water = const Color(0xFFD8E8F5);

  static bool dark = false;

  static double radius = kDefaultRadius;

  static const double kDefaultRadius = 16;

  static bool hasBackground = false;

  static Color get pageFill => hasBackdrop ? Colors.transparent : bg;

  static Color get surfaceFill =>
      hasBackdrop ? white.withValues(alpha: _surfaceAlphaEff) : white;

  static Color get surfaceFillStrong =>
      hasBackdrop ? white.withValues(alpha: _surfaceStrongAlphaEff) : white;

  static Color get chipFill {
    if (material == UiMaterial.glassFull) {
      return white.withValues(alpha: 0.52);
    }
    if (!hasBackdrop) return white.withValues(alpha: 0.70);
    return white.withValues(alpha: materialOn ? 0.62 : 0.50);
  }

  static Color get controlFill {
    if (!hasBackdrop) return bgSoft;
    if (material == UiMaterial.glassFull) {
      return white.withValues(alpha: 0.34);
    }
    return white.withValues(alpha: materialOn ? 0.44 : 0.38);
  }

  static double get chipBlur =>
      material == UiMaterial.glassFull ? materialBlur : kChipBlurSigma;

  static const double kChipBlurSigma = 12;

  static Color get sheetFill => hasBackdrop
      ? white.withValues(alpha: (_surfaceStrongAlphaEff + 0.04).clamp(0.0, 1.0))
      : white;

  static double get _surfaceAlphaEff {
    if (!hasBackdrop) return 1.0;
    final user = (surfaceAlpha / 0.85).clamp(0.5, 1.2);
    final base = materialOn ? materialAlpha : (hasBackground ? 0.55 : 0.85);
    return (base * user).clamp(0.15, 1.0);
  }

  static double get _surfaceStrongAlphaEff {
    if (!hasBackdrop) return 1.0;
    return (_surfaceAlphaEff + 0.10).clamp(0.0, 0.88);
  }

  static double surfaceAlpha = 0.85;

  static double density = 1.0;

  static String? uiFont;

  static Color accentFrom = const Color(0xFF2563EB);
  static Color accentTo = const Color(0xFF1D4ED8);

  static bool uniformAccent = false;

  static UiMaterial material = UiMaterial.none;

  static UiLayout layout = UiLayout.classic;

  static bool get sheetLayout => layout == UiLayout.sheet;

  static bool liteMode = false;

  static bool lightMode = false;

  static bool perfMode = false;

  static bool get materialOn => material != UiMaterial.none;

  static bool get hasBackdrop => hasBackground || materialOn;

  static bool get wallpaperHasDetail => hasBackground;

  static bool get materialWallpaper => materialOn && !hasBackground;

  static double get materialAlpha => uiMaterialAlphaOf(material);

  static double get materialBlur => uiMaterialBlurOf(material);


  static Color get materialBase => dark
      ? Color.alphaBlend(blue.withValues(alpha: 0.14), bg)
      : Color.alphaBlend(blue.withValues(alpha: 0.08), bg);

  static Color get materialAccent => dark
      ? Color.alphaBlend(blue.withValues(alpha: 0.30), bg)
      : Color.alphaBlend(blue.withValues(alpha: 0.20), bg);

  static EdgeInsets pad(double l, double t, double r, double b) =>
      EdgeInsets.fromLTRB(l * density, t * density, r * density, b * density);

  static EdgeInsets padAll(double v) => EdgeInsets.all(v * density);

  static BoxDecoration accentDeco({double radius = 9, List<Color>? fallback}) {
    final colors = (!uniformAccent && fallback != null)
        ? fallback
        : <Color>[accentFrom, accentTo];
    return BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
    );
  }

  static double get fieldRadius =>
      (radius - 4) < 6 ? 6 : (radius - 4);

  static void applyTheme({
    required bool isDark,
    Color? primary,
    Map<String, Color>? tokens,
    double? radius,
  }) {
    dark = isDark;
    if (primary != null) blue = primary;
    if (isDark) {
      bg = const Color(0xFF12161E);
      bgSoft = const Color(0xFF1B2230);
      white = const Color(0xFF1E2530);
      black = const Color(0xFF0C0F14);
      ink = const Color(0xFFE6EAF2);
      slate = const Color(0xFFAAB4C5);
      grey = const Color(0xFF7A8699);
      greyLight = const Color(0xFF5A6678);
      greyBg = const Color(0xFF232B39);
      border = const Color(0xFF2A3344);
      borderStrong = const Color(0xFF39445A);
      blueBg = const Color(0xFF16233F);
      greenBg = const Color(0xFF13301F);
      redBg = const Color(0xFF3B1520);
      yellowBg = const Color(0xFF3A2A0F);
      cyanBg = const Color(0xFF0F2A33);
      purpleBg = const Color(0xFF251740);
      orangeBg = const Color(0xFF3B1D0E);
      mapBg = const Color(0xFF141A26);
      mapGrid = const Color(0xFF1E2736);
      mapGridStrong = const Color(0xFF2A364A);
      mapLand = const Color(0xFF182030);
      water = const Color(0xFF142334);
    } else {
      bg = const Color(0xFFF3F5F9);
      bgSoft = const Color(0xFFEDF1F7);
      white = Colors.white;
      black = const Color(0xFF141A26);
      ink = const Color(0xFF253044);
      slate = const Color(0xFF637083);
      grey = const Color(0xFF94A0B2);
      greyLight = const Color(0xFFC3CCD9);
      greyBg = const Color(0xFFEDF0F5);
      border = const Color(0xFFE5E9F0);
      borderStrong = const Color(0xFFD2DAE4);
      blueBg = const Color(0xFFEAF1FE);
      greenBg = const Color(0xFFE9F9EF);
      redBg = const Color(0xFFFEEDF0);
      yellowBg = const Color(0xFFFFF6E5);
      cyanBg = const Color(0xFFE4F5F9);
      purpleBg = const Color(0xFFF2EDFE);
      orangeBg = const Color(0xFFFFF1E7);
      mapBg = const Color(0xFFF4F7FC);
      mapGrid = const Color(0xFFE2E9F2);
      mapGridStrong = const Color(0xFFD0DAE8);
      mapLand = const Color(0xFFEAF0F8);
      water = const Color(0xFFD8E8F5);
      if (primary != null) {
        blue = primary;
      } else {
        blue = const Color(0xFF2563EB);
      }
    }
    C.radius = radius ?? kDefaultRadius;
    surfaceAlpha = 0.85;
    density = 1.0;
    uiFont = null;
    uniformAccent = false;
    accentFrom = const Color(0xFF2563EB);
    accentTo = const Color(0xFF1D4ED8);
    if (tokens != null && tokens.isNotEmpty) _applyTokens(tokens);
  }

  static void _applyTokens(Map<String, Color> t) {
    Color? g(String k) => t[k];
    if (g('primary') != null) {
      blue = g('primary')!;
      blueDark = _darken(g('primary')!, 0.18);
    }
    if (g('surface') != null) white = g('surface')!;
    if (g('background') != null) bg = g('background')!;
    if (g('backgroundSoft') != null) bgSoft = g('backgroundSoft')!;
    if (g('textPrimary') != null) ink = g('textPrimary')!;
    if (g('textSecondary') != null) slate = g('textSecondary')!;
    if (g('textMuted') != null) grey = g('textMuted')!;
    if (g('divider') != null) {
      border = g('divider')!;
      borderStrong = _darken(g('divider')!, 0.10);
    }
    if (g('success') != null) green = g('success')!;
    if (g('warning') != null) yellow = g('warning')!;
    if (g('danger') != null) red = g('danger')!;
    if (g('info') != null) cyan = g('info')!;
    if (g('surfaceAlt') != null) {
      greyBg = g('surfaceAlt')!;
      greyLight = _lighten(g('surfaceAlt')!, 0.10);
    }
    if (g('dividerStrong') != null) borderStrong = g('dividerStrong')!;
    if (g('scrim') != null) black = g('scrim')!;
    if (g('accentFrom') != null) accentFrom = g('accentFrom')!;
    if (g('accentTo') != null) accentTo = g('accentTo')!;
    if (g('accentFrom') != null && g('accentTo') == null) {
      accentTo = _darken(g('accentFrom')!, 0.14);
    }
    if (g('accentTo') != null && g('accentFrom') == null) {
      accentFrom = _lighten(g('accentTo')!, 0.14);
    }
  }

  static Color _lighten(Color c, double amount) {
    HSLColor h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  static Color _darken(Color c, double amount) {
    HSLColor h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

TextStyle ts(double s, {Color? c, FontWeight? w, double? h, double? ls}) =>
    TextStyle(
      fontSize: s,
      color: c ?? C.ink,
      fontWeight: w ?? FontWeight.w400,
      height: h,
      letterSpacing: ls,
      fontFamily: C.uiFont ?? _uiFont,
      fontFamilyFallback: kCjkFallback,
      package: null,
    );

const List<String> kCjkFallback = [
  'PingFang SC',
  'Microsoft YaHei',
  'Noto Sans CJK SC',
  'Noto Sans SC',
  'Hiragino Sans GB',
];

TextStyle mono(double s, {Color? c, FontWeight? w}) =>
    TextStyle(
      fontSize: s,
      color: c ?? C.ink,
      fontWeight: w ?? FontWeight.w500,
      fontFamily: 'monospace',
      fontFamilyFallback: const [
        'Consolas',
        'Menlo',
        'DejaVu Sans Mono',
        'PingFang SC',
        'Microsoft YaHei',
        'Noto Sans CJK SC',
      ],
      package: null,
    );

List<BoxShadow> elev1() => [
      BoxShadow(
        color: C.black.withValues(alpha: 0.08),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ];

List<BoxShadow> elev2() => [
      BoxShadow(
        color: C.black.withValues(alpha: 0.10),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];

List<BoxShadow> elev3() => [
      BoxShadow(
        color: C.black.withValues(alpha: 0.16),
        blurRadius: 18,
        offset: const Offset(0, 5),
      ),
    ];

List<BoxShadow> softShadow({double blur = 18, double y = 5, double alpha = 0.07}) => [
      BoxShadow(
        color: C.black.withValues(alpha: alpha),
        blurRadius: blur,
        offset: Offset(0, y),
      ),
    ];

BoxDecoration sheetDeco({double r = 20}) => BoxDecoration(
      color: C.sheetFill,
      borderRadius: BorderRadius.vertical(top: Radius.circular(r)),
    );

EdgeInsets cardPad([double v = 14]) => C.padAll(v);

BoxDecoration cardDeco({Color? bg, double? r, bool shadow = true}) =>
    BoxDecoration(
      color: bg ?? C.surfaceFill,
      borderRadius: BorderRadius.circular(r ?? C.radius),
      boxShadow: shadow ? softShadow() : null,
    );

BoxDecoration fieldDeco() => BoxDecoration(
      color: C.controlFill,
      borderRadius: BorderRadius.circular(C.fieldRadius),
      border: Border.all(color: C.border),
    );

class T {
  T._();
  static TextStyle get h1 => ts(26, w: FontWeight.w800, ls: -0.5);
  static TextStyle get h2 => ts(20, w: FontWeight.w700, ls: -0.3);
  static TextStyle get h3 => ts(16, w: FontWeight.w600);
  static TextStyle get body => ts(13);
  static TextStyle get cap => ts(11, c: C.slate, w: FontWeight.w600, ls: 1.1);
  static TextStyle get num => mono(16, w: FontWeight.w700);
}


Color? parseHexColor(String? raw) {
  final v = parseColorArgb(raw);
  return v == null ? null : Color(v);
}

String hexOfColor(Color c) {
  final r = (c.r * 255).round().clamp(0, 255);
  final g = (c.g * 255).round().clamp(0, 255);
  final b = (c.b * 255).round().clamp(0, 255);
  return ((r << 16) | (g << 8) | b).toRadixString(16).padLeft(6, '0').toUpperCase();
}

extension AppThemeColor on AppTheme {
  Color colorOf(String tokenId, {required bool isDark}) =>
      Color(colorValueOf(tokenId, isDark: isDark));
}
