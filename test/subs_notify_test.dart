import 'package:aprslocus/app/app_container.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/model/subscriptions.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aprslocus/location');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  List<Map<String, dynamic>> subsCalls() => calls
      .where((c) => c.method == 'showSubs')
      .map((c) => Map<String, dynamic>.from(c.arguments as Map))
      .toList();

  Future<AppContainer> fresh() async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  void feed(AppContainer st, String call, String text) {
    st.wiring.debugFeedLine('$call>APRS:>$text');
  }

  test('命中会弹系统通知：标题带订阅值，正文是呼号 + 报文内容', () async {
    final st = await fresh();
    st.subscriptionRepository.addSubscription(SubKind.station, 'BG5CCC');

    feed(st, 'BG5CCC-7', 'hello');

    final sent = subsCalls();
    expect(sent.length, 1, reason: '命中一次就该弹一条通知');
    expect('${sent.first['title']}', contains('BG5CCC'));
    expect('${sent.first['text']}', contains('BG5CCC-7'));
    expect('${sent.first['text']}', contains('hello'));
    expect(sent.first['id'], st.subscriptionRepository.subscriptions.first.id,
        reason: '通知 id 用订阅自己的 id，一条订阅只占一个通知位');

    st.dispose();
  });

  test('30 秒内同一条订阅不再弹，压下的条数在下一条里说明', () async {
    final st = await fresh();
    st.subscriptionRepository.addSubscription(SubKind.station, 'BG5CCC');
    final id = st.subscriptionRepository.subscriptions.first.id;

    feed(st, 'BG5CCC-7', 'one');
    expect(subsCalls().length, 1);

    feed(st, 'BG5CCC-7', 'two');
    feed(st, 'BG5CCC-7', 'three');
    expect(subsCalls().length, 1, reason: '限流窗口内不能刷屏');

    st.subscriptionRepository.debugAgeSubNotify(id, const Duration(seconds: 31));
    feed(st, 'BG5CCC-7', 'four');
    final sent = subsCalls();
    expect(sent.length, 2);
    expect('${sent.last['text']}', contains('2'),
        reason: '被压下的条数要说明，否则用户以为只命中了一次');

    st.dispose();
  });

  test('关掉「系统通知」后不弹，但命中记录照旧', () async {
    final st = await fresh();
    st.subscriptionRepository.addSubscription(SubKind.station, 'BG5CCC');
    st.subscriptionRepository.setSubsNotify(false);

    feed(st, 'BG5CCC-7', 'quiet');

    expect(subsCalls(), isEmpty);
    expect(st.subscriptionRepository.subHits.length, 1, reason: '关的只是通知，订阅本身照旧记账');
    expect(st.subscriptionRepository.subscriptions.first.hits, 1);

    st.dispose();
  });
}
