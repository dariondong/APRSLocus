import 'package:aprslocus/data/repositories/subscription_repository_impl.dart';
import 'package:aprslocus/domain/messaging/subscription_matcher.dart';
import 'package:aprslocus/domain/services/subscription_host.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/subscriptions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';

class FakeSubscriptionHost implements SubscriptionHost {
  @override
  String myFullCall = 'BV2AAA';

  @override
  bool disposed = false;

  @override
  bool resetting = false;

  int persists = 0;
  int notifyChangedCalls = 0;
  int notifyRxCalls = 0;
  final List<List<String>> notifications = [];

  @override
  void persist() {
    persists++;
  }

  @override
  void notifyChanged() {
    notifyChangedCalls++;
  }

  @override
  void notifyRx() {
    notifyRxCalls++;
  }

  @override
  Future<void> showSubscriptionNotification(
      String title, String text, String id) async {
    notifications.add([title, text, id]);
  }

  @override
  String notifyMore(String count) => 'MORE:$count';

  @override
  String notifyTitle(String value) => 'TITLE:$value';
}

Packet pkt(String raw,
        {String src = 'BG5CCC-7',
        String? info,
        String type = 'position'}) =>
    Packet(
      raw,
      src,
      'APRS',
      type,
      DateTime(2026, 1, 1, 12),
      info: info,
    );

void main() {
  test('增删改与开关同步通知宿主与监听者', () {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    var notified = 0;
    repo.addListener(() => notified++);

    expect(repo.addSubscription(SubKind.station, 'BG5CCC'), isTrue);
    expect(repo.subscriptions.length, 1);
    expect(repo.subscriptions.first.value, 'BG5CCC');
    expect(repo.subHitCount, 0);
    expect(host.persists, 1);
    expect(host.notifyChangedCalls, 1);
    expect(notified, 1);

    expect(repo.addSubscription(SubKind.station, 'bg5ccc'), isFalse);
    expect(host.persists, 1);
    expect(host.notifyChangedCalls, 1);
    expect(notified, 1);
    expect(repo.isSubscribedStation('BG5CCC-7'), isTrue);

    final id = repo.subscriptions.first.id;
    expect(
      repo.updateSubscription(id, kind: SubKind.keyword, value: 'CNNET'),
      isTrue,
    );
    expect(repo.subscriptions.first.kind, SubKind.keyword);
    expect(repo.subscriptions.first.value, 'CNNET');
    expect(repo.subscriptions.first.asSource, isTrue);
    expect(repo.subscriptions.first.asPath, isFalse);
    expect(repo.isSubscribedStation('BG5CCC-7'), isFalse);
    expect(host.persists, 2);
    expect(host.notifyChangedCalls, 2);
    expect(notified, 2);

    repo.setSubscriptionEnabled(id, false);
    expect(repo.subscriptions.first.enabled, isFalse);
    expect(host.persists, 3);
    expect(host.notifyChangedCalls, 3);
    expect(notified, 3);

    repo.setSubscriptionEnabled(id, false);
    expect(host.persists, 3);
    expect(host.notifyChangedCalls, 3);
    expect(notified, 3);

    repo.setSubsNotify(false);
    expect(repo.subsNotify, isFalse);
    expect(host.persists, 4);
    expect(host.notifyChangedCalls, 4);
    expect(notified, 4);

    repo.setSubsNotify(false);
    expect(host.persists, 4);
    expect(host.notifyChangedCalls, 4);
    expect(notified, 4);

    repo.removeSubscription(id);
    expect(repo.subscriptions, isEmpty);
    expect(host.persists, 5);
    expect(host.notifyChangedCalls, 5);
    expect(notified, 5);

    expect(repo.toggleStationSubscription('BG5CCC-7'), isTrue);
    expect(repo.subscriptions.single.kind, SubKind.station);
    expect(repo.subscriptions.single.value, 'BG5CCC');
    expect(host.persists, 6);
    expect(host.notifyChangedCalls, 6);
    expect(notified, 6);

    expect(repo.toggleStationSubscription('BG5CCC-7'), isFalse);
    expect(repo.subscriptions, isEmpty);
    expect(host.persists, 7);
    expect(host.notifyChangedCalls, 7);
    expect(notified, 7);

    repo.dispose();
  });

  test('命中记录、通知限流与压条数说明', () {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    var notified = 0;
    repo.addListener(() => notified++);
    repo.addSubscription(SubKind.station, 'BG5CCC');
    notified = 0;
    final persistBefore = host.persists;
    final changedBefore = host.notifyChangedCalls;
    final id = repo.subscriptions.first.id;

    repo.notePacket(pkt('BG5CCC-7>APRS:>hello', info: '>hello'));
    expect(repo.subscriptions.first.hits, 1);
    expect(repo.subHits.length, 1);
    expect(repo.subUnread, 1);
    expect(notified, 1);
    expect(host.notifyRxCalls, 1);
    expect(host.persists, persistBefore);
    expect(host.notifyChangedCalls, changedBefore);
    expect(host.notifications.length, 1);
    expect(host.notifications.first[0], 'TITLE:BG5CCC');
    expect(host.notifications.first[1], contains('BG5CCC-7'));
    expect(host.notifications.first[1], contains('hello'));
    expect(host.notifications.first[2], id);

    repo.notePacket(pkt('BG5CCC-7>APRS:>two', info: '>two'));
    repo.notePacket(pkt('BG5CCC-7>APRS:>three', info: '>three'));
    expect(host.notifications.length, 1);
    expect(repo.subscriptions.first.hits, 3);
    expect(repo.subHits.length, 3);
    expect(repo.subUnread, 3);

    repo.debugAgeSubNotify(id, const Duration(seconds: 31));
    repo.notePacket(pkt('BG5CCC-7>APRS:>four', info: '>four'));
    expect(host.notifications.length, 2);
    expect(host.notifications.last[1], contains('MORE:2'));
    expect(host.notifications.last[1], contains('four'));
    expect(repo.subUnread, 4);

    final persistsBeforeRead = host.persists;
    final changedBeforeRead = host.notifyChangedCalls;
    final notifiedBeforeRead = notified;
    repo.markSubscriptionsRead();
    expect(repo.subUnread, 0);
    expect(host.persists, persistsBeforeRead);
    expect(host.notifyChangedCalls, changedBeforeRead + 1);
    expect(notified, notifiedBeforeRead + 1);

    repo.markSubscriptionsRead();
    expect(host.notifyChangedCalls, changedBeforeRead + 1);
    expect(notified, notifiedBeforeRead + 1);

    repo.clearSubHits();
    expect(repo.subHits, isEmpty);
    expect(repo.subscriptions.first.hits, 0);
    expect(repo.subUnread, 0);
    expect(host.persists, persistsBeforeRead + 1);
    expect(host.notifyChangedCalls, changedBeforeRead + 2);
    expect(notified, notifiedBeforeRead + 2);

    repo.dispose();
  });

  test('关闭系统通知后只记账不弹通知', () {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    repo.addSubscription(SubKind.station, 'BG5CCC');
    repo.setSubsNotify(false);

    repo.notePacket(pkt('BG5CCC-7>APRS:>quiet', info: '>quiet'));

    expect(host.notifications, isEmpty);
    expect(repo.subHits.length, 1);
    expect(repo.subscriptions.first.hits, 1);
    expect(repo.subUnread, 1);
    expect(host.notifyRxCalls, 1);

    repo.dispose();
  });

  test('保存与加载保持键名与数据还原', () async {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    repo.addSubscription(SubKind.station, 'BG5CCC');
    repo.addSubscription(SubKind.keyword, 'CNNET');
    repo.setSubsNotify(false);
    repo.notePacket(pkt('BG5CCC-7>APRS:>hello', info: '>hello'));

    final store = FakeKeyValueStore();
    await repo.save(store);
    expect(store.data['subsNotify'], isFalse);
    expect(store.data['subscriptions'], isA<String>());
    final saved = decodeSubscriptions(store.data['subscriptions'] as String);
    expect(saved.rules.length, 2);
    expect(saved.hits.length, 1);

    final restoredHost = FakeSubscriptionHost();
    final restored = SubscriptionRepositoryImpl(host: restoredHost);
    restored.load(store);
    expect(restored.subsNotify, isFalse);
    expect(restored.subscriptions.length, 2);
    expect(restored.subscriptions.any((r) => r.value == 'BG5CCC'), isTrue);
    expect(restored.subscriptions.any((r) => r.value == 'CNNET'), isTrue);
    expect(restored.subHits.length, 1);
    expect(restored.subHits.first.call, 'BG5CCC-7');
    expect(restored.subHitCount, 1);

    repo.dispose();
    restored.dispose();
  });

  test('重置恢复默认并清空命中与通知状态', () async {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    repo.addSubscription(SubKind.station, 'BG5CCC');
    repo.setSubsNotify(false);
    repo.notePacket(pkt('BG5CCC-7>APRS:>hello', info: '>hello'));
    expect(repo.subscriptions, isNotEmpty);
    expect(repo.subHits, isNotEmpty);
    expect(repo.subUnread, 1);

    repo.reset();
    expect(repo.subsNotify, isTrue);
    expect(repo.subscriptions, isEmpty);
    expect(repo.subHits, isEmpty);
    expect(repo.subUnread, 0);

    final store = FakeKeyValueStore();
    await repo.save(store);
    expect(store.data['subsNotify'], isTrue);
    final saved = decodeSubscriptions(store.data['subscriptions'] as String);
    expect(saved.rules, isEmpty);
    expect(saved.hits, isEmpty);

    repo.dispose();
  });

  test('dispose 与宿主销毁守卫后不抛异常', () {
    final host = FakeSubscriptionHost();
    final repo = SubscriptionRepositoryImpl(host: host);
    repo.addSubscription(SubKind.station, 'BG5CCC');

    host.disposed = true;
    repo.notePacket(pkt('BG5CCC-7>APRS:>ignored', info: '>ignored'));
    expect(repo.subHits, isEmpty);
    expect(host.notifications, isEmpty);

    host.disposed = false;
    repo.dispose();
    expect(
      () => repo.notePacket(pkt('BG5CCC-7>APRS:>after', info: '>after')),
      returnsNormally,
    );
    expect(repo.subHits, isEmpty);
    expect(host.notifications, isEmpty);
    expect(repo.detach, returnsNormally);
  });
}
