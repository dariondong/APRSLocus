import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/theme.dart';


class MaterialSurface extends StatelessWidget {
  final Widget child;

  final double radius;

  final bool topOnly;

  final double? blurSigma;

  final bool overWallpaper;

  const MaterialSurface({
    super.key,
    required this.child,
    this.radius = 0,
    this.topOnly = false,
    this.blurSigma,
    this.overWallpaper = false,
  });

  @override
  Widget build(BuildContext context) {
    final sigma = blurSigma ?? C.materialBlur;
    if (sigma <= 0) return child;
    if (overWallpaper && !C.wallpaperHasDetail) return child;
    if (!C.materialOn || C.perfMode) return child;
    return _blurred(sigma);
  }

  Widget _blurred(double sigma) {
    final br = topOnly
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: br,
            child: BackdropFilter.grouped(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class MaterialAppBar extends StatelessWidget implements PreferredSizeWidget {
  final PreferredSizeWidget child;

  final bool overWallpaper;

  const MaterialAppBar(this.child, {super.key, this.overWallpaper = true});

  @override
  Size get preferredSize => child.preferredSize;

  @override
  Widget build(BuildContext context) =>
      MaterialSurface(overWallpaper: overWallpaper, child: child);
}

Color chipTint(Color c) {
  if (!C.materialOn) return c;
  return c.withValues(alpha: c.a * 0.72);
}

Color surfaceTint(Color c) {
  if (!C.materialOn) return c;
  return c.withValues(alpha: c.a * uiMaterialAlphaOf(C.material));
}
