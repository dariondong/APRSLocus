import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../data/platform/desktop_tray.dart';
import '../../../data/platform/exit_app.dart' show exitApplication;
import '../../../state.dart';
import '../../widgets/common_widgets.dart' show S;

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
