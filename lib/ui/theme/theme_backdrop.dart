import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../data/platform/theme_icon_io.dart'
    if (dart.library.html) '../../data/platform/theme_icon_io_web.dart' as icon_io;
import '../../domain/theme/theme_controller.dart';
import '../../model/theme.dart';
import 'theme.dart';
import 'theme_icons.dart';

extension ThemeControllerUi on ThemeController {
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
