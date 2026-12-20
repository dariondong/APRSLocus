import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/data/platform/location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.aprslocus/location');

  late List<String> calls;
  late LocService loc;

  setUp(() {
    calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'checkPermissions') return true;
      final args = call.arguments;
      calls.add(args is Map && args['mode'] != null
          ? '${call.method}:${args['mode']}'
          : call.method);
      return null;
    });
    loc = LocService();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('待机只切定位模式，绝不停前台服务', () async {
    loc.debugMarkRunning();
    expect(await loc.pauseForExternal(), isTrue);
    expect(calls, <String>['setLocationMode:keepalive']);
    expect(calls.contains('stopService'), isFalse);
    expect(loc.running, isTrue);
    expect(loc.pausedForExternal, isTrue);
  });

  test('接回时切回原来的定位模式，而不是重启服务', () async {
    loc.mode = 'network';
    loc.debugMarkRunning();
    await loc.pauseForExternal();
    expect(await loc.resumeFromExternal(), isTrue);
    expect(calls, <String>[
      'setLocationMode:keepalive',
      'setLocationMode:network',
    ]);
    expect(loc.pausedForExternal, isFalse);
    expect(loc.running, isTrue);
  });

  test('没在跑的时候不假装停过（返回值让调用方改走 startTracking）', () async {
    expect(await loc.pauseForExternal(), isFalse);
    expect(calls, isEmpty);
    expect(loc.pausedForExternal, isFalse);
  });

  test('服务被停掉之后不再拿旧状态去恢复', () async {
    loc.debugMarkRunning();
    await loc.pauseForExternal();
    loc.stop();
    expect(loc.pausedForExternal, isFalse);
    expect(await loc.resumeFromExternal(), isFalse);
  });

  test('平台通道抛异常不会把待机标记留成脏值', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'boom');
    });
    loc.debugMarkRunning();
    expect(await loc.pauseForExternal(), isFalse);
    expect(loc.pausedForExternal, isFalse);
  });

  test('外接 GPS 缺少海拔时清除旧高度，并能接收实际的零米海拔', () async {
    SharedPreferences.setMockInitialValues({});
    final harness = TestAppContainer();
    addTearDown(harness.dispose);
    final state = harness.container;
    await Future<void>.delayed(const Duration(milliseconds: 30));

    state.locationRepository.myAlt = 71.5;
    state.locationRepository.ingestExternalFix(
      24,
      118,
      status: '外接 GPS',
      altM: null,
      accuracyM: 5,
    );
    expect(state.locationRepository.myAlt, isNull);
    expect(state.beaconCoordinator.effectiveAltM, isNull);

    state.locationRepository.ingestExternalFix(
      24,
      118,
      status: '外接 GPS',
      altM: 0,
      accuracyM: 5,
    );
    expect(state.locationRepository.myAlt, 0);
    expect(state.beaconCoordinator.effectiveAltM, 0);
  });
}
