import 'package:flutter/material.dart';

import '../../widgets/app_surface.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

const double kRailWidth = 214;

const double kRailRadius = 14;

const double kRailGap = 8;

class MapRail extends StatelessWidget {
  final double width;
  final List<Widget> children;
  const MapRail({super.key, this.width = kRailWidth, required this.children});

  @override
  Widget build(BuildContext context) {
    final kids = <Widget>[];
    for (final w in children) {
      if (kids.isNotEmpty) kids.add(const SizedBox(height: kRailGap));
      kids.add(w);
    }
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: kids,
      ),
    );
  }
}

class MapRailItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Widget label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? tooltip;

  final Color? fill;

  final Color? borderColor;

  const MapRailItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.trailing,
    this.onTap,
    this.tooltip,
    this.fill,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget body = MaterialSurface(
      radius: kRailRadius,
      blurSigma: C.chipBlur,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
        decoration: BoxDecoration(
          color: fill ?? C.chipFill,
          borderRadius: BorderRadius.circular(kRailRadius),
          border: borderColor == null ? null : Border.all(color: borderColor!),
          boxShadow: elev1(),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 8),
            Expanded(child: label),
            if (trailing != null) ...[
              const SizedBox(width: 6),
              trailing!,
            ],
          ],
        ),
      ),
    );
    if (onTap != null) {
      body = ClickCursor(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: body,
        ),
      );
    }
    if (tooltip == null) return body;
    return Tooltip(message: tooltip!, child: body);
  }
}
