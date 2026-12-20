import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/data/platform/location_service.dart';


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aprslocus/location');

  late List<String> sent;
  late LocService loc;

  setUp(() {
    sent = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'updateNotification') {
        sent.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    loc = LocService();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('同一条文字只发一次（这是「反复弹出」的根因）', () async {
    await loc.updateNotification('信标 待确认上报');
    await loc.updateNotification('信标 待确认上报');
    await loc.updateNotification('信标 待确认上报');
    expect(sent, <String>['信标 待确认上报']);
  });

  test('第一次永远发得出去（不能因为空串初值被吃掉）', () async {
    await loc.updateNotification('');
    expect(sent, <String>['']);
    await loc.updateNotification('');
    expect(sent, <String>['']);
  });

  test('文字变了就发；变回去也发（倒计时/台站数跳动时要真实刷新）', () async {
    await loc.updateNotification('信标 待确认上报 · GPS·PM01');
    await loc.updateNotification('信标 待确认上报 · GPS·PM01 · 台站 12');
    await loc.updateNotification('信标 待确认上报 · GPS·PM01');
    expect(sent, <String>[
      '信标 待确认上报 · GPS·PM01',
      '信标 待确认上报 · GPS·PM01 · 台站 12',
      '信标 待确认上报 · GPS·PM01',
    ]);
  });

  test('服务停过之后，同一条文字必须重发', () async {
    await loc.updateNotification('信标 待确认上报');
    loc.stop();
    await loc.updateNotification('信标 待确认上报');
    expect(sent.length, 2);
    await loc.updateNotification('信标 待确认上报');
    expect(sent.length, 2);
  });

  test('平台通道抛异常不会炸掉刷新（通知失败不影响定位）', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'boom');
    });
    await loc.updateNotification('信标 待确认上报');
  });
}
