import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/hf_widget.dart';
import '../../../l10n/app_localizations.dart';
import '../../../domain/repositories/widget_sync_repository.dart';
import '../../../data/network/weather_service.dart';
import '../../../data/network/hf_service.dart';
import '../../../data/platform/app_widget_bridge.dart';
import '../../../data/platform/system_widget_bridge.dart';
import 'app_widget_sync_view_model.dart';

class AppWidgetSync extends StatelessWidget {
  const AppWidgetSync({super.key, required this.child, this.viewModel});

  final Widget child;
  final AppWidgetSyncViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AppWidgetSyncViewModel>.value(
        value: vm,
        child: _AppWidgetSyncView(child: child),
      );
    }
    return ChangeNotifierProvider<AppWidgetSyncViewModel>(
      create: (ctx) => AppWidgetSyncViewModel(
        widgetSync: ctx.read<WidgetSyncRepository>(),
      ),
      child: _AppWidgetSyncView(child: child),
    );
  }
}

class _AppWidgetSyncView extends StatefulWidget {
  const _AppWidgetSyncView({required this.child});

  final Widget child;

  @override
  State<_AppWidgetSyncView> createState() => _AppWidgetSyncViewState();
}

class _AppWidgetSyncViewState extends State<_AppWidgetSyncView>
    with WidgetsBindingObserver {
  DateTime? _lastAutoLoad;

  DateTime? _lastSysPush;

  static const Duration kSysCountInterval = Duration(seconds: 20);

  String? _lastSysImportant;

  DateTime? _lastHfLoad;

  late final AppWidgetSyncViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<AppWidgetSyncViewModel>();
    WidgetsBinding.instance.addObserver(this);
    WeatherCenter.instance.version.addListener(_sync);
    HfCenter.instance.version.addListener(_sync);
    _vm.addListener(_syncSys);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_vm.ensureLocationRunning());
      unawaited(_vm.refreshStrongNotice());
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WeatherCenter.instance.version.removeListener(_sync);
    HfCenter.instance.version.removeListener(_sync);
    _vm.removeListener(_syncSys);
    super.dispose();
  }

  void _maybeLoad() {
    final wc = WeatherCenter.instance;
    if (wc.simulating || wc.loading || wc.now != null) return;
    final st = _vm.state;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) return;

    final now = DateTime.now();
    final last = _lastAutoLoad;
    if (last != null && now.difference(last) < const Duration(minutes: 2)) {
      return;
    }
    _lastAutoLoad = now;
    wc.load(st.myLat!, st.myLng!);
  }

  void _maybeLoadHf() {
    final hf = HfCenter.instance;
    if (hf.loading || hf.fresh) return;
    final now = DateTime.now();
    final last = _lastHfLoad;
    if (last != null && now.difference(last) < const Duration(minutes: 2)) {
      return;
    }
    _lastHfLoad = now;
    hf.load();
  }

  void _sync() {
    if (!mounted) return;
    _maybeLoad();
    _maybeLoadHf();
    final s = AppLocalizations.of(context);
    AppWidgetBridge.push(s: s, wc: WeatherCenter.instance);
    HfWidgetBridge.push(s: s, hf: HfCenter.instance);
    _syncSys(force: true);
  }

  void _syncSys({bool force = false}) {
    if (!mounted) return;
    final s = AppLocalizations.of(context);
    final st = _vm.state;
    final repo = _vm.widgetSync;
    final important = [
      for (final t in sysLinkTiles(repo, s)) '${t.name}=${t.state}',
      '${st.myHasFix}',
      st.myGrid,
      st.nextBeaconIn,
      '${st.stationCount}',
    ].join('|');
    final now = DateTime.now();
    final last = _lastSysPush;
    final changed = important != _lastSysImportant;
    if (!force && !changed) {
      if (last != null && now.difference(last) < kSysCountInterval) return;
    }
    _lastSysImportant = important;
    _lastSysPush = now;
    SysWidgetBridge.push(s: s, st: repo);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
