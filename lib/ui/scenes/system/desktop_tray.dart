import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/desktop_tray.dart';
import '../../../data/platform/exit_app.dart' show exitApplication;
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../widgets/common_widgets.dart' show S;
import 'desktop_tray_view_model.dart';

class DesktopTrayHost extends StatelessWidget {
  const DesktopTrayHost({super.key, required this.child, this.viewModel});

  final Widget child;
  final DesktopTrayViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<DesktopTrayViewModel>.value(
        value: vm,
        child: _DesktopTrayView(child: child),
      );
    }
    return ChangeNotifierProvider<DesktopTrayViewModel>(
      create: (ctx) => DesktopTrayViewModel(
        lifecycle: ctx.read<AppLifecycleRepository>(),
      ),
      child: _DesktopTrayView(child: child),
    );
  }
}

class _DesktopTrayView extends StatefulWidget {
  const _DesktopTrayView({required this.child});

  final Widget child;

  @override
  State<_DesktopTrayView> createState() => _DesktopTrayViewState();
}

class _DesktopTrayViewState extends State<_DesktopTrayView> {
  bool get _wanted => desktopTraySupported;
  bool _listening = false;
  late final DesktopTrayViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<DesktopTrayViewModel>();
    if (_wanted) {
      _vm.addListener(_sync);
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
      _vm.removeListener(_sync);
      _listening = false;
    }
    if (_wanted) unawaited(DesktopTray.teardown());
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final s = S.of(context);
    unawaited(DesktopTray.sync(
      labels: DesktopTrayLabels(
        show: s.trayMenuShow,
        hide: s.trayMenuHide,
        quit: s.trayMenuQuit,
      ),
      closeToTray: _vm.state.closeToTray,
      onQuit: () async {
        final shouldExit = await _vm.shutdownForExit();
        if (!shouldExit) return;
        await exitApplication();
      },
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
