import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> connectedFresh({AcceptingTestTncLink? tnc}) async {
    final st = TestAppContainer(tncLink: tnc).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final source = tnc == null ? AppContainer.srcAprsIs : AppContainer.srcTnc;
    if (tnc != null) {
      tnc.config.rfBeacon = true;
      st.linkOrchestrator.enabledSources.add(source);
    }
    st.beaconCoordinator.beaconEnabled = true;
    st.linkOrchestrator.dataSource = source;
    st.locationRepository.myHasFix = true;
    st.locationRepository.myLat = 39.9075;
    st.locationRepository.myLng = 116.3972;
    st.locationRepository.debugSetFreshFix();
    st.linkOrchestrator.debugSetLinkUp(source, true);
    st.linkOrchestrator.debugSetLinkUp(source, true);
    st.gateRepository.debugGrantConsent();
    return st;
  }

  group('连接后手动确认才上报', () {
    test('全新连接：未确认前不能自动上报，报 needConfirm 这一档', () async {
      final st = await connectedFresh();

      expect(st.linkOrchestrator.connected, isTrue);
      expect(st.beaconCoordinator.beaconArmed, isFalse, reason: '连上后必须处于「待确认」，不能自动上报');
      expect(st.beaconCoordinator.canAutoBeacon, isFalse,
          reason: '未确认就能自动上报 —— 正是用户反对的「连上就自动上报」');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.needConfirm,
          reason: '不能发时必须报告原因（needConfirm），而不是继续倒计时');

      st.dispose();
    });

    test('点「开始上报」后：本次连接内放行自动上报', () async {
      final st = await connectedFresh();

      st.beaconCoordinator.beginReporting();

      expect(st.beaconCoordinator.beaconArmed, isTrue);
      expect(st.beaconCoordinator.canAutoBeacon, isTrue, reason: '确认之后自动上报要真的能进行');
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.needConfirm));

      st.dispose();
    });

    test('计划外断开又自愈：确认保留，不需要重新确认，直接续上报', () async {
      final st = await connectedFresh();
      st.beaconCoordinator.beginReporting();
      expect(st.beaconCoordinator.beaconArmed, isTrue);

      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);

      expect(st.beaconCoordinator.beaconArmed, isTrue,
          reason: '计划外掉线自愈不能抹掉用户已做的确认（用户要求：计划外断开可以直接重连）');
      expect(st.beaconCoordinator.canAutoBeacon, isTrue, reason: '自愈后要能接着上报，不再让用户点一遍');
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.needConfirm),
          reason: '反复跳回 needConfirm 就是用户报的「反复提示确认上报」');

      st.dispose();
    });

    test('用户主动断开再连：确认被复位，必须重新确认', () async {
      final st = await connectedFresh();
      st.beaconCoordinator.beginReporting();
      expect(st.beaconCoordinator.beaconArmed, isTrue);

      st.linkOrchestrator.plannedLinkChange(disconnecting: true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.plannedLinkChange(disconnecting: false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);

      expect(st.beaconCoordinator.beaconArmed, isFalse, reason: '新连接不能继承上一次的确认');
      expect(st.beaconCoordinator.canAutoBeacon, isFalse);
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.needConfirm);

      st.dispose();
    });

    test('重开 App：确认不持久化，仍是未确认', () async {
      final st = TestAppContainer().container;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(st.beaconCoordinator.beaconArmed, isFalse,
          reason: '确认一旦持久化，就等于「确认一次、以后永远自动」');

      st.dispose();
    });

    test('自动上报没开时：「开始上报」只发一次，不打开自动上报', () async {
      final tnc = AcceptingTestTncLink();
      final st = await connectedFresh(tnc: tnc);
      st.beaconCoordinator.beaconEnabled = false;
      final before = st.beaconCoordinator.beaconsSent;

      st.beaconCoordinator.beginReporting();

      expect(st.beaconCoordinator.beaconEnabled, isFalse,
          reason: '用户要求：待确认上报点一下只发报一次，不能顺手把自动上报打开');
      expect(st.beaconCoordinator.beaconArmed, isFalse, reason: '没进自动流程，就不该留下「已放行」的确认');
      expect(st.beaconCoordinator.beaconsSent, before + 1, reason: '这一下要真的发出去一次');
      expect(tnc.sent, hasLength(1));
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.off);

      st.dispose();
    });

    test('手动「立即上报」不受连接闸影响：但按钮门槛是同一条 myPositionReportable',
        () async {
      final tnc = AcceptingTestTncLink();
      final st = await connectedFresh(tnc: tnc);
      expect(st.beaconCoordinator.beaconArmed, isFalse);

      expect(st.locationRepository.myPositionReportable, isTrue);
      final before = st.beaconCoordinator.beaconsSent;
      st.beaconCoordinator.sendBeacon();
      expect(st.beaconCoordinator.beaconsSent, before + 1,
          reason: '手动上报是用户显式动作，不该被连接确认闸挡住');
      expect(tnc.sent, hasLength(1));

      st.dispose();
    });
  });
}
