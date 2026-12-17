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

class AppWidgetSync extends StatefulWidget {
  const AppWidgetSync({super.key, required this.child});

  final Widget child;

  @override
  State<AppWidgetSync> createState() => _AppWidgetSyncState();
}

class _AppWidgetSyncState extends State<AppWidgetSync>
    with WidgetsBindingObserver {
  DateTime? _lastAutoLoad;

  DateTime? _lastSysPush;

  static const Duration kSysCountInterval = Duration(seconds: 20);

  String? _lastSysImportant;

  DateTime? _lastHfLoad;

  late final WidgetSyncRepository st;

  @override
  void initState() {
    super.initState();
    st = context.read<WidgetSyncRepository>();
    WidgetsBinding.instance.addObserver(this);
    WeatherCenter.instance.version.addListener(_sync);
    HfCenter.instance.version.addListener(_sync);
    st.addListener(_syncSys);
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
      unawaited(st.ensureLocationRunning());
      unawaited(st.refreshStrongNotice());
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
    st.removeListener(_syncSys);
    super.dispose();
  }

  void _maybeLoad() {
    
    final wc = WeatherCenter.instance;
    if (wc.simulating || wc.loading || wc.now != null) return;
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
    final important = [
      for (final t in sysLinkTiles(st, s)) '${t.name}=${t.state}',
      '${st.myHasFix}', st.myGrid, st.nextBeaconIn, '${st.stations.length}',
    ].join('|');
    final now = DateTime.now();
    final last = _lastSysPush;
    final changed = important != _lastSysImportant;
    if (!force && !changed) {
      if (last != null && now.difference(last) < kSysCountInterval) return;
    }
    _lastSysImportant = important;
    _lastSysPush = now;
    SysWidgetBridge.push(s: s, st: st);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
