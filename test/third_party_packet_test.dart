import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppContainer> fresh() async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  group('第三方包（DTI `}`）', () {
    test('内层是消息 → 类型是「消息」，不再是默认的「位置」', () async {
      final st = await fresh();
      const line =
          'LX0WX-13>APMI06,TCPIP,LX0WX-13*:'
          '}BG7LZQ-2>APALOC,TCPIP,LX0WX-13*::LX6FB-15 :I received it.{5224';
      st.linkOrchestrator.injectRawPacket(line);

      final p = st.stationCoordinator.packets.first;
      expect(p.type, 'message', reason: '内层是消息包，不该落到默认的「位置」');
      expect(p.src, 'BG7LZQ-2', reason: '详情里的发信台必须是内层台，不是转递它的那一跳');
      expect(p.info, contains('[转递 LX0WX-13]'), reason: '要能看出这条是绕了一手来的');
      expect(p.raw, line);

      st.dispose();
    });

    test('内层消息发给本机 → 进消息列表（这就是用户要的「识别成消息」）', () async {
      final st = await fresh();
      st.linkOrchestrator.injectRawPacket(
        'LX0WX-13>APMI06,TCPIP,LX0WX-13*:'
        '}BG7LZQ-2>APALOC,TCPIP,LX0WX-13*::BV2AAA   :I received it.{5224',
      );

      expect(st.stationCoordinator.packets.first.type, 'message');
      expect(st.messagingCoordinator.messages, isNotEmpty, reason: '收件人是本机（默认呼号 BV2AAA），必须进消息列表');
      expect(st.messagingCoordinator.messages.first.text, 'I received it.');
      expect(st.messagingCoordinator.messages.first.from, 'BG7LZQ-2', reason: '会话另一头是内层发信台');

      st.dispose();
    });

    test('内层是位置包 → 内层台站上台站列表（以前一个点都上不去）', () async {
      final st = await fresh();
      st.linkOrchestrator.injectRawPacket(
        'LX0WX-13>APMI06,TCPIP,LX0WX-13*:'
        '}DM0AAA>APALOC,TCPIP*:!5001.60N/00838.40E>test',
      );

      final idx = st.stationCoordinator.stations.indexWhere((s) => s.call == 'DM0AAA');
      expect(idx, isNonNegative, reason: '内层位置包要落到它自己的台站上');
      expect(st.stationCoordinator.stations[idx].lat, closeTo(50.0267, 0.0005));
      expect(st.stationCoordinator.stations[idx].lng, closeTo(8.6400, 0.0005));
      expect(st.stationCoordinator.stations.any((s) => s.call == 'LX0WX-13'), isFalse);

      st.dispose();
    });

    test('内层不是 TNC2（缺 : 或 >）→ 原样保留，不吞包、不抛异常', () async {
      final st = await fresh();
      st.linkOrchestrator.injectRawPacket('LX0WX-13>APRS,TCPIP*:}garbage>X');

      expect(st.stationCoordinator.packets, hasLength(1), reason: '畸形报文也要如实展示，不能凭空丢掉');
      final p = st.stationCoordinator.packets.first;
      expect(p.info, contains('}garbage>X'), reason: '解不了就显示原文');
      expect(p.type, 'position');

      st.dispose();
    });

    test('套娃两层也能解到最内层，且层数有限不会失控', () async {
      final st = await fresh();
      st.linkOrchestrator.injectRawPacket(
        'REL0Y>APRS:}MID0Y>APRS:}SRC0Y>APALOC::BV2AAA   :nested{4321',
      );

      expect(st.stationCoordinator.packets.first.src, 'SRC0Y');
      expect(st.stationCoordinator.packets.first.type, 'message');
      expect(st.messagingCoordinator.messages.first.text, 'nested');

      st.dispose();
    });
  });

  group('对象报告（DTI `;`）', () {
    test('分类成「对象」—— 否则数据包页的「对象」筛选永远筛不出东西', () async {
      final st = await fresh();
      st.linkOrchestrator.injectRawPacket(
        'LX0WX-13>APRS,TCPIP*:;145.5875D*131532z4939.25N/00625.28Er145.587MHz',
      );

      expect(st.stationCoordinator.packets.first.type, 'object');

      st.dispose();
    });
  });
}
