import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> ready() async {
    final harness = TestAppContainer();
    final st = harness.container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    addTearDown(harness.dispose);
    st.identityRepository.myCall = 'BG7LZQ';
    st.identityRepository.setSsid('7');
    return st;
  }

  String line(String to, String text) =>
      'BG5CCC-7>APRS::${to.padRight(9)}:$text{12';

  test('发给本机 ID 的消息照旧收下', () async {
    final st = await ready();
    st.linkOrchestrator.injectRawPacket(line('BG7LZQ-7', 'hello'));
    expect(st.messagingCoordinator.messages.length, 1);
    expect(st.messagingCoordinator.messages.first.text, 'hello');
    expect(st.messagingCoordinator.messages.first.to.toUpperCase(), 'BG7LZQ-7');
  });

  test('发给同一呼号另一个 SSID 的消息也收下', () async {
    final st = await ready();
    st.linkOrchestrator.injectRawPacket(line('BG7LZQ-9', 'to the other device'));
    expect(st.messagingCoordinator.messages.length, 1);
    expect(st.messagingCoordinator.messages.first.text, 'to the other device');
    expect(st.messagingCoordinator.messages.first.to.toUpperCase(), 'BG7LZQ-9');
  });

  test('关掉「其他 SSID 的消息也收」后，只收发给本机 ID 的', () async {
    final st = await ready();
    expect(st.messagingCoordinator.acceptOtherSsidMsgs, isTrue);
    st.messagingCoordinator.setAcceptOtherSsidMsgs(false);
    st.linkOrchestrator.injectRawPacket(line('BG7LZQ-9', 'to the other device'));
    expect(st.messagingCoordinator.messages, isEmpty);
    st.linkOrchestrator.injectRawPacket(line('BG7LZQ-7', 'to me'));
    expect(st.messagingCoordinator.messages.length, 1);
    st.messagingCoordinator.setAcceptOtherSsidMsgs(true);
    st.linkOrchestrator.injectRawPacket(line('BG7LZQ-9', 'again to the other device'));
    expect(st.messagingCoordinator.messages.length, 2);
  });

  test('发给别人呼号的消息仍然丢掉', () async {
    final st = await ready();
    st.linkOrchestrator.injectRawPacket(line('BG5XYZ-3', 'not for me'));
    expect(st.messagingCoordinator.messages, isEmpty);
  });

  test('发送身份默认是本机 ID，可以临时换成另一个 SSID', () async {
    final st = await ready();
    expect(st.messagingCoordinator.msgSendCall, 'BG7LZQ-7');
    st.messagingCoordinator.setMsgSendAs('bg7lzq-9');
    expect(st.messagingCoordinator.msgSendCall, 'BG7LZQ-9');
    st.messagingCoordinator.setMsgSendAs(null);
    expect(st.messagingCoordinator.msgSendCall, 'BG7LZQ-7');
    st.messagingCoordinator.setMsgSendAs('  ');
    expect(st.messagingCoordinator.msgSendCall, 'BG7LZQ-7');
  });
}
