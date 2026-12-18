
import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/terms_version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aprslocus/model/consent.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppContainer> fresh() async {
    SharedPreferences.setMockInitialValues({});
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  group('默认与需要的范围', () {
    test('默认没有同意：APRS-IS 链路在用时需要「信标上传」这一项', () async {
      final st = await fresh();

      expect(st.linkOrchestrator.aprsIsOn, isTrue, reason: '默认来源就是 APRS-IS');
      expect(st.linkOrchestrator.beaconConsentScopes, {ConsentScope.internet});
      expect(st.gateRepository.consentSatisfied, isFalse);
      expect(st.beaconCoordinator.canAutoBeacon, isFalse,
          reason: '没签单独同意就绝不能自动把位置发出去');
      expect(st.gateRepository.consent.events, isEmpty);
    });

    test('只开射频来源时，需要的是「射频发射」那一项', () async {
      final st = await fresh();
      st.linkOrchestrator.enabledSources
        ..clear()
        ..add(AppContainer.srcTnc);

      expect(st.linkOrchestrator.beaconConsentScopes, {ConsentScope.rf});
    });

    test('两条链路都在用时，两项都要', () async {
      final st = await fresh();
      st.linkOrchestrator.enabledSources.add(AppContainer.srcTnc);

      expect(st.linkOrchestrator.beaconConsentScopes,
          {ConsentScope.internet, ConsentScope.rf});
      st.gateRepository.debugGrantConsent({ConsentScope.internet});
      expect(st.gateRepository.consentSatisfied, isFalse, reason: '只签一项不够');
      st.gateRepository.debugGrantConsent({ConsentScope.rf});
      expect(st.gateRepository.consentSatisfied, isTrue);
    });
  });

  group('开启前要签，签完接着开', () {
    test('拨开自动上报：先挂起同意书，开关不动', () async {
      final st = await fresh();
      st.beaconCoordinator.beaconEnabled = false;

      st.beaconCoordinator.setBeaconEnabled(true);

      expect(st.gateRepository.pendingConsent, {ConsentScope.internet},
          reason: '外壳据此整页显示同意书');
      expect(st.beaconCoordinator.beaconEnabled, isFalse, reason: '没签之前开关不能真的打开');
      expect(st.gateRepository.hasConsent(ConsentScope.internet), isFalse);
    });

    test('勾选并确认后：同意落库，并且把开关真的打开', () async {
      final st = await fresh();
      st.beaconCoordinator.beaconEnabled = false;
      st.beaconCoordinator.setBeaconEnabled(true);

      await st.gateRepository.acceptConsent({ConsentScope.internet});

      expect(st.gateRepository.pendingConsent, isEmpty);
      expect(st.gateRepository.hasConsent(ConsentScope.internet), isTrue);
      expect(st.beaconCoordinator.beaconEnabled, isTrue, reason: '签完要接着把用户点的那个开关打开');
      final ev = st.gateRepository.consent.events.single;
      expect(ev.scope, ConsentScope.internet);
      expect(ev.granted, isTrue);
      expect(ev.version, kTermsVersion, reason: '日志要记下告知文本的版本');
    });

    test('用户故意只勾了别的项：不替他打开对应功能', () async {
      final st = await fresh();
      st.beaconCoordinator.beaconEnabled = false;
      st.beaconCoordinator.setBeaconEnabled(true);

      await st.gateRepository.acceptConsent({ConsentScope.rf});

      expect(st.gateRepository.hasConsent(ConsentScope.rf), isTrue);
      expect(st.gateRepository.hasConsent(ConsentScope.internet), isFalse);
      expect(st.beaconCoordinator.beaconEnabled, isFalse,
          reason: '没签的那一项对应的功能不能因为「点了同意」就打开');
      expect(st.gateRepository.consentSatisfied, isFalse);
    });

    test('选择「暂不开启」：什么都不记，也不改变开关', () async {
      final st = await fresh();
      st.beaconCoordinator.beaconEnabled = false;
      st.beaconCoordinator.setBeaconEnabled(true);

      st.gateRepository.declineConsent();

      expect(st.gateRepository.pendingConsent, isEmpty);
      expect(st.gateRepository.hasConsent(ConsentScope.internet), isFalse);
      expect(st.gateRepository.consent.events, isEmpty);
      expect(st.beaconCoordinator.beaconEnabled, isFalse);
    });
  });

  group('撤回：授权与撤回同层，撤回即停', () {
    test('撤回后立刻不满足条件，日志里留下一条撤回', () async {
      final st = await fresh();
      st.gateRepository.debugGrantConsent();
      expect(st.gateRepository.consentSatisfied, isTrue);

      await st.gateRepository.revokeConsent(ConsentScope.internet);

      expect(st.gateRepository.hasConsent(ConsentScope.internet), isFalse);
      expect(st.gateRepository.consentSatisfied, isFalse);
      expect(st.beaconCoordinator.canAutoBeacon, isFalse, reason: '撤回后不许再自动发新的数据');
      final ev = st.gateRepository.consent.events.single;
      expect(ev.granted, isFalse, reason: '撤回也要记一条（什么时候撤的同样是事实）');
      expect(ev.version, kTermsVersion);
    });

    test('撤回后手动上报也发不出去', () async {
      final st = await fresh();
      st.locationRepository.myHasFix = true;
      st.locationRepository.myLat = 39.9075;
      st.locationRepository.myLng = 116.3972;
      st.locationRepository.debugSetFreshFix();
      st.beaconCoordinator.beaconEnabled = true;

      st.beaconCoordinator.sendBeacon();
      expect(st.stationCoordinator.packets, isEmpty);
      expect(st.gateRepository.pendingConsent, {ConsentScope.internet},
          reason: '手动上报撞上闸门时要顺势把同意书摆出来');

      await st.gateRepository.acceptConsent({ConsentScope.internet});
      st.beaconCoordinator.sendBeacon();
      expect(st.stationCoordinator.packets, isNotEmpty, reason: '签过之后手动上报要照常发');
    });
  });

  group('日志', () {
    test('重复同意不重复记；清日志不等于撤回', () async {
      final st = await fresh();
      await st.gateRepository.acceptConsent({ConsentScope.internet});
      await st.gateRepository.acceptConsent({ConsentScope.internet});

      expect(st.gateRepository.consent.events.length, 1, reason: '状态没变就不该再记一条');

      await st.gateRepository.clearConsentLog();

      expect(st.gateRepository.consent.events, isEmpty);
      expect(st.gateRepository.hasConsent(ConsentScope.internet), isTrue,
          reason: '协议 5.4：清日志只清日志，已经作出的同意不受影响');
    });
  });
}
