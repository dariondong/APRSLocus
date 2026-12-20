import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/domain/messaging/messaging_coordinator.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';

void main() {
  AprsMsg priv(String from, {String me = 'BG7LZQ', DateTime? at}) => AprsMsg(
        from,
        me,
        'hello',
        at ?? DateTime.now(),
        sent: false,
      );

  AprsMsg groupMsg(String from, String groupId, {String me = 'BG7LZQ',
      DateTime? at}) => AprsMsg(
        from,
        groupId,
        'hi group',
        at ?? DateTime.now(),
        sent: false,
        groupId: groupId,
      );

  group('呼号归一化', () {
    test('大小写不同视为同一会话（APRS 呼号大小写不敏感）', () {
      expect(MessagingCoordinator.normCall('bg7lzq'), 'BG7LZQ');
      expect(MessagingCoordinator.normCall('  Bg7LzQ-9 '), 'BG7LZQ-9');
      expect(MessagingCoordinator.normCall('bg7lzq'), MessagingCoordinator.normCall('BG7LZQ'));
    });

    test('会话键：私聊按呼号（归一化）、群聊按 groupId', () {
      expect(MessagingCoordinator.convKeyOfMsg(priv('bg7lzq')), 'c:BG7LZQ');
      expect(MessagingCoordinator.convKeyOfMsg(groupMsg('JA1XYZ', 'grp_1')), 'g:grp_1');
    });
  });

  group('已读标记必须让未读数下降（bug ①）', () {
    test('标记群聊已读后，未读数应减少', () {
      final st = TestAppContainer().container;
      final t = DateTime.now().subtract(const Duration(seconds: 5));
      st.messagingCoordinator.messages
        ..clear()
        ..add(groupMsg('JA1XYZ', 'grp_1', at: t))
        ..add(groupMsg('JA1XYZ', 'grp_1', at: t.add(const Duration(seconds: 1))));

      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 2, reason: '两条群消息都应计为未读');

      st.messagingCoordinator.markGroupRead('grp_1');
      expect(st.messagingCoordinator.unreadMessages, 0, reason: '标记群已读后应立即清零');
    });

    test('标记私聊已读后，未读数应减少', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 1);

      st.messagingCoordinator.markConversationRead('JA1XYZ');
      expect(st.messagingCoordinator.unreadMessages, 0);
    });
  });

  group('群消息也要计入未读（bug ②）', () {
    test('收到群消息后未读数应包含它', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(groupMsg('JA1XYZ', 'grp_1'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 1);
    });

    test('群聊与私聊未读同时计入', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ'))
        ..add(groupMsg('BD3QID', 'grp_1'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 2);
    });
  });

  group('正在查看的会话不计未读（bug ③）', () {
    test('把会话设为「正在查看」后，它的消息不计未读', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 1);

      st.messagingCoordinator.setActiveConversation(call: 'JA1XYZ');
      expect(st.messagingCoordinator.unreadMessages, 0, reason: '正看着的会话不该有红点');

      st.messagingCoordinator.setActiveConversation();
      expect(st.messagingCoordinator.unreadMessages, 1);
    });

    test('群聊同理', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(groupMsg('JA1XYZ', 'grp_1'));
      st.messagingCoordinator.setActiveConversation(groupId: 'grp_1');
      expect(st.messagingCoordinator.unreadMessages, 0);
      st.messagingCoordinator.setActiveConversation();
      expect(st.messagingCoordinator.unreadMessages, 1);
    });

    test('正在查看 A 会话时，B 会话的消息仍然计未读', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ'))
        ..add(priv('BD3QID'));
      st.messagingCoordinator.setActiveConversation(call: 'JA1XYZ');
      expect(st.messagingCoordinator.unreadMessages, 1, reason: '只应跳过当前会话');
    });
  });

  group('大小写不同不应导致红点不消（bug ④）', () {
    test('同一台站以不同大小写发来的消息，标记一次已读应全部消掉', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('ja1xyz'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 1);

      st.messagingCoordinator.markConversationRead('JA1XYZ');
      expect(st.messagingCoordinator.unreadMessages, 0,
          reason: '大小写不同不应视为另一个会话（否则红点永不消除）');

      final st2 = TestAppContainer().container;
      st2.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ'));
      st2.messagingCoordinator.markConversationRead('ja1xyz');
      expect(st2.messagingCoordinator.unreadMessages, 0, reason: '反方向同样要匹配');
    });

    test('conversationUnread 也按归一化匹配', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('ja1xyz'));
      expect(st.messagingCoordinator.conversationUnread('JA1XYZ'), 1);
      expect(st.messagingCoordinator.conversationUnread('ja1xyz'), 1);
    });

    test('群消息不会被误算进同名的私聊会话', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(groupMsg('JA1XYZ', 'grp_1'));
      expect(st.messagingCoordinator.conversationUnread('JA1XYZ'), 0);
    });
  });

  group('自己发的消息不计未读', () {
    test('sent 的消息始终不计', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(AprsMsg('BG7LZQ', 'JA1XYZ', 'hi', DateTime.now(), sent: true));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 0);
    });

    test('系统消息不计（如「XX 加入群聊」）', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(AprsMsg('JA1XYZ', 'grp_1', 'XX 加入了群聊', DateTime.now(),
            system: true, groupId: 'grp_1'));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 0);
    });
  });

  group('已读时间点语义', () {
    test('已读之后到达的消息仍计未读', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages.clear();
      st.messagingCoordinator.markConversationRead('JA1XYZ');
      st.messagingCoordinator.messages.add(priv('JA1XYZ',
          at: DateTime.now().add(const Duration(seconds: 1))));
      st.messagingCoordinator.recalcUnreadForTest();
      expect(st.messagingCoordinator.unreadMessages, 1, reason: '标已读后新到的消息应计未读');
    });

    test('已读之前的旧消息不计未读（历史消息不该一直红着）', () {
      final st = TestAppContainer().container;
      st.messagingCoordinator.messages
        ..clear()
        ..add(priv('JA1XYZ',
            at: DateTime.now().subtract(const Duration(minutes: 5))));
      st.messagingCoordinator.markConversationRead('JA1XYZ');
      expect(st.messagingCoordinator.unreadMessages, 0);
    });
  });
}
