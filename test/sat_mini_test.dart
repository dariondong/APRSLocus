import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> fresh([FakeKeyValueStore? store]) async {
    final harness = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return harness.container;
  }

  group('小窗显示内容', () {
    test('默认速度 + 发射倒计时', () async {
      final st = await fresh();
      expect(st.uiSettingsRepository.miniItems, ['speed', 'beaconIn']);
      expect(st.uiSettingsRepository.miniHas('speed'), isTrue);
      expect(st.uiSettingsRepository.miniHas('beaconIn'), isTrue);
      st.dispose();
    });

    test('勾选后按固定顺序插入，不受点选先后影响', () async {
      final st = await fresh();
      st.uiSettingsRepository.toggleMiniItem('batt');
      st.uiSettingsRepository.toggleMiniItem('alt');
      expect(st.uiSettingsRepository.miniItems, ['speed', 'alt', 'batt', 'beaconIn']);
      st.dispose();
    });

    test('取消勾选 / 认不出的 id 都不产生副作用', () async {
      final st = await fresh();
      st.uiSettingsRepository.toggleMiniItem('speed');
      expect(st.uiSettingsRepository.miniItems, ['beaconIn']);
      st.uiSettingsRepository.toggleMiniItem('不存在');
      expect(st.uiSettingsRepository.miniItems, ['beaconIn']);
      st.dispose();
    });

    test('全部取消也允许（小窗只剩状态与按钮）', () async {
      final st = await fresh();
      st.uiSettingsRepository.toggleMiniItem('speed');
      st.uiSettingsRepository.toggleMiniItem('beaconIn');
      expect(st.uiSettingsRepository.miniItems, isEmpty);
      st.dispose();
    });
  });

  group('小窗样式', () {
    test('默认标准；三档都认', () async {
      final st = await fresh();
      expect(st.uiSettingsRepository.miniStyle, 'standard');
      st.uiSettingsRepository.setMiniStyle('compact');
      expect(st.uiSettingsRepository.miniStyle, 'compact');
      st.uiSettingsRepository.setMiniStyle('large');
      expect(st.uiSettingsRepository.miniStyle, 'large');
      st.dispose();
    });

    test('认不出的样式值被忽略', () async {
      final st = await fresh();
      st.uiSettingsRepository.setMiniStyle('超大');
      st.uiSettingsRepository.setMiniStyle('');
      expect(st.uiSettingsRepository.miniStyle, 'standard');
      st.dispose();
    });
  });

  group('从偏好读回时清洗', () {
    test('无效读数 id 被丢掉、未知样式回落标准', () async {
      final st = await fresh(FakeKeyValueStore({
        'miniItems': <String>['batt', '不存在的', 'speed', 'speed'],
        'miniStyle': 'weird',
      }));
      expect(st.uiSettingsRepository.miniItems, ['speed', 'batt'], reason: '去重 + 丢无效 + 按固定顺序');
      expect(st.uiSettingsRepository.miniStyle, 'standard');
      st.dispose();
    });
  });
}
