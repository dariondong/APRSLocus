import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppContainer> armed() async {
    SharedPreferences.setMockInitialValues({});
    final tnc = AcceptingTestTncLink()..config.rfBeacon = true;
    final st = TestAppContainer(tncLink: tnc).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    st.beaconCoordinator.beaconEnabled = true;
    st.linkOrchestrator.enabledSources.add(AppContainer.srcTnc);
    st.linkOrchestrator.dataSource = AppContainer.srcTnc;
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
    st.linkOrchestrator.connected = true;
    st.beaconCoordinator.beaconArmed = true;
    st.locationRepository.myHasFix = true;
    st.locationRepository.myLat = 39.9075;
    st.locationRepository.myLng = 116.3972;
    st.locationRepository.debugSetFreshFix();
    st.gateRepository.debugGrantConsent();
    return st;
  }

  group('强制接受网络定位自动上报', () {
    test('默认关：粗定位不自动上报，并报告「粗定位」这一档', () async {
      final st = await armed();
      st.locationRepository.myFixCoarse = true;

      expect(st.beaconCoordinator.beaconForceCoarse, isFalse, reason: '默认必须是关的（v1.6.163 的约定）');
      expect(st.beaconCoordinator.canAutoBeacon, isFalse,
          reason: '粗点默认绝不能自动发出去 —— 这是 v1.6.163 按用户反馈立的规矩');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.coarseFix,
          reason: '不能发时必须报告原因，而不是继续倒计时');

      st.dispose();
    });

    test('打开后：粗定位也自动上报', () async {
      final st = await armed();
      st.locationRepository.myFixCoarse = true;
      st.beaconCoordinator.setBeaconForceCoarse(true);

      expect(st.beaconCoordinator.beaconForceCoarse, isTrue);
      expect(st.beaconCoordinator.canAutoBeacon, isTrue,
          reason: '打开后粗点要真的能自动发 —— 否则这个开关等于没做');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.coarseForced,
          reason: '必须与 counting 分开（见文件头第 3 条），否则界面上看不出'
              '「正在发一个偏几百米的坐标」');

      st.dispose();
    });

    test('开关只影响自动上报：手动「立即上报」与它无关', () async {
      final st = await armed();
      st.locationRepository.myHasFix = true;
      st.locationRepository.myLat = 39.9075;
      st.locationRepository.myLng = 116.3972;
      st.locationRepository.myFixCoarse = true;

      expect(st.beaconCoordinator.canAutoBeacon, isFalse, reason: '开关关着时粗点不自动发');
      st.beaconCoordinator.sendBeacon();

      expect(st.beaconCoordinator.beaconsSent, greaterThan(0),
          reason: '手动上报是显式动作，不该被「粗定位不自动上报」这条规矩拦下');
      expect(st.stationCoordinator.packets, isNotEmpty, reason: '手动那一发必须真的进了数据包列表');

      st.dispose();
    });

    test('GPS 回来（不再是粗定位）后，两档都回到正常倒计时', () async {
      final st = await armed();
      st.locationRepository.myFixCoarse = true;
      st.beaconCoordinator.setBeaconForceCoarse(true);
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.coarseForced);

      st.locationRepository.myFixCoarse = false;
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.coarseForced));
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.coarseFix));
      expect(st.beaconCoordinator.canAutoBeacon, isTrue);

      st.dispose();
    });

    test('关掉开关后立刻回到「粗定位不自动上报」', () async {
      final st = await armed();
      st.locationRepository.myFixCoarse = true;
      st.beaconCoordinator.setBeaconForceCoarse(true);
      expect(st.beaconCoordinator.canAutoBeacon, isTrue);

      st.beaconCoordinator.setBeaconForceCoarse(false);
      expect(st.beaconCoordinator.canAutoBeacon, isFalse, reason: '关掉必须立刻生效（不能等到重连/重启）');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.coarseFix);

      st.dispose();
    });
  });

  group('上报闸（本轮的定位才算数）', () {
    test('只有上次保存的位置：可显示但不可上报', () async {
      final st = await armed();
      st.locationRepository.myHasFix = true;
      st.locationRepository.myLat = 22.5;
      st.locationRepository.myLng = 114.0;
      st.locationRepository.debugSetSavedPosPending();

      expect(st.locationRepository.myPositionReportable, isFalse,
          reason: '只有保存的位置，不算「本轮定位」');
      expect(st.beaconCoordinator.canAutoBeacon, isFalse, reason: '没重新定位前不许自动上报');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.waitingFix,
          reason: '不能显示一个照走的倒计时（到点也不会发）');

      final before = st.stationCoordinator.packets.length;
      st.beaconCoordinator.sendBeacon();
      expect(st.stationCoordinator.packets.length, before,
          reason: '手动「立即上报」也必须被挡回 —— 发出去的是一个错位置');

      st.dispose();
    });

    test('本轮重新定位后：闸打开，手动上报能出去', () async {
      final st = await armed();
      st.locationRepository.myHasFix = true;
      st.locationRepository.myLat = 22.5;
      st.locationRepository.myLng = 114.0;
      st.locationRepository.debugSetSavedPosPending();
      expect(st.locationRepository.myPositionReportable, isFalse);

      st.locationRepository.debugSetFreshFix();

      expect(st.locationRepository.myPositionReportable, isTrue);
      expect(st.beaconCoordinator.canAutoBeacon, isTrue);
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.waitingFix));
      st.beaconCoordinator.sendBeacon();
      expect(st.stationCoordinator.packets, isNotEmpty, reason: '重新定位后手动上报要能出去');

      st.dispose();
    });
  });
}
