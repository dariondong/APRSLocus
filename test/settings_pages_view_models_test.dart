import 'package:aprslocus/domain/beacon/smart_beacon_tier.dart';
import 'package:aprslocus/domain/health/steps_status.dart';
import 'package:aprslocus/domain/position/gps_debug_log.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/model/consent.dart';
import 'package:aprslocus/ui/scenes/settings/advanced_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/beacon_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/connection_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/data_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/display_settings_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/station_identity_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/station_settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_acn_repository.dart';
import 'support/fakes/fake_app_lifecycle_repository.dart';
import 'support/fakes/fake_app_theme_repository.dart';
import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_audio_device_repository.dart';
import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_gate_repository.dart';
import 'support/fakes/fake_guide_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_log_repository.dart';
import 'support/fakes/fake_maintenance_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_message_repository.dart';
import 'support/fakes/fake_notice_repository.dart';
import 'support/fakes/fake_packet_tx_repository.dart';
import 'support/fakes/fake_power_save_repository.dart';
import 'support/fakes/fake_sport_rank_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_system_ui_repository.dart';
import 'support/fakes/fake_track_group_repository.dart';
import 'support/fakes/fake_ui_intent_repository.dart';
import 'support/fakes/fake_ui_settings_repository.dart';

void main() {
  group('StationIdentityViewModel', () {
    test('syncs initial state and delegates identity mutations', () {
      final identity = FakeIdentityRepository(
        myCall: 'BG7LZG',
        myFullCall: 'BG7LZG-9',
        mySsid: '9',
        myComment: 'hi',
      );
      final aprs = FakeAprsIsRepository();
      final beacon = FakeBeaconRepository()
        ..connected = true
        ..myPositionReportable = true
        ..hasPhg = true
        ..phgPreview = 'PHG';
      final vm = StationIdentityViewModel(
        identity: identity,
        aprs: aprs,
        beacon: beacon,
      );
      expect(vm.state.myCall, 'BG7LZG');
      expect(vm.state.mySsid, '9');
      expect(vm.state.connected, isTrue);
      expect(vm.state.hasPhg, isTrue);
      expect(vm.state.statusIntervalSec, 30);

      vm.setCall(' bg7lzg ');
      vm.setComment(' hello ');
      vm.setSsid('7');
      vm.setAprsStatusText('status');
      vm.setStatusIntervalSec(60);
      expect(identity.myCall, 'BG7LZG');
      expect(identity.myComment, 'hello');
      expect(identity.mySsid, '7');
      expect(aprs.aprsStatusText, 'status');
      expect(aprs.statusIntervalSec, 60);
      expect(vm.state.myComment, 'hello');
      expect(vm.state.statusIntervalSec, 60);
      vm.dispose();
    });

    test('transmit sends position only when reportable and notifies once', () {
      final identity = FakeIdentityRepository();
      final aprs = FakeAprsIsRepository();
      final beacon = FakeBeaconRepository()
        ..hasPhg = true
        ..myPositionReportable = true;
      final vm = StationIdentityViewModel(
        identity: identity,
        aprs: aprs,
        beacon: beacon,
      );
      var notifications = 0;
      vm.addListener(() => notifications++);
      final result = vm.transmit();
      expect(result.sentPosition, isTrue);
      expect(result.noFix, isFalse);
      expect(beacon.sendBeaconCalls, 1);
      expect(aprs.sendStatusCalls, 1);
      identity.applySymbol('k');
      identity.notifyListeners();
      expect(notifications, 1);
      vm.dispose();
    });

    test('dispose stops repo updates', () {
      final identity = FakeIdentityRepository();
      final vm = StationIdentityViewModel(
        identity: identity,
        aprs: FakeAprsIsRepository(),
        beacon: FakeBeaconRepository(),
      );
      vm.dispose();
      identity.setCall('NEW');
      expect(vm.state.myCall, 'BG7LZG-9');
    });
  });

  group('StationSettingsViewModel', () {
    test('syncs symbol, grid and position and delegates applySymbol', () {
      final identity = FakeIdentityRepository(mySymbol: '>');
      final location = FakeLocationRepository()
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4;
      final vm = StationSettingsViewModel(
        identity: identity,
        location: location,
      );
      expect(vm.state.mySymbol, '>');
      expect(vm.state.myGrid, 'OL63');
      var notifications = 0;
      vm.addListener(() => notifications++);
      vm.applySymbol('-');
      expect(identity.mySymbol, '-');
      expect(identity.symbols, ['-']);
      expect(vm.state.mySymbol, '-');
      expect(notifications, 1);
      identity.notifyListeners();
      expect(notifications, 1);
      vm.dispose();
    });

    test('location notification updates position string', () {
      final location = FakeLocationRepository();
      final vm = StationSettingsViewModel(
        identity: FakeIdentityRepository(),
        location: location,
      );
      expect(vm.state.myGrid, '--');
      location
        ..myHasFix = true
        ..myLat = 1
        ..myLng = 2
        ..publish();
      expect(vm.state.myGrid, 'OL63');
      vm.dispose();
    });
  });

  group('BeaconSettingsViewModel', () {
    BeaconSettingsViewModel build({
      FakeLocationRepository? location,
      FakeBeaconRepository? beacon,
      FakeSportRankRepository? sport,
      FakePowerSaveRepository? power,
      FakeGateRepository? gate,
      FakeUiSettingsRepository? ui,
      FakeUiIntentRepository? uiIntent,
    }) {
      return BeaconSettingsViewModel(
        beacon: beacon ?? FakeBeaconRepository(),
        location: location ?? FakeLocationRepository(),
        sport: sport ?? FakeSportRankRepository(),
        power: power ?? FakePowerSaveRepository(),
        gate: gate ?? FakeGateRepository(),
        ui: ui ?? FakeUiSettingsRepository(),
        uiIntent: uiIntent ?? FakeUiIntentRepository(),
        identity: FakeIdentityRepository(),
      );
    }

    test('syncs initial state from repositories', () {
      final beacon = FakeBeaconRepository()
        ..beaconEnabled = true
        ..beaconInterval = 90
        ..beaconForceCoarse = true
        ..beaconBarDetailed = false
        ..beaconNeedsRfEnable = true
        ..smartBeaconEnabled = true
        ..smartTiers = [SmartBeaconTier(minSpeed: 5)];
      final location = FakeLocationRepository()
        ..myHasFix = true
        ..myLat = 1.5
        ..myLng = 2.5
        ..mySats = 7
        ..locationMode = 'network'
        ..gpsIntervalSec = 5
        ..gpsAdaptive = false
        ..extGpsStandby = true;
      final sport = FakeSportRankRepository()
        ..stepsToday = 123
        ..stepsStatus = StepsStatus.ok;
      final vm = build(location: location, beacon: beacon, sport: sport);
      expect(vm.state.beaconEnabled, isTrue);
      expect(vm.state.beaconInterval, 90);
      expect(vm.state.beaconForceCoarse, isTrue);
      expect(vm.state.beaconBarDetailed, isFalse);
      expect(vm.state.beaconNeedsRfEnable, isTrue);
      expect(vm.state.smartBeaconEnabled, isTrue);
      expect(vm.state.smartTiers.length, 1);
      expect(vm.state.mySats, 7);
      expect(vm.state.stepsToday, 123);
      expect(vm.state.useSimLocation, isFalse);
      expect(vm.state.locRunning, isFalse);
      vm.dispose();
    });

    test('delegates setters and commands', () async {
      final beacon = FakeBeaconRepository();
      final sport = FakeSportRankRepository();
      final gate = FakeGateRepository();
      final ui = FakeUiSettingsRepository();
      final uiIntent = FakeUiIntentRepository();
      final vm = build(
        beacon: beacon,
        sport: sport,
        gate: gate,
        ui: ui,
        uiIntent: uiIntent,
      );
      vm.setBeaconEnabled(true);
      vm.setBeaconInterval(30);
      vm.setBeaconNetInterval(120);
      vm.setBeaconForceCoarse(true);
      vm.setBeaconAmbiguity(2);
      vm.setAutoStartMode(2);
      vm.setBeaconIncludeSteps(true);
      vm.setBeaconIncludeSats(true);
      vm.setSensorAssist(false);
      vm.setLowBatteryAsk(false);
      vm.setPowerSave(true);
      vm.setPowerSaveNotice(false);
      vm.startPick();
      expect(beacon.beaconEnabled, isTrue);
      expect(beacon.beaconInterval, 30);
      expect(beacon.beaconNetInterval, 120);
      expect(beacon.beaconForceCoarse, isTrue);
      expect(vm.state.beaconAmbiguity, 2);
      expect(ui.autoStartMode, 2);
      expect(sport.beaconIncludeSteps, isTrue);
      expect(beacon.beaconIncludeSats, isTrue);
      expect(ui.sensorAssist, isFalse);
      expect(ui.lowBatteryAsk, isFalse);
      expect(vm.state.powerSave, isTrue);
      expect(vm.state.powerSaveNotice, isFalse);
      expect(uiIntent.startPickCalls, 1);

      await vm.enableRfBeaconCommand.execute();
      expect(beacon.enableRfBeaconCalls, 1);
      expect(vm.enableRfBeaconCommand.completed, isTrue);

      await vm.requestStepsPermissionCommand.execute();
      expect(sport.requestStepsPermissionCalls, 1);
      expect(vm.requestStepsPermissionCommand.completed, isTrue);

      vm.ensureConsent(ConsentScope.rf);
      expect(gate.ensureConsentCalls, 1);
      expect(gate.requestedConsent.first, {ConsentScope.rf});
      await vm.revokeConsentCommand.execute(ConsentScope.rf);
      await vm.clearConsentLogCommand.execute();
      expect(gate.revokeConsentCalls, 1);
      expect(gate.clearConsentLogCalls, 1);
      vm.dispose();
    });

    test('avoids duplicate notifications and stops on dispose', () async {
      final beacon = FakeBeaconRepository();
      final vm = BeaconSettingsViewModel(
        beacon: beacon,
        location: FakeLocationRepository(),
        sport: FakeSportRankRepository(),
        power: FakePowerSaveRepository(),
        gate: FakeGateRepository(),
        ui: FakeUiSettingsRepository(),
        uiIntent: FakeUiIntentRepository(),
        identity: FakeIdentityRepository(),
      );
      var notifications = 0;
      vm.addListener(() => notifications++);
      beacon.notifyListeners();
      expect(notifications, 0);
      vm.setBeaconForceCoarse(true);
      expect(notifications, 1);
      beacon.notifyListeners();
      expect(notifications, 1);
      vm.dispose();
      beacon.notifyListeners();
      expect(notifications, 1);
    });
  });

  group('ConnectionSettingsViewModel', () {
    ConnectionSettingsViewModel build({
      FakeStationStatsRepository? stats,
      FakeMessageRepository? messages,
      FakeLinkSourceRepository? linkSource,
    }) {
      return ConnectionSettingsViewModel(
        aprs: FakeAprsIsRepository(),
        acn: FakeAcnRepository(),
        links: FakeDeviceLinksRepository(),
        audioDevice: FakeAudioDeviceRepository(),
        linkSource: linkSource ?? FakeLinkSourceRepository(),
        stats: stats ?? FakeStationStatsRepository(),
        messages: messages ?? FakeMessageRepository(),
      );
    }

    test('syncs connection and filter state', () {
      final stats = FakeStationStatsRepository()
        ..filterLat = 10
        ..filterLng = 20
        ..filterRadius = 500
        ..filterFollow = false
        ..receiveCountries = ['CN', 'JP']
        ..receiveOthers = true;
      final messages = FakeMessageRepository()
        ..acceptOtherSsidMsgs = true
        ..msgResend = true
        ..msgResendGapSec = 60
        ..msgResendTimes = 3;
      final linkSource = FakeLinkSourceRepository()
        ..connected = true
        ..connecting = false
        ..dataSourceMsg = 'aprsis'
        ..upSources.add('aprsis')
        ..posTxSources.add('aprsis');
      final vm = build(
        stats: stats,
        messages: messages,
        linkSource: linkSource,
      );
      expect(vm.state.filterLat, 10);
      expect(vm.state.filterRadius, 500);
      expect(vm.state.filterFollow, isFalse);
      expect(vm.state.receiveCountries, ['CN', 'JP']);
      expect(vm.state.receiveOthers, isTrue);
      expect(vm.state.acceptOtherSsidMsgs, isTrue);
      expect(vm.state.msgResend, isTrue);
      expect(vm.state.msgResendGapSec, 60);
      expect(vm.state.msgResendTimes, 3);
      expect(vm.state.connected, isTrue);
      expect(vm.state.aprsIsUp, isTrue);
      expect(vm.state.posTxAprsIs, isTrue);
      vm.dispose();
    });

    test('delegates filter, receive and resend mutations', () async {
      final stats = FakeStationStatsRepository();
      final messages = FakeMessageRepository();
      final linkSource = FakeLinkSourceRepository();
      final vm = build(
        stats: stats,
        messages: messages,
        linkSource: linkSource,
      );
      vm.setFilter(1.5, 2.5, 100);
      vm.setFilterFollow(false);
      vm.setReceiveOthers(true);
      vm.addReceiveCountry('CN');
      vm.removeReceiveCountry('CN');
      vm.setAcceptOtherSsidMsgs(true);
      vm.setMsgResend(true);
      vm.setMsgResendGap(60);
      vm.setMsgResendTimes(5);
      vm.toggleSource('aprsis', false);
      vm.setAcnOn(true);
      vm.toggleConnect();
      await Future<void>.value();
      expect(stats.filterLat, 1.5);
      expect(stats.filterLng, 2.5);
      expect(stats.filterRadius, 100);
      expect(stats.filterFollow, isFalse);
      expect(stats.receiveOthers, isTrue);
      expect(stats.receiveCountries, isEmpty);
      expect(messages.acceptOtherSsidMsgs, isTrue);
      expect(messages.msgResend, isTrue);
      expect(messages.msgResendGapSec, 60);
      expect(messages.msgResendTimes, 5);
      expect(linkSource.toggleCalls, 1);
      expect(linkSource.connected, isTrue);
      vm.dispose();
    });

    test('updates state on notify and suppresses equal state', () {
      final stats = FakeStationStatsRepository();
      final vm = build(stats: stats);
      var notifications = 0;
      vm.addListener(() => notifications++);
      stats.publish();
      expect(notifications, 0);
      stats.filterRadius = 800;
      stats.publish();
      expect(vm.state.filterRadius, 800);
      expect(notifications, 1);
      vm.dispose();
      stats.publish();
      expect(notifications, 1);
    });
  });

  group('DisplaySettingsViewModel', () {
    late FakeAppThemeRepository theme;
    late FakeUiSettingsRepository ui;
    late FakeSystemUiRepository systemUi;
    late FakeMapSettingsRepository mapSettings;
    late FakeFeatureSettingsRepository feature;
    late FakeNoticeRepository notice;
    late FakeAppLifecycleRepository lifecycle;
    late FakeLocationRepository location;

    setUp(() {
      theme = FakeAppThemeRepository()..darkMode = true;
      ui = FakeUiSettingsRepository()
        ..uiScale = 1.15
        ..notifStyle = 'live'
        ..coordFormat = 'dm'
        ..mapRecentHours = 12;
      systemUi = FakeSystemUiRepository();
      mapSettings = FakeMapSettingsRepository()..mapType = 'osm';
      feature = FakeFeatureSettingsRepository()..weatherEnabled = true;
      notice = FakeNoticeRepository()..noticeBanner = false;
      lifecycle = FakeAppLifecycleRepository()..closeToTray = false;
      location = FakeLocationRepository();
    });

    DisplaySettingsViewModel build() => DisplaySettingsViewModel(
      theme: theme,
      ui: ui,
      systemUi: systemUi,
      mapSettings: mapSettings,
      feature: feature,
      notice: notice,
      lifecycle: lifecycle,
      location: location,
    );

    test('syncs initial display preferences', () {
      final vm = build();
      expect(vm.state.darkMode, isTrue);
      expect(vm.state.uiScale, 1.15);
      expect(vm.state.notifStyle, 'live');
      expect(vm.state.notifLiveUpdates, isTrue);
      expect(vm.state.coordFormat, 'dm');
      expect(vm.state.mapRecentHours, 12);
      expect(vm.state.mapType, 'osm');
      expect(vm.state.weatherEnabled, isTrue);
      expect(vm.state.noticeBanner, isFalse);
      expect(vm.state.closeToTray, isFalse);
      vm.dispose();
    });

    test('delegates setters and theme dark mode flow', () {
      final vm = build();
      vm.setThemeColor('16A34A');
      vm.setUiMaterial('glass');
      vm.setUiScale(1.3);
      vm.setAutoPerfMode(false);
      vm.setNotifStyle('plain');
      vm.setNotifLiveText('grid');
      vm.setLocale('zh');
      vm.setCoordFormat('dms');
      vm.setCoordDatum('gcj');
      vm.setMapType('gaode');
      vm.setMapCenterCoord(true);
      vm.setMapLabelsAlways(true);
      vm.setMapRecentHours(24);
      vm.setHeatLevel(2);
      vm.setWeatherEnabled(false);
      vm.setNoticeBanner(true);
      vm.setCloseToTray(true);
      vm.reloadUi();
      vm.setDarkMode(false);
      expect(ui.themeColor, '16A34A');
      expect(ui.uiMaterial, 'glass');
      expect(ui.uiScale, 1.3);
      expect(ui.autoPerfMode, isFalse);
      expect(ui.notifStyle, 'plain');
      expect(ui.notifLiveText, 'grid');
      expect(systemUi.locale, 'zh');
      expect(ui.coordFormat, 'dms');
      expect(ui.coordDatum, 'gcj');
      expect(mapSettings.mapType, 'gaode');
      expect(ui.mapCenterCoord, isTrue);
      expect(ui.mapLabelsAlways, isTrue);
      expect(ui.mapRecentHours, 24);
      expect(ui.heatLevel, 2);
      expect(feature.weatherEnabled, isFalse);
      expect(notice.noticeBanner, isTrue);
      expect(lifecycle.closeToTray, isTrue);
      expect(ui.calls, contains('reloadUi'));
      expect(theme.applyCalls, 1);
      expect(theme.persistCalls, 1);
      expect(theme.notifyCalls, 1);
      vm.dispose();
    });

    test('stops updating after dispose', () {
      final vm = build();
      var notifications = 0;
      vm.addListener(() => notifications++);
      ui.notifyListeners();
      expect(notifications, 0);
      ui.uiScale = 0.9;
      ui.notifyListeners();
      expect(vm.state.uiScale, 0.9);
      expect(notifications, 1);
      vm.dispose();
      ui.notifyListeners();
      expect(notifications, 1);
    });
  });

  group('DataSettingsViewModel', () {
    late FakeStationStatsRepository stats;
    late FakeMessageRepository messages;
    late FakeTrackGroupRepository groups;
    late FakeLogRepository logs;
    late FakeMaintenanceRepository maintenance;

    setUp(() {
      stats = FakeStationStatsRepository()
        ..maxStations = 150
        ..maxPackets = 3000
        ..maxTrackPts = 500
        ..onlineWindowMin = 10
        ..stationRetentionDays = 14
        ..pruneResult = 4;
      messages = FakeMessageRepository();
      groups = FakeTrackGroupRepository();
      logs = FakeLogRepository();
      maintenance = FakeMaintenanceRepository();
    });

    DataSettingsViewModel build() => DataSettingsViewModel(
      stats: stats,
      messages: messages,
      groups: groups,
      logs: logs,
      maintenance: maintenance,
    );

    test('syncs limits and retention', () {
      final vm = build();
      expect(vm.state.maxStations, 150);
      expect(vm.state.maxPackets, 3000);
      expect(vm.state.maxTrackPts, 500);
      expect(vm.state.onlineWindowMin, 10);
      expect(vm.state.stationRetentionDays, 14);
      expect(vm.state.myFullCall, 'BG7LZG-9');
      vm.dispose();
    });

    test('delegates maintenance actions and prune preview', () async {
      final vm = build();
      vm.setMaxStations(200);
      vm.setMaxPackets(4000);
      vm.setMaxTrackPts(700);
      vm.setOnlineWindowMin(20);
      vm.setStationRetentionDays(30);
      expect(stats.maxStations, 200);
      expect(stats.maxPackets, 4000);
      expect(stats.maxTrackPts, 700);
      expect(stats.onlineWindowMin, 20);
      expect(stats.stationRetentionDays, 30);
      expect(vm.prunableStationCountFor(30), 4);
      expect(vm.pruneOldStations(30), 4);
      expect(stats.calls, contains('pruneOldStations:30'));
      vm.clearMessages();
      vm.clearStations();
      vm.clearAllData();
      expect(messages.clearMessagesCalls, 1);
      expect(stats.clearStationsCalls, 1);
      expect(maintenance.clearAllDataCalls, 1);
      await vm.factoryResetCommand.execute();
      expect(maintenance.factoryResetCalls, 1);
      expect(vm.factoryResetCommand.completed, isTrue);
      vm.dispose();
    });

    test('suppresses unchanged notifications and stops after dispose', () {
      final vm = build();
      var notifications = 0;
      vm.addListener(() => notifications++);
      stats.publish();
      expect(notifications, 0);
      stats.maxStations = 175;
      stats.publish();
      expect(vm.state.maxStations, 175);
      expect(notifications, 1);
      vm.dispose();
      stats.publish();
      expect(notifications, 1);
    });
  });

  group('AdvancedSettingsViewModel', () {
    late FakeUiSettingsRepository ui;
    late FakeGateRepository gate;
    late FakeLogRepository logs;
    late FakeGuideRepository guides;
    late FakeAppLifecycleRepository lifecycle;
    late FakeStationStatsRepository stats;
    late FakePacketTxRepository packetTx;
    late FakeAprsIsRepository aprs;

    setUp(() {
      ui = FakeUiSettingsRepository()
        ..devMode = true
        ..labLandscape = true;
      gate = FakeGateRepository()
        ..agentAllowed = true
        ..agentAuthChecking = false;
      logs = FakeLogRepository();
      guides = FakeGuideRepository();
      lifecycle = FakeAppLifecycleRepository();
      stats = FakeStationStatsRepository()
        ..packetsRx = 12
        ..packetsTx = 3;
      packetTx = FakePacketTxRepository()..injectResult = 'ok';
      aprs = FakeAprsIsRepository()..connInfo = 'connected';
    });

    AdvancedSettingsViewModel build() => AdvancedSettingsViewModel(
      ui: ui,
      gate: gate,
      logs: logs,
      guides: guides,
      lifecycle: lifecycle,
      stats: stats,
      packetTx: packetTx,
      aprs: aprs,
    );

    test('syncs initial advanced state', () {
      final vm = build();
      expect(vm.state.devMode, isTrue);
      expect(vm.state.labLandscape, isTrue);
      expect(vm.state.agentAllowed, isTrue);
      expect(vm.state.packetsRx, 12);
      expect(vm.state.packetsTx, 3);
      expect(vm.state.connInfo, 'connected');
      vm.dispose();
    });

    test('GPS debug toggle clears old records and logs enable', () {
      GpsDebugLog.instance.clear();
      GpsDebugLog.instance.add('old', raw: true);
      final vm = build();
      vm.setGpsDebugOn(true);
      expect(ui.gpsDebugOn, isTrue);
      expect(vm.state.gpsDebugOn, isTrue);
      expect(GpsDebugLog.instance.rawCount, 0);
      expect(
        GpsDebugLog.instance.entries.map((e) => e.message),
        contains('开启 GPS 调试记录'),
      );
      GpsDebugLog.instance.clear();
      vm.dispose();
    });

    test('delegates toggles, packet tools and resets', () {
      final vm = build();
      vm.setDevMode(false);
      vm.setLabLandscape(false);
      vm.setGpsDebugOn(true);
      vm.setAgentEnabled(false);
      expect(ui.devMode, isFalse);
      expect(ui.labLandscape, isFalse);
      expect(ui.gpsDebugOn, isTrue);
      expect(vm.state.gpsDebugOn, isTrue);
      expect(gate.setAgentEnabledCalls, 1);
      expect(vm.injectRawPacket('raw'), 'ok');
      expect(packetTx.injected, ['raw']);
      vm.clearPackets();
      expect(packetTx.clearCalls, 1);
      guides.seen.add('settings');
      vm.resetGuides();
      expect(guides.seen, isEmpty);
      vm.restartOobe();
      expect(lifecycle.restartOobeCalls, 1);
      vm.dispose();
    });

    test('ignores repo notifications after dispose', () {
      final vm = build();
      var notifications = 0;
      vm.addListener(() => notifications++);
      aprs.connInfo = 'changed';
      aprs.notifyListeners();
      expect(vm.state.connInfo, 'changed');
      expect(notifications, 1);
      vm.dispose();
      aprs.connInfo = 'later';
      aprs.notifyListeners();
      expect(notifications, 1);
    });
  });
}
