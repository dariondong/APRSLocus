import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('dispose flushes pending debounced persist', () async {
    final store = FakeKeyValueStore();
    final t = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    t.container.identityRepository.setCall('BG2XYZ');
    t.container.identityRepository.setSsid('7');
    t.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(store.getString('myCall'), 'BG2XYZ');
    expect(store.getString('mySsid'), '7');
  });

  test('coordinator mutations win over legacy container copies on persist',
      () async {
    final store = FakeKeyValueStore();
    final t = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final c = t.container;

    c.linkOrchestrator.applyAcnServerConfig(
      server: 'acn.example',
      port: 1234,
      passcode: 'p',
    );
    c.uiSettingsRepository.setNotifStyle('live');
    c.uiSettingsRepository.setNotifLiveText('batt');
    c.uiSettingsRepository.setAutoStartMode(2);
    c.beaconCoordinator.setOnAirOn(true);
    c.beaconCoordinator.setOnAirMaxKm(88);
    c.beaconCoordinator.setNetworkSymbol('N');
    c.rfRelayAndIgateCoordinator.setK10AutoFollow(true);
    c.rfRelayAndIgateCoordinator.setK10AutoFeed(false);
    c.healthCoordinator.setBeaconIncludeHr(false);
    c.healthCoordinator.setBeaconIncludeSteps(true);
    c.beaconCoordinator.addMileage(1.5);
    await c.preferencesCoordinator.persistNow();

    expect(store.getString('acnServer'), 'acn.example');
    expect(store.getInt('acnPort'), 1234);
    expect(store.getString('acnPasscode'), isNull);
    expect(await t.secureStore.getString('acnPasscode'), 'p');
    expect(store.getString('notifStyle'), 'live');
    expect(store.getString('notifLiveText'), 'batt');
    expect(store.getInt('autoStartMode'), 2);
    expect(store.getBool('onAirOn'), isTrue);
    expect(store.getInt('onAirMaxKm'), 88);
    expect(store.getString('networkSymbol'), 'N');
    expect(store.getBool('k10AutoFollow'), isTrue);
    expect(store.getBool('k10AutoFeed'), isFalse);
    expect(store.getBool('beaconIncludeHr'), isFalse);
    expect(store.getBool('beaconIncludeSteps'), isTrue);
    expect(store.getDouble('totalMileageKm'), 1.5);

    expect(c.linkOrchestrator.acnServer, 'acn.example');
    expect(c.notificationCoordinator.notifStyle, 'live');
    expect(c.beaconCoordinator.onAirOn, isTrue);
    expect(c.beaconCoordinator.beaconIncludeHr, isFalse);
    expect(c.beaconCoordinator.beaconIncludeSteps, isTrue);
    expect(c.healthCoordinator.beaconIncludeHr, isFalse);
    expect(c.healthCoordinator.beaconIncludeSteps, isTrue);
    expect(c.rfRelayAndIgateCoordinator.k10AutoFollow, isTrue);
    expect(c.rfRelayAndIgateCoordinator.k10AutoFeed, isFalse);
    t.dispose();
  });

  test('legacy-only keys are still persisted', () async {
    final store = FakeKeyValueStore();
    final t = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    t.container.mapSettings.setFilterFollow(false);
    t.container.uiSettingsRepository.setHeatLevel(2);
    t.container.mapSettings.setMapType('osm');
    await t.container.preferencesCoordinator.persistNow();
    expect(store.getBool('filterFollow'), isFalse);
    expect(store.getInt('heatLevel'), 2);
    expect(store.getString('mapType'), 'osm');
    t.dispose();
  });

  test('saved coordinator state reloads into shared owners', () async {
    final store = FakeKeyValueStore();
    final a = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    a.container.linkOrchestrator.applyAcnServerConfig(
      server: 'acn.example',
      port: 1234,
      passcode: 'p',
    );
    a.container.beaconCoordinator.setOnAirOn(true);
    a.container.beaconCoordinator.setNetworkSymbol('N');
    a.container.rfRelayAndIgateCoordinator.setK10AutoFollow(true);
    a.container.healthCoordinator.setBeaconIncludeHr(false);
    a.container.healthCoordinator.setBeaconIncludeSteps(true);
    await a.container.preferencesCoordinator.persistNow();
    a.dispose();

    final b = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final c = b.container;
    expect(c.linkOrchestrator.acnServer, 'acn.example');
    expect(c.linkOrchestrator.acnPort, 1234);
    expect(c.beaconCoordinator.onAirOn, isTrue);
    expect(c.beaconCoordinator.networkSymbol, 'N');
    expect(c.rfRelayAndIgateCoordinator.k10AutoFollow, isTrue);
    expect(c.healthCoordinator.beaconIncludeHr, isFalse);
    expect(c.healthCoordinator.beaconIncludeSteps, isTrue);
    expect(c.beaconCoordinator.beaconIncludeHr, isFalse);
    expect(c.beaconCoordinator.beaconIncludeSteps, isTrue);
    b.dispose();
  });

  test('气压开关默认关闭，旧版本偏好迁移只关闭一次', () async {
    final store = FakeKeyValueStore({
      'beaconIncludePressure': true,
      'prefsVersion': 1,
    });
    final a = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(a.container.beaconCoordinator.beaconIncludePressure, isFalse);
    a.container.beaconCoordinator.setBeaconIncludePressure(true);
    await a.container.preferencesCoordinator.persistNow();
    a.dispose();

    final b = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(b.container.beaconCoordinator.beaconIncludePressure, isTrue);
    b.dispose();
  });

  test('没有心率读数时位置信标不显示未附带心率', () async {
    final t = TestAppContainer(store: FakeKeyValueStore());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final c = t.container;
    expect(c.beaconCoordinator.beaconAttachedDetail, isEmpty);
    c.healthCoordinator.recordExternalHr(72);
    expect(c.beaconCoordinator.beaconAttachedDetail, contains('72'));
    t.dispose();
  });
}
