import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/hf_repository_impl.dart';
import '../data/repositories/satellite_settings_repository.dart';
import '../domain/agent/agent_tool_context.dart';
import '../domain/position/location_host.dart';
import '../domain/position/position_source.dart';
import '../domain/repositories/adif_export_repository.dart';
import '../domain/repositories/app_lifecycle_repository.dart';
import '../domain/repositories/app_theme_repository.dart';
import '../domain/repositories/device_control_repository.dart';
import '../domain/repositories/device_links_repository.dart';
import '../domain/repositories/device_status_repository.dart';
import '../domain/repositories/gate_repository.dart';
import '../domain/repositories/guide_repository.dart';
import '../domain/repositories/hf_repository.dart';
import '../domain/repositories/health_repository.dart';
import '../domain/repositories/k10_repository.dart';
import '../domain/repositories/k10_usage_repository.dart';
import '../domain/repositories/k10_setup_repository.dart';
import '../domain/repositories/k10_device_repository.dart';
import '../domain/repositories/clock_mode_repository.dart';
import '../domain/repositories/box_device_repository.dart';
import '../domain/repositories/ic705_device_repository.dart';
import '../domain/repositories/tnc_device_repository.dart';
import '../domain/repositories/audio_device_repository.dart';
import '../domain/repositories/k10_aprs_settings_repository.dart';
import '../domain/repositories/location_picker_repository.dart';
import '../domain/repositories/widget_sync_repository.dart';
import '../domain/repositories/station_stats_repository.dart';
import '../domain/repositories/acn_repository.dart';
import '../domain/repositories/aprs_is_repository.dart';
import '../domain/repositories/k10_tx_repository.dart';
import '../domain/repositories/hr_alarm_repository.dart';
import '../domain/repositories/sport_rank_repository.dart';
import '../domain/repositories/beacon_repository.dart';
import '../domain/repositories/link_source_repository.dart';
import '../domain/repositories/rig_repository.dart';
import '../domain/repositories/rf_relay_repository.dart';
import '../domain/repositories/igate_repository.dart';
import '../domain/repositories/strategy_repository.dart';
import '../domain/repositories/on_air_repository.dart';
import '../domain/repositories/oobe_repository.dart';
import '../domain/repositories/system_ui_repository.dart';
import '../domain/repositories/ui_intent_repository.dart';
import '../domain/repositories/identity_repository.dart';
import '../domain/repositories/station_detail_repository.dart';
import '../domain/repositories/packet_tx_repository.dart';
import '../domain/repositories/ticker_repository.dart';
import '../domain/repositories/power_save_repository.dart';
import '../domain/repositories/feature_settings_repository.dart';
import '../domain/repositories/link_test_repository.dart';
import '../domain/repositories/log_repository.dart';
import '../domain/repositories/message_repository.dart';
import '../domain/repositories/group_repository.dart';
import '../domain/repositories/map_intent_repository.dart';
import '../domain/repositories/map_settings_repository.dart';
import '../domain/repositories/propagation_repository.dart';
import '../domain/repositories/notice_repository.dart';
import '../domain/repositories/position_repository.dart';
import '../domain/repositories/ui_settings_repository.dart';
import '../domain/repositories/maintenance_repository.dart';
import '../domain/repositories/location_repository.dart';
import '../domain/repositories/subscription_repository.dart';
import '../domain/repositories/track_group_repository.dart';
import 'position_source.dart';
import '../domain/satellite/satellite_coordinator.dart';
import '../domain/system/update_service.dart';
import '../domain/repositories/cloud_sync_repository.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/services/agent_host.dart';
import '../domain/services/update_downloader_host.dart';
import 'agent_host.dart';
import 'backup_repository.dart';
import 'update_downloader_host.dart';
import '../ui/scenes/satellite/satellite_view_model.dart';
import '../ui/theme/theme.dart';
import '../ui/theme/theme_backdrop.dart';
import '../domain/theme/theme_controller.dart';
import '../ui/scenes/system/strong_notice_page.dart';
import 'app_container.dart';
import 'main_application.dart';
import '../ui/scenes/home/home_page.dart';
import '../ui/scenes/devices/hr_alarm.dart';
import '../ui/scenes/home/light_shell.dart';
import '../ui/scenes/home/lite_shell.dart';
import '../ui/scenes/home/home_shell.dart';
import '../ui/scenes/satellite/satellite_shell.dart';
import '../ui/scenes/home/splash_page.dart';
import '../ui/scenes/settings/oobe_page.dart';
import '../ui/scenes/system/app_widget_sync.dart';
import '../ui/scenes/system/blacklist_page.dart';
import '../ui/scenes/system/min_version_page.dart';
import '../ui/scenes/system/data_notice_page.dart';
import '../ui/scenes/system/consent_page.dart';
import '../ui/scenes/agent/agent_notice_page.dart';
import '../ui/scenes/agent/agent_auth_page.dart';
import '../ui/scenes/home/honor_widgets.dart';
import '../ui/scenes/home/honor_celebration.dart';
import '../l10n/app_localizations.dart';

import '../ui/scenes/settings/settings_pages.dart';
import '../ui/scenes/system/update_prompt.dart';
import '../ui/scenes/system/update_welcome.dart';
import '../ui/scenes/system/desktop_tray.dart';
import '../ui/scenes/agent/agent_ui.dart';
import '../data/platform/permission_check.dart';

Locale _localeOf(String s) {
  final parts = s.split('_');
  return parts.length > 1
      ? Locale(parts[0], parts[1])
      : Locale(s);
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key, this.application});
  final MainApplication? application;
  @override
  State<AppRoot> createState() => _AppState();
}

class App extends StatelessWidget {
  const App({super.key, this.application});
  final MainApplication? application;
  @override
  Widget build(BuildContext context) => AppRoot(application: application);
}

class _AppState extends State<AppRoot> {
  late final AppContainer _state;
  late final bool _ownsState;
  late final TickerRepository _ticker = ValueTickerRepository(_state.tickService.tick);
  StreamSubscription<int>? _lowBatterySub;

  ThemeData _themeFor(Brightness b) =>
      (b == Brightness.dark
              ? ThemeData.dark(useMaterial3: true)
              : ThemeData.light(useMaterial3: true))
          .copyWith(
        scaffoldBackgroundColor: C.bg,
        canvasColor: C.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: C.blue,
          brightness: b,
        ).copyWith(surface: C.bg),
        splashFactory: InkSparkle.splashFactory,
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            for (final p in TargetPlatform.values)
              p: const _BackdropTransitionBuilder(),
          },
        ),
      );
  bool _lastDark = false;
  String _lastTheme = '';
  String _lastLocale = '';
  String _lastMaterial = '';
  String _lastLayout = '';
  bool _lastLite = false;
  bool _lastLight = false;
  bool _lastSat = false;
  int _lastReloadTick = 0;
  int _lastThemeRevision = 0;

  bool _updatePromptScheduled = false;

  bool _permPromptScheduled = false;

  int _honorCelebration = 0;

  bool _honorListenerAttached = false;

  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  final GlobalKey<ScaffoldMessengerState> _msgKey =
      GlobalKey<ScaffoldMessengerState>();

  int _lastNoServerSeq = 0;

  OverlayEntry? _agentEntry;
  OverlayState? _agentOverlay;

  @override
  void initState() {
    super.initState();
    final application = widget.application;
    if (application == null) {
      _state = AppContainer();
      _ownsState = true;
    } else {
      _state = application.state;
      _ownsState = false;
    }
    _state.uiSettingsRepository.addListener(_onThemeChange);
    _state.appThemeRepository.addListener(_onThemeChange);
    _lowBatterySub =
        _state.healthCoordinator.lowBatteryEvents.listen(_onLowBattery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _state.appThemeRepository.applySavedTheme();
      _syncAgentOverlay();
      if (mounted) setState(() {});
    });
  }

  void _syncAgentOverlay() {
    final overlay = _navKey.currentState?.overlay;
    if (overlay == null) return;
    if (identical(overlay, _agentOverlay) && _agentEntry != null) return;
    _agentEntry = null;
    _agentOverlay = overlay;
    final entry = OverlayEntry(
      builder: (_) => const Positioned.fill(child: AgentOverlay()),
    );
    overlay.insert(entry);
    _agentEntry = entry;
  }

  void _onThemeChange() {
    final dark = _state.appThemeRepository.darkMode;
    final tc = _state.uiSettingsRepository.themeColor;
    final loc = _state.uiSettingsRepository.locale;
    final mat = _state.uiSettingsRepository.uiMaterial;
    final lay = _state.uiSettingsRepository.uiLayout;
    final lite = _state.uiSettingsRepository.liteMode;
    final light = _state.uiSettingsRepository.lightMode;
    final sat = _state.satelliteCoordinator.satelliteMode;
    final rt = _state.uiSettingsRepository.reloadTick;
    final tr = ThemeController.instance.revision;
    if (dark != _lastDark ||
        tc != _lastTheme ||
        lay != _lastLayout ||
        lite != _lastLite ||
        light != _lastLight ||
        sat != _lastSat ||
        loc != _lastLocale ||
        mat != _lastMaterial ||
        rt != _lastReloadTick ||
        tr != _lastThemeRevision) {
      _lastDark = dark;
      _lastTheme = tc;
      _lastLocale = loc;
      _lastMaterial = mat;
      _lastLayout = lay;
      _lastLite = lite;
      _lastLight = light;
      _lastSat = sat;
      _lastReloadTick = rt;
      _lastThemeRevision = tr;
      if (mounted) setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncAgentOverlay();
      });
    }
  }

  @override
  void dispose() {
    _honorListenerAttached = false;
    memberListVersion.removeListener(_onHonorsMaybeChanged);
    _state.uiSettingsRepository.removeListener(_onThemeChange);
    _state.appThemeRepository.removeListener(_onThemeChange);
    _lowBatterySub?.cancel();
    _lowBatterySub = null;
    _agentEntry?.remove();
    _agentEntry = null;
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  void _maybeScheduleHonorCelebration() {
    if (_honorCelebration != 0) return;
    _honorCelebration = 1;
    if (!_honorListenerAttached) {
      _honorListenerAttached = true;
      memberListVersion.addListener(_onHonorsMaybeChanged);
    }
    final call = _state.identityRepository.myFullCall;
    unawaited(setHonorCelebrationCall(call));
    WidgetsBinding.instance.addPostFrameCallback((_) => _onHonorsMaybeChanged());
  }

  void _onHonorsMaybeChanged() {
    if (!mounted || _honorCelebration == 2) return;
    final honor = peekPendingHonorCelebrations();
    if (honor == null) return;
    _showHonorCelebration(honor);
  }

  void _maybePromptNoServer() {
    final seq = _state.linkOrchestrator.connectNoServerSeq;
    if (seq == _lastNoServerSeq) return;
    _lastNoServerSeq = seq;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = _msgKey.currentState;
      final ctx = _navKey.currentContext;
      if (messenger == null || ctx == null) return;
      final l = AppLocalizations.of(ctx);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(l.linkNoServer),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l.goSettings,
          onPressed: _openConnSettings,
        ),
      ));
    });
  }

  void _onLowBattery(int level) {
    final messenger = _msgKey.currentState;
    final ctx = _navKey.currentContext;
    if (messenger == null || ctx == null) return;
    final l = AppLocalizations.of(ctx);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l.lowBatteryWarn('$level')),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(
        label: l.powerSave,
        onPressed: () => _state.powerSaveRepository.setPowerSave(true),
      ),
    ));
  }

  void _maybePromptPermissions(BuildContext context) {
    if (_permPromptScheduled) return;
    _permPromptScheduled = true;
    final l = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      final missing = await PermissionCheck.revoked();
      if (missing.isEmpty || !mounted) return;
      final nav = _navKey.currentState;
      if (nav == null) return;
      final lines = <String>[
        if (missing.contains('location')) l.permCheckLocation,
        if (missing.contains('notifications')) l.permCheckNotify,
      ];
      final go = await showDialog<bool>(
        context: nav.context,
        builder: (dctx) => AlertDialog(
          backgroundColor: C.white,
          title: Text(l.permCheckTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == lines.length - 1 ? 0 : 10,
                  ),
                  child: Text(lines[i], style: ts(13, h: 1.5)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dctx, false),
              child: Text(l.gotIt),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.blue),
              onPressed: () => Navigator.pop(dctx, true),
              child: Text(l.goSettings),
            ),
          ],
        ),
      );
      if (go == true) {
        await PermissionCheck.openSettings();
      } else if (go == false) {
        await PermissionCheck.stopReminding(missing);
      }
    });
  }

  void _openConnSettings() {
    final nav = _navKey.currentState;
    if (nav == null) return;
    nav.push(MaterialPageRoute(
      builder: (_) => const ConnectionSettingsPage(),
    ));
  }

  void _showHonorCelebration(Honor honor) {
    final overlay = _navKey.currentState?.overlay;
    if (overlay == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final o2 = _navKey.currentState?.overlay;
        if (o2 == null) return;
        _insertCelebration(o2, honor);
      });
      return;
    }
    _insertCelebration(overlay, honor);
  }

  void _insertCelebration(OverlayState overlay, Honor honor) {
    if (_honorCelebration == 2) return;
    _honorCelebration = 2;
    var removed = false;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => HonorCelebrationPage(
        honor: honor,
        lang: honorLangOf(_navKey.currentContext ?? context),
        onDone: () {
          if (removed) return;
          removed = true;
          entry.remove();
          consumeCurrentHonorCelebration();
          unawaited(markHonorsSeen(memberHonorKeys(_state.identityRepository.myFullCall)));
          _honorCelebration = 1;
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _onHonorsMaybeChanged());
        },
      ),
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final application = widget.application;
    final providers = <SingleChildWidget>[
      if (application != null) ...application.providers,
      ListenableProvider<GuideRepository>.value(value: _state.guideRepository),
      ListenableProvider<LogRepository>.value(value: _state.logStore),
      ListenableProvider<NoticeRepository>.value(value: _state.noticeRepository),
      ListenableProvider<K10Repository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<LinkTestRepository>.value(value: _state.linkTestRepository),
      ListenableProvider<DeviceLinksRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<DeviceControlRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<DeviceStatusRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<K10UsageRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<K10SetupRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<K10DeviceRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<BoxDeviceRepository>.value(
          value: _state.boxCoordinator),
      ListenableProvider<Ic705DeviceRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<TncDeviceRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<AudioDeviceRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<K10AprsSettingsRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<LocationPickerRepository>.value(
          value: _state.beaconCoordinator),
      ListenableProvider<WidgetSyncRepository>.value(
          value: _state.notificationCoordinator),
      ListenableProvider<StationStatsRepository>.value(
          value: _state.stationCoordinator),
      ListenableProvider<PacketTxRepository>.value(
          value: _state.linkOrchestrator),
      Provider<TickerRepository>.value(value: _ticker),
      Provider<HfRepository>(create: (_) => HfRepositoryImpl()),
      ListenableProvider<AcnRepository>.value(value: _state.linkOrchestrator),
      ListenableProvider<AprsIsRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<K10TxRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<HrAlarmRepository>.value(
          value: _state.healthCoordinator),
      ListenableProvider<SportRankRepository>.value(
          value: _state.healthCoordinator),
      ListenableProvider<BeaconRepository>.value(
          value: _state.beaconCoordinator),
      ListenableProvider<LinkSourceRepository>.value(
          value: _state.linkOrchestrator),
      ListenableProvider<RigRepository>.value(value: _state.rigController),
      ListenableProvider<RfRelayRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<IgateRepository>.value(
          value: _state.rfRelayAndIgateCoordinator),
      ListenableProvider<StrategyRepository>.value(
          value: _state.strategyCoordinator),
      ListenableProvider<OnAirRepository>.value(
          value: _state.beaconCoordinator),
      InheritedProvider<SystemUiRepository>.value(
          value: _state.uiSettingsRepository),
      InheritedProvider<UiIntentRepository>.value(value: _state.uiIntent),
      ListenableProvider<MapIntentRepository>.value(value: _state.uiIntent),
      ListenableProvider<IdentityRepository>.value(
          value: _state.identityRepository),
      ListenableProvider<StationDetailRepository>.value(
          value: _state.stationCoordinator),
      ListenableProvider<MessageRepository>.value(
          value: _state.messagingCoordinator),
      ListenableProvider<GroupRepository>.value(
          value: _state.groupChatCoordinator),
      ListenableProvider<PowerSaveRepository>.value(value: _state.powerSaveRepository),
      ListenableProvider<ClockModeRepository>.value(value: _state.clockModeRepository),
      ListenableProvider<FeatureSettingsRepository>.value(
          value: _state.uiSettingsRepository),
      ListenableProvider<TrackGroupRepository>.value(
          value: _state.beaconCoordinator),
      ListenableProvider<AdifExportRepository>.value(
          value: _state.adifExportRepository),
      ListenableProvider<GateRepository>.value(value: _state.gateRepository),
      ListenableProvider<HealthRepository>.value(
          value: _state.healthCoordinator),
      ListenableProvider<AppLifecycleRepository>.value(value: _state.appLifecycleService),
      ListenableProvider<OobeRepository>.value(value: _state.gateRepository),
      ListenableProvider<UiSettingsRepository>.value(
          value: _state.uiSettingsRepository),
      ListenableProvider<MaintenanceRepository>.value(value: _state.maintenanceService),
      ListenableProvider<MapSettingsRepository>.value(value: _state.mapSettings),
      ListenableProvider<PropagationRepository>.value(
          value: _state.propagationRepository),
      Provider<PositionRepository>.value(
          value: AppPositionRepository(_state.locationRepository)),
      ListenableProvider<LocationRepository>.value(
          value: _state.locationRepository),
      ListenableProvider<AppThemeRepository>.value(value: _state.appThemeRepository),
      Provider<PositionSource>.value(
          value: AppPositionSource(_state.locationRepository)),
      ListenableProvider<CloudSyncRepository>.value(value: _state.cloudSyncService),
      ChangeNotifierProvider<SubscriptionRepository>.value(value: _state.subscriptionRepository),
      Provider<BackupRepository>.value(value: AppBackupRepository(_state)),
      Provider<LocationHost>.value(value: _state.locationHostAdapter),
      Provider<AgentToolContext>.value(value: _state.agentToolContextAdapter),
      Provider<AgentHost>.value(value: AppAgentHost(
        _state.agentToolContextAdapter,
        _state.messagingCoordinator.addNewMessageListener,
        _state.messagingCoordinator.removeNewMessageListener,
      )),
      Provider<UpdateService>.value(value: _state.updateService),
      Provider<UpdateDownloaderHost>.value(
        value: AppUpdateDownloaderHost(_state),
      ),
      Provider<SatelliteCoordinator>.value(value: _state.satelliteCoordinator),
      Provider<SatelliteSettingsRepository>.value(
        value: _state.satelliteSettings,
      ),
      ChangeNotifierProvider<SatelliteViewModel>(
        create: (context) => SatelliteViewModel(
          coordinator: context.read<SatelliteCoordinator>(),
          position: context.read<PositionSource>(),
          settings: context.read<SatelliteSettingsRepository>(),
        ),
      ),
    ];
    return MultiProvider(
      providers: providers,
      child: MaterialApp(
      key: ValueKey('app_${_state.uiSettingsRepository.reloadTick}'),
      navigatorKey: _navKey,
      scaffoldMessengerKey: _msgKey,
      title: 'APRSlocus',
      debugShowCheckedModeBanner: false,
      theme: _themeFor(Brightness.light),
      darkTheme: _themeFor(Brightness.dark),
      themeMode: _state.appThemeRepository.darkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      locale: _state.uiSettingsRepository.locale.isEmpty
          ? null
          : _localeOf(_state.uiSettingsRepository.locale),
      supportedLocales: const [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('en'),
        Locale('es'),
        Locale('ja'),
        Locale('id'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final scale = _state.uiSettingsRepository.uiScale;
        final bg = ThemeController.instance.buildBackdrop();
        Widget content = AppWidgetSync(child: child!);
        content = DesktopTrayHost(child: content);
        if (bg != null) {
          content = Stack(
            children: [
              Positioned.fill(child: bg),
              Positioned.fill(child: content),
            ],
          );
        }
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: content,
        );
      },
      home: ListenableBuilder(
        listenable: Listenable.merge([
          _state.uiSettingsRepository,
          _state.appThemeRepository,
          _state.gateRepository,
        ]),
        builder: (context, _) {
          final gate = _state.gateRepository;
          if (!gate.initialized) return const SplashPage();
          if (!gate.oobeDone) return const OobePage();
      final bl = gate.blacklistHit;
      if (bl != null) return BlacklistPage(hit: bl);
      if (gate.versionBlocked) return const MinVersionPage();
      if (gate.pendingDataNotice) return const DataNoticePage();
      if (gate.pendingConsent.isNotEmpty) {
        return const ConsentPage();
      }
      if (gate.pendingAgentNotice) return const AgentNoticePage();
      if (gate.pendingAgentAuth) return const AgentAuthPage();
      final sn = _state.updateService.strongNoticeNow;
      if (sn != null) return StrongNoticePage(notice: sn);
      _maybePromptNoServer();
      _maybePromptPermissions(context);
          if (!_updatePromptScheduled) {
            _updatePromptScheduled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!mounted) return;
              await maybePromptUpdateWelcome(
                  context: context, service: _state.updateService);
              if (!mounted) return;
              await maybePromptUpdate(
                  context: context, service: _state.updateService);
            });
          }
          _maybeScheduleHonorCelebration();
          return HrAlarmWatcher(
            child: _state.satelliteCoordinator.satelliteMode
                ? const SatelliteShell()
                : _state.uiSettingsRepository.lightMode
                    ? const LightShell()
                    : C.liteMode
                        ? const LiteShell()
                        : (C.sheetLayout
                            ? const HomeShell2()
                            : const HomePage()),
          );
        },
      ),
      ),
    );
  }
}

class _BackdropTransitionBuilder extends PageTransitionsBuilder {
  const _BackdropTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final inner = const PageTransitionsTheme()
            .builders[defaultTargetPlatform] ??
        const ZoomPageTransitionsBuilder();
    final backed = _TransitionBackdrop(animation: animation, child: child);
    final transitioned = inner.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      backed,
    );
    return transitioned;
  }
}

class _TransitionBackdrop extends StatefulWidget {
  final Animation<double> animation;

  final Widget child;

  const _TransitionBackdrop({required this.animation, required this.child});

  @override
  State<_TransitionBackdrop> createState() => _TransitionBackdropState();
}

class _TransitionBackdropState extends State<_TransitionBackdrop> {
  bool _on = false;

  bool get _moving {
    final s = widget.animation.status;
    return s != AnimationStatus.completed && s != AnimationStatus.dismissed;
  }

  @override
  void initState() {
    super.initState();
    _on = _moving;
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus _) {
    final on = _moving;
    if (on != _on) setState(() => _on = on);
  }

  @override
  Widget build(BuildContext context) {
    if (!_on) return widget.child;
    final backdrop =
        ThemeController.instance.buildBackdrop() ?? const SizedBox.shrink();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: backdrop),
        widget.child,
      ],
    );
  }
}
