import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('指令解析', () {
    test('三个指令都认', () {
      expect(parseSsidCommand('!AL ACT'), SsidCmd.activate);
      expect(parseSsidCommand('!al bcn'), SsidCmd.beacon);
      expect(parseSsidCommand('  !AL STP  '), SsidCmd.stop);
    });

    test('后面跟一句说明也认', () {
      expect(parseSsidCommand('!AL STP 电量低'), SsidCmd.stop);
    });

    test('普通聊天不是指令', () {
      expect(parseSsidCommand('hello'), isNull);
      expect(parseSsidCommand('AL ACT'), isNull);
      expect(parseSsidCommand('!AL'), isNull);
      expect(parseSsidCommand('!AL XYZ'), isNull);
    });

    test('构造与解析对称', () {
      for (final c in SsidCmd.values) {
        expect(parseSsidCommand(ssidCmdText(c)), c);
      }
    });
  });

  group('执行边界', () {
    Future<AppContainer> ready() async {
      final st = TestAppContainer().container;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      st.identityRepository.myCall = 'BG7LZQ';
      st.identityRepository.setSsid('7');
      return st;
    }

    String line(String from, String to, String text) =>
        '$from>APRS::${to.padRight(9)}:$text{12';

    test('同呼号的另一个 SSID 可以停止上报', () async {
      final st = await ready();
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.injectRawPacket(line('BG7LZQ-9', 'BG7LZQ-7', '!AL STP'));
      expect(st.beaconCoordinator.beaconEnabled, isFalse);
      expect(st.messagingCoordinator.messages.length, 1);
    });

    test('外人发来的指令一律不执行', () async {
      final st = await ready();
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.injectRawPacket(line('BG5CCC-7', 'BG7LZQ-7', '!AL STP'));
      expect(st.beaconCoordinator.beaconEnabled, isTrue);
    });

    test('自己发出去的指令不会回灌执行', () async {
      final st = await ready();
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.injectRawPacket(line('BG7LZQ-7', 'BG7LZQ-9', '!AL STP'));
      expect(st.beaconCoordinator.beaconEnabled, isTrue);
    });
  });

  test('只在链路通时才算发得出去', () async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    st.identityRepository.myCall = 'BG7LZQ';
    st.identityRepository.setSsid('7');
    expect(st.messagingCoordinator.sendSsidCommand('BG7LZQ-9', SsidCmd.beacon), isFalse);
  });
}
