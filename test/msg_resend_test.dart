import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  AppContainer online() => TestAppContainer().container
    ..identityRepository.myCall = 'BG7LZQ'
    ..identityRepository.mySsid = '7'
    ..linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true)
    ..linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);

  AprsMsg firstSent(AppContainer st) =>
      st.messagingCoordinator.messages.firstWhere((m) => m.sent && m.groupId == null);

  group('消息重发', () {
    test('默认开：间隔 30 秒、最多 2 次；非法值回到默认', () {
      final st = online();
      expect(st.messagingCoordinator.msgResend, isTrue);
      expect(st.messagingCoordinator.msgResendGapSec, 30);
      expect(st.messagingCoordinator.msgResendTimes, 2);

      st.messagingCoordinator.setMsgResendGap(7);
      expect(st.messagingCoordinator.msgResendGapSec, 30, reason: '认不出的间隔要回默认，不能存进去');
      st.messagingCoordinator.setMsgResendGap(60);
      expect(st.messagingCoordinator.msgResendGapSec, 60);

      st.messagingCoordinator.setMsgResendTimes(9);
      expect(st.messagingCoordinator.msgResendTimes, 2);
      st.messagingCoordinator.setMsgResendTimes(3);
      expect(st.messagingCoordinator.msgResendTimes, 3);
      st.dispose();
    });

    test('发出后排队；到点用同一个编号重发，并把次数记在消息上', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.sendMessage('BG0TST-9', '到山顶了');

      final m = firstSent(st);
      final id = m.id!;
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull, reason: '私聊发出后应当排上重发');

      st.messagingCoordinator.tickMsgResend(DateTime.now());
      expect(st.messagingCoordinator.msgResendOf(id)!.tries, 0);

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      expect(st.messagingCoordinator.msgResendOf(id)!.tries, 1);
      expect(m.tries, 1, reason: '重发次数要写在消息上，气泡才能显示');

      final sentRaw =
          st.stationCoordinator.packets.firstWhere((p) => p.raw.contains('{$id')).raw;
      expect(st.messagingCoordinator.msgResendOf(id)!.raw, sentRaw,
          reason: '重发必须用原编号与原内容，否则对方会当成新消息');
      st.dispose();
    });

    test('次数用完就停：从等待表里摘掉，消息上留着已重发的次数', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.setMsgResendTimes(1);
      st.messagingCoordinator.sendMessage('BG0TST-9', '一句话');
      final m = firstSent(st);
      final id = m.id!;

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      expect(m.tries, 1);
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull);

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 40)));
      expect(m.tries, 1, reason: '超过设定的次数后不能再发');
      expect(st.messagingCoordinator.msgResendOf(id), isNull);
      st.dispose();
    });

    test('收到回执立刻取消重发，之后也不再发', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.sendMessage('BG0TST-9', '收到请回');
      final m = firstSent(st);
      final id = m.id!;

      st.wiring.debugFeedLine('BG0TST-9>APRS::BG7LZQ-7 :ack$id');
      expect(m.acked, isTrue);
      expect(st.messagingCoordinator.msgResendOf(id), isNull, reason: '回执到了就不该再排队');

      final before = st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length;
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 60)));
      final after = st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length;
      expect(after, before, reason: '回执之后一次都不该再发');
      expect(m.tries, 0);
      st.dispose();
    });

    test('链路断开期间不计次、不重发', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.sendMessage('BG0TST-9', '断线时别发');
      final m = firstSent(st);
      final id = m.id!;
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      expect(m.tries, 0, reason: '链路没连上，这一轮不算重发');
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull, reason: '任务留着，链路回来再试');

      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 20)));
      expect(m.tries, 1);
      st.dispose();
    });

    test('关掉开关时，手上排着的也一起取消', () {
      final st = online();
      st.messagingCoordinator.sendMessage('BG0TST-9', '关了就停');
      final id = firstSent(st).id!;
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull);

      st.messagingCoordinator.setMsgResend(false);
      expect(st.messagingCoordinator.msgResend, isFalse);
      expect(st.messagingCoordinator.msgResendOf(id), isNull);
      st.dispose();
    });

    test('关掉开关后新发的消息不再排队', () {
      final st = online();
      st.messagingCoordinator.setMsgResend(false);
      st.messagingCoordinator.sendMessage('BG0TST-9', '不开重发');
      final m = firstSent(st);
      expect(m.id, isNotNull);
      expect(st.messagingCoordinator.msgResendOf(m.id), isNull);
      st.dispose();
    });

    test('次数用完仍没回执：点一下能重新发一轮（编号不变）', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.setMsgResendTimes(1);
      st.messagingCoordinator.sendMessage('BG0TST-9', '再试一次');
      final m = firstSent(st);
      final id = m.id!;

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 40)));
      expect(m.tries, 1);
      expect(st.messagingCoordinator.msgResendGaveUp(m), isTrue, reason: '发完一轮没回执，气泡上要能点');

      final before =
          st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length;
      expect(st.messagingCoordinator.resendMessage(m), isTrue);
      expect(m.tries, 0, reason: '手动重发开新的一轮，不是接着旧的次数往上加');
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull);
      expect(st.messagingCoordinator.msgResendGaveUp(m), isFalse);
      final again = st.messagingCoordinator.msgResendOf(id)!.raw;
      expect(again.contains('{$id'), isTrue);
      expect(st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length,
          greaterThanOrEqualTo(before));
      st.dispose();
    });

    test('链路没连上时点它不会假装发出了（返回 false，界面提示一声）', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.setMsgResendTimes(1);
      st.messagingCoordinator.sendMessage('BG0TST-9', '断线时的点击');
      final m = firstSent(st);
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 40)));
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      expect(st.messagingCoordinator.resendMessage(m), isFalse);
      expect(st.messagingCoordinator.msgResendOf(m.id), isNull);
      st.dispose();
    });

    test('倒计时里点一下这条：取消这一轮，到点也不再发', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.setMsgResendTimes(2);
      st.messagingCoordinator.sendMessage('BG0TST-9', '先别发了');
      final m = firstSent(st);
      final id = m.id!;
      expect(st.messagingCoordinator.msgResendCounting(m), isTrue);

      final before = st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length;
      expect(st.messagingCoordinator.cancelMsgResend(m), isTrue);
      expect(st.messagingCoordinator.msgResendOf(id), isNull, reason: '取消了就不该再排队');
      expect(st.messagingCoordinator.msgResendCounting(m), isFalse);
      expect(st.messagingCoordinator.msgResendCancelled(m), isTrue,
          reason: '气泡底下要能写一句「已取消重发」');
      expect(m.tries, 0, reason: '取消只摘掉还没走完的一轮，不动历史次数');

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 60)));
      expect(st.stationCoordinator.packets.where((p) => p.raw.contains('{$id')).length, before,
          reason: '取消之后一包都不该再发');
      expect(m.tries, 0);
      st.dispose();
    });

    test('重发过一次再取消：次数留着，点一下开新的一轮（编号不变）', () {
      final st = online();
      st.messagingCoordinator.setMsgResendGap(15);
      st.messagingCoordinator.sendMessage('BG0TST-9', '再试最后一回');
      final m = firstSent(st);
      final id = m.id!;

      st.messagingCoordinator.tickMsgResend(DateTime.now().add(const Duration(seconds: 16)));
      expect(m.tries, 1);
      expect(st.messagingCoordinator.cancelMsgResend(m), isTrue);
      expect(st.messagingCoordinator.msgResendCancelled(m), isTrue);
      expect(m.tries, 1, reason: '取消不改「已重发几次」这笔历史');

      expect(st.messagingCoordinator.resendMessage(m), isTrue);
      expect(m.tries, 0, reason: '再点一下是开新的一轮');
      expect(st.messagingCoordinator.msgResendOf(id), isNotNull);
      expect(st.messagingCoordinator.msgResendCancelled(m), isFalse,
          reason: '重新排上之后那句「已取消」要收走');
      expect(st.messagingCoordinator.msgResendOf(id)!.raw.contains('{$id'), isTrue);
      st.dispose();
    });

    test('取消之后收到回执：不再显示「已取消」，也不再重发', () {
      final st = online();
      st.messagingCoordinator.sendMessage('BG0TST-9', '取消了也算到了');
      final m = firstSent(st);
      final id = m.id!;
      st.messagingCoordinator.cancelMsgResend(m);
      st.wiring.debugFeedLine('BG0TST-9>APRS::BG7LZQ-7 :ack$id');
      expect(m.acked, isTrue);
      expect(st.messagingCoordinator.msgResendCancelled(m), isFalse,
          reason: '回执到了就只说回执，别提取消');
      st.dispose();
    });

    test('关掉重发开关时，取消的那句说明也一并收走', () {
      final st = online();
      st.messagingCoordinator.sendMessage('BG0TST-9', '整项关掉');
      final m = firstSent(st);
      st.messagingCoordinator.cancelMsgResend(m);
      expect(st.messagingCoordinator.msgResendCancelled(m), isTrue);
      st.messagingCoordinator.setMsgResend(false);
      expect(st.messagingCoordinator.msgResendCancelled(m), isFalse);
      st.dispose();
    });
  });
}
