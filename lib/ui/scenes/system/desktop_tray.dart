import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/desktop_tray.dart';
import '../../../data/platform/exit_app.dart' show exitApplication;
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../widgets/common_widgets.dart' show S;

class DesktopTrayHost extends StatefulWidget {
  const DesktopTrayHost({super.key, required this.child});

  final Widget child;

  @override
  State<DesktopTrayHost> createState() => _DesktopTrayHostState();
}

class _DesktopTrayHostState extends State<DesktopTrayHost> {
  bool get _wanted => desktopTraySupported;
  bool _listening = false;
  late final AppLifecycleRepository _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<AppLifecycleRepository>();
    if (_wanted) {
      _lifecycle.addListener(_sync);
      _listening = true;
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
      _lifecycle.removeListener(_sync);
      _listening = false;
    }
    if (_wanted) unawaited(DesktopTray.teardown());
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final s = S.of(context);
    final st = _lifecycle;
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
