import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'desktop_tray_io.dart'
    if (dart.library.html) 'desktop_tray_web.dart' as impl;

bool get desktopTraySupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux);

class DesktopTrayLabels {
  const DesktopTrayLabels({
    required this.show,
    required this.hide,
    required this.quit,
  });

  final String show;
  final String hide;
  final String quit;
}

class DesktopTray {
  const DesktopTray._();

  static Future<void> sync({
    required DesktopTrayLabels labels,
    required bool closeToTray,
    required Future<void> Function() onQuit,
  }) =>
      impl.traySync(
        show: labels.show,
        hide: labels.hide,
        quit: labels.quit,
        closeToTray: closeToTray,
        onQuit: onQuit,
      );

  static Future<void> teardown() => impl.trayTeardown();
}
