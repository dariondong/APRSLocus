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

  group('常用文本：默认值与增删', () {
    test('默认只有一条 73', () async {
      final st = await fresh();
      expect(st.messagingCoordinator.quickTexts, ['73']);
      st.dispose();
    });

    test('加一条会 trim、去重、按 67 字符截断', () async {
      final st = await fresh();
      expect(st.messagingCoordinator.addQuickText('  收到  '), isTrue);
      expect(st.messagingCoordinator.quickTexts, ['73', '收到']);
      expect(st.messagingCoordinator.addQuickText('收到'), isFalse, reason: '重复的不该加两遍');
      final long = 'x' * 100;
      expect(st.messagingCoordinator.addQuickText(long), isTrue);
      expect(st.messagingCoordinator.quickTexts.last.length, AppContainer.kQuickTextMaxLen);
      st.dispose();
    });

    test('空串 / 纯空白不加', () async {
      final st = await fresh();
      expect(st.messagingCoordinator.addQuickText(''), isFalse);
      expect(st.messagingCoordinator.addQuickText('   '), isFalse);
      expect(st.messagingCoordinator.quickTexts, ['73']);
      st.dispose();
    });

    test('最多 12 条，超了不再加', () async {
      final st = await fresh();
      for (var i = 0; i < 20; i++) {
        st.messagingCoordinator.addQuickText('t$i');
      }
      expect(st.messagingCoordinator.quickTexts.length, AppContainer.kQuickTextMax);
      expect(st.messagingCoordinator.quickTexts.first, '73');
      st.dispose();
    });

    test('删只删指定的一条，不存在时返回 false', () async {
      final st = await fresh();
      st.messagingCoordinator.addQuickText('QTH?');
      expect(st.messagingCoordinator.removeQuickText('QTH?'), isTrue);
      expect(st.messagingCoordinator.quickTexts, ['73']);
      expect(st.messagingCoordinator.removeQuickText('不存在的'), isFalse);
      st.dispose();
    });
  });

  group('常用文本：从偏好读回时也要清洗', () {
    test('空串/重复/超长/超条数的脏数据都被清掉', () async {
      final long = 'y' * 100;
      final st = await fresh(FakeKeyValueStore({
        'quickTexts': <String>[
          '  hello  ',
          '',
          '   ',
          'hello',
          long,
          for (var i = 0; i < 20; i++) 'item$i',
        ],
      }));
      expect(st.messagingCoordinator.quickTexts.first, 'hello');
      expect(st.messagingCoordinator.quickTexts.length, AppContainer.kQuickTextMax);
      expect(st.messagingCoordinator.quickTexts.any((e) => e.isEmpty), isFalse);
      expect(
        st.messagingCoordinator.quickTexts.every((e) => e.length <= AppContainer.kQuickTextMaxLen),
        isTrue,
      );
      st.dispose();
    });
  });
}
