import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';

import '../../../data/platform/desktop_tray_io.dart'
    if (dart.library.html) '../../../desktop_tray_web.dart' as impl;
import '../../../data/platform/exit_app.dart' show exitApplication;
import '../../../state.dart';
import '../../widgets/common_widgets.dart' show S;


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

class DesktopTrayHost extends StatefulWidget {
  const DesktopTrayHost({super.key, required this.state, required this.child});

  final AppState state;
  final Widget child;

  @override
  State<DesktopTrayHost> createState() => _DesktopTrayHostState();
}

class _DesktopTrayHostState extends State<DesktopTrayHost> {
  bool get _wanted => desktopTraySupported;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    if (_wanted) {
      widget.state.addListener(_sync);
      _listening = true;
    }
  }

  @override
  void didUpdateWidget(covariant DesktopTrayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      if (_listening) oldWidget.state.removeListener(_sync);
      _listening = false;
      if (_wanted) {
        widget.state.addListener(_sync);
        _listening = true;
        _sync();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_wanted) _sync();
  }

  @override
  void dispose() {
    if (_listening) {
      widget.state.removeListener(_sync);
      _listening = false;
    }
    if (_wanted) unawaited(DesktopTray.teardown());
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final s = S.of(context);
    final st = widget.state;
    unawaited(DesktopTray.sync(
      labels: DesktopTrayLabels(
        show: s.trayMenuShow,
        hide: s.trayMenuHide,
        quit: s.trayMenuQuit,
      ),
      closeToTray: st.closeToTray,
      onQuit: () async {
        if (st.isDisposed) return;
        await st.shutdownForExit();
        await exitApplication();
      },
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
