import 'dart:async';

import 'package:aprslocus/domain/repositories/widget_sync_repository.dart';
import 'package:aprslocus/domain/settings/app_mode.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/devices/acn_link_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/feature_page.dart';
import 'package:aprslocus/ui/scenes/settings/feature_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/guide_center_page.dart';
import 'package:aprslocus/ui/scenes/settings/guide_center_view_model.dart';
import 'package:aprslocus/ui/scenes/system/app_widget_sync.dart';
import 'package:aprslocus/ui/scenes/system/app_widget_sync_view_model.dart';
import 'package:aprslocus/ui/scenes/system/desktop_tray.dart';
import 'package:aprslocus/ui/scenes/system/desktop_tray_view_model.dart';
import 'package:aprslocus/utils/features.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_acn_repository.dart';
import 'support/fakes/fake_app_lifecycle_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';

class _FakeWidgetSyncRepository extends ChangeNotifier
    implements WidgetSyncRepository {
  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  String myGrid = '';

  @override
  String nextBeaconIn = '--';

  @override
  List<Station> stations = <Station>[];

  @override
  Set<String> enabledSources = <String>{};

  @override
  bool icomLanOn = false;

  @override
  String icomLanModelId = '';

  @override
  String myFullCall = 'N0CALL';

  @override
  int packetsRx = 0;

  @override
  int packetsTx = 0;

  int ensureLocationCalls = 0;
  int refreshNoticeCalls = 0;
  bool? lastRefreshForce;
  Completer<void>? ensureCompleter;
  Completer<void>? refreshCompleter;

  void publish() => notifyListeners();

  @override
  bool isUp(String src) => false;

  @override
  Future<void> ensureLocationRunning() async {
    ensureLocationCalls++;
    final completer = ensureCompleter;
    if (completer != null) await completer.future;
  }

  @override
  Future<void> refreshStrongNotice({bool force = false}) async {
    refreshNoticeCalls++;
    lastRefreshForce = force;
    final completer = refreshCompleter;
    if (completer != null) await completer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestAcnRepository extends FakeAcnRepository {
  @override
  bool cloudSyncOn = false;

  int fetchInfoCalls = 0;
  Completer<void>? fetchCompleter;

  @override
  Future<void> fetchAcnInfo() async {
    fetchInfoCalls++;
    final completer = fetchCompleter;
    if (completer != null) await completer.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('AppWidgetSyncViewModel', () {
    test('syncs snapshot, forwards repo updates, and delegates async actions',
        () async {
      final repo = _FakeWidgetSyncRepository()
        ..myHasFix = true
        ..myLat = 31.23
        ..myLng = 121.47
        ..myGrid = 'PM01rf'
        ..nextBeaconIn = '28s'
        ..stations = <Station>[
          Station(
            call: 'BG4ABC-9',
            symbol: '>',
            lat: 31.2,
            lng: 121.4,
            lastHeard: DateTime(2026, 12, 17),
          ),
        ];
      final vm = AppWidgetSyncViewModel(widgetSync: repo);

      expect(identical(vm.widgetSync, repo), isTrue);
      expect(vm.myHasFix, isTrue);
      expect(vm.myLat, 31.23);
      expect(vm.myLng, 121.47);
      expect(vm.myGrid, 'PM01rf');
      expect(vm.nextBeaconIn, '28s');
      expect(vm.stationCount, 1);

      var notifications = 0;
      vm.addListener(() => notifications++);

      repo.packetsRx = 42;
      repo.publish();
      expect(notifications, 1);

      repo.myGrid = 'PM01rg';
      repo.publish();
      expect(notifications, 2);
      expect(vm.state.myGrid, 'PM01rg');

      await vm.ensureLocationRunning();
      await vm.refreshStrongNotice(force: true);
      expect(repo.ensureLocationCalls, 1);
      expect(repo.refreshNoticeCalls, 1);
      expect(repo.lastRefreshForce, isTrue);

      vm.dispose();
      repo.myGrid = 'PM01rh';
      repo.publish();
      expect(notifications, 2);
      await vm.ensureLocationRunning();
      await vm.refreshStrongNotice();
      expect(repo.ensureLocationCalls, 1);
      expect(repo.refreshNoticeCalls, 1);
      repo.dispose();
    });

    test('guards async post-await updates when disposed mid-flight', () async {
      final ensureCompleter = Completer<void>();
      final repo = _FakeWidgetSyncRepository()
        ..ensureCompleter = ensureCompleter;
      final vm = AppWidgetSyncViewModel(widgetSync: repo);
      var notifications = 0;
      vm.addListener(() => notifications++);

      final future = vm.ensureLocationRunning();
      vm.dispose();
      repo.myGrid = 'PM99aa';
      ensureCompleter.complete();
      await future;

      expect(notifications, 0);
      expect(vm.state.myGrid, '');
      repo.dispose();
    });

    testWidgets('AppWidgetSync renders child with injected viewModel',
        (tester) async {
      final repo = _FakeWidgetSyncRepository();
      final vm = AppWidgetSyncViewModel(widgetSync: repo);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: AppWidgetSync(
            viewModel: vm,
            child: const Text('widget-sync-child'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('widget-sync-child'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
    });
  });

  group('DesktopTrayViewModel', () {
    test('syncs lifecycle state, gates shutdown, and unsubscribes on dispose',
        () async {
      final lifecycle = FakeAppLifecycleRepository();
      final vm = DesktopTrayViewModel(lifecycle: lifecycle);

      expect(vm.state.closeToTray, isTrue);
      expect(vm.state.isDisposed, isFalse);

      var notifications = 0;
      vm.addListener(() => notifications++);

      lifecycle.setCloseToTray(false);
      expect(vm.state.closeToTray, isFalse);
      expect(notifications, 1);

      expect(await vm.shutdownForExit(), isTrue);
      expect(lifecycle.shutdownCalls, 1);

      lifecycle.isDisposed = true;
      expect(await vm.shutdownForExit(), isFalse);
      expect(lifecycle.shutdownCalls, 1);

      vm.dispose();
      lifecycle.setCloseToTray(true);
      expect(notifications, 1);
      lifecycle.dispose();
    });

    testWidgets('DesktopTrayHost renders child with injected viewModel',
        (tester) async {
      final lifecycle = FakeAppLifecycleRepository();
      final vm = DesktopTrayViewModel(lifecycle: lifecycle);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: DesktopTrayHost(
            viewModel: vm,
            child: const Text('tray-host-child'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('tray-host-child'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      lifecycle.dispose();
    });
  });

  group('FeatureViewModel', () {
    test('syncs and updates feature settings, locks modules in lite/light mode',
        () {
      final repo = FakeFeatureSettingsRepository()
        ..appMode = AppMode.classic
        ..miniItems = <String>['speed', 'beaconIn']
        ..miniStyle = 'compact'
        ..weatherEnabled = true;
      final vm = FeatureViewModel(features: repo);

      expect(vm.state.appMode, AppMode.classic);
      expect(vm.state.miniHas('speed'), isTrue);
      expect(vm.state.miniHas('grid'), isFalse);
      expect(vm.state.miniStyle, 'compact');
      expect(vm.state.weatherEnabled, isTrue);
      expect(vm.state.modulesLocked, isFalse);
      expect(vm.state.featureEnabled(AppFeature.rank), isTrue);

      vm.setAppMode(AppMode.satellite);
      vm.toggleMiniItem('grid');
      vm.setMiniStyle('large');
      vm.setFeature(AppFeature.rank.id, false);
      vm.setWeatherEnabled(false);

      expect(vm.state.appMode, AppMode.satellite);
      expect(vm.state.miniHas('grid'), isTrue);
      expect(vm.state.miniStyle, 'large');
      expect(vm.state.featureEnabled(AppFeature.rank), isFalse);
      expect(vm.state.weatherEnabled, isFalse);

      var notifications = 0;
      vm.addListener(() => notifications++);
      repo.liteMode = true;
      repo.publish();
      expect(notifications, 1);
      expect(vm.state.modulesLocked, isTrue);

      vm.dispose();
      vm.setAppMode(AppMode.sheet);
      expect(repo.appMode, AppMode.satellite);
      repo.publish();
      expect(notifications, 1);
      repo.dispose();
    });

    testWidgets('FeaturePage renders and delegates taps with injected viewModel',
        (tester) async {
      final repo = FakeFeatureSettingsRepository();
      final vm = FeatureViewModel(features: repo);
      final l10n = lookupAppLocalizations(const Locale('en'));

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: FeaturePage(viewModel: vm),
        ),
      );
      await tester.pump();

      await tester.tap(find.text(l10n.uiLayoutClassic));
      await tester.pump();
      expect(repo.appMode, AppMode.classic);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      repo.dispose();
    });
  });

  group('GuideCenterViewModel', () {
    test('delegates restartOobe and detaches listener on dispose', () {
      final lifecycle = FakeAppLifecycleRepository();
      final vm = GuideCenterViewModel(lifecycle: lifecycle);

      expect(vm.state.isDisposed, isFalse);
      expect(vm.state.restartRequests, 0);

      vm.restartOobe();
      expect(lifecycle.restartOobeCalls, 1);
      expect(vm.state.restartRequests, 1);

      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.dispose();

      vm.restartOobe();
      expect(lifecycle.restartOobeCalls, 1);
      lifecycle.setCloseToTray(false);
      expect(notifications, 0);
      lifecycle.dispose();
    });

    testWidgets('GuideCenterPage triggers restartOobe on injected viewModel',
        (tester) async {
      final lifecycle = FakeAppLifecycleRepository();
      final vm = GuideCenterViewModel(lifecycle: lifecycle);
      final l10n = lookupAppLocalizations(const Locale('en'));

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: GuideCenterPage(viewModel: vm),
        ),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.widgetWithText(OutlinedButton, l10n.restartWizard),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(OutlinedButton, l10n.restartWizard));
      await tester.pump();
      expect(lifecycle.restartOobeCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      lifecycle.dispose();
    });
  });

  group('AcnLinkViewModel', () {
    test('syncs ACN fields, fetches info, and guards disposed state', () async {
      final fetchCompleter = Completer<void>();
      final repo = _TestAcnRepository()
        ..acnOn = true
        ..acnConnected = true
        ..cloudSyncOn = true
        ..acnServer = 'aprsnet.cn'
        ..acnPort = 14580
        ..acnRx = 12
        ..fetchCompleter = fetchCompleter;
      final vm = AcnLinkViewModel(acn: repo);

      expect(vm.state.acnOn, isTrue);
      expect(vm.state.acnConnected, isTrue);
      expect(vm.state.cloudSyncOn, isTrue);
      expect(vm.state.acnServer, 'aprsnet.cn');
      expect(vm.state.acnPort, 14580);
      expect(vm.state.acnRx, 12);

      var notifications = 0;
      vm.addListener(() => notifications++);

      final fetchFuture = vm.fetchAcnInfo();
      expect(repo.fetchInfoCalls, 1);
      repo.acnRx = 15;
      fetchCompleter.complete();
      await fetchFuture;
      expect(vm.state.acnRx, 15);
      expect(notifications, 1);

      repo.cloudSyncOn = false;
      repo.publish();
      expect(vm.state.cloudSyncOn, isFalse);
      expect(notifications, 2);

      vm.dispose();
      repo.cloudSyncOn = true;
      repo.publish();
      expect(notifications, 2);
      await vm.fetchAcnInfo();
      expect(repo.fetchInfoCalls, 1);
      repo.dispose();
    });
  });
}
