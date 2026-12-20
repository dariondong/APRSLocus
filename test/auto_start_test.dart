import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppContainer> fresh() async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    st.gateRepository.oobeDone = true;
    return st;
  }

  group('打开软件时的三档', () {
    test('默认是 0：开启动时什么都不做', () async {
      final st = await fresh();
      expect(st.beaconCoordinator.autoStartMode, 0);

      final before = st.beaconCoordinator.beaconsSent;
      await st.beaconCoordinator.autoStartOnLaunch();

      expect(st.beaconCoordinator.beaconArmed, isFalse, reason: '默认档不能放行上报');
      expect(st.beaconCoordinator.beaconsSent, before, reason: '默认档不能发位置');
      expect(st.linkOrchestrator.connectNoServerSeq, 0, reason: '默认档连服务器都不该碰');

      st.dispose();
    });

    test('非法值夹回 0..2', () async {
      final st = await fresh();
      st.beaconCoordinator.setAutoStartMode(9);
      expect(st.beaconCoordinator.autoStartMode, 2);
      st.beaconCoordinator.setAutoStartMode(-3);
      expect(st.beaconCoordinator.autoStartMode, 0);

      st.dispose();
    });

    test('1（自动连接）：只连服务器，不放行上报', () async {
      final st = await fresh();
      st.gateRepository.dataNoticeAccepted = true;
      st.beaconCoordinator.setAutoStartMode(1);
      final before = st.beaconCoordinator.beaconsSent;

      await st.beaconCoordinator.autoStartOnLaunch();

      expect(st.linkOrchestrator.connectNoServerSeq, 1, reason: '这一档要真的去连接服务器');
      expect(st.beaconCoordinator.beaconArmed, isFalse, reason: '自动连接不等于自动上报');
      expect(st.beaconCoordinator.beaconsSent, before, reason: '这一档不能发位置');
      expect(st.linkOrchestrator.connecting, isFalse);

      st.dispose();
    });

    test('2（自动上报）：连过之后直接进入上报流程', () async {
      final st = await fresh();
      st.gateRepository.debugGrantConsent();
      st.beaconCoordinator.setAutoStartMode(2);

      await st.beaconCoordinator.autoStartOnLaunch();

      expect(st.beaconCoordinator.beaconArmed, isTrue, reason: '这一档要放行本次连接的自动上报');
      expect(st.beaconCoordinator.beaconEnabled, isTrue, reason: '自动上报总开关要跟着打开');
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.needConfirm));

      st.dispose();
    });

    test('2 也过单独同意：没签就不打开上报', () async {
      final st = await fresh();
      st.beaconCoordinator.setAutoStartMode(2);
      st.beaconCoordinator.beaconEnabled = false;

      st.beaconCoordinator.startReportingAuto();

      expect(st.gateRepository.pendingConsent, isNotEmpty, reason: '要先让用户签同意书');
      expect(st.beaconCoordinator.beaconEnabled, isFalse, reason: '没签就不替他把上报打开');
      expect(st.beaconCoordinator.beaconArmed, isFalse);

      st.dispose();
    });
  });
}
