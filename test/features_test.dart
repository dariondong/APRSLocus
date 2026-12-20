library;

import 'package:aprslocus/utils/features.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeKeyValueStore store;
  setUp(() => store = FakeKeyValueStore());

  Future<AppContainer> fresh([Map<String, Object?>? initial]) async {
    if (initial != null) store = FakeKeyValueStore(initial);
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('默认全部模块开着，也没在精简模式', () async {
    final st = await fresh();
    expect(st.uiSettingsRepository.liteMode, isFalse);
    for (final f in AppFeature.values) {
      expect(st.uiSettingsRepository.featureEnabled(f), isTrue, reason: '${f.id} 默认该是开着的');
    }
  });

  test('关掉的模块落盘，新实例读回来', () async {
    final a = await fresh();
    a.uiSettingsRepository.setFeature(AppFeature.rank.id, false);
    expect(a.uiSettingsRepository.featureEnabled(AppFeature.rank), isFalse);
    expect(a.uiSettingsRepository.featureEnabled(AppFeature.honor), isTrue, reason: '只关一个');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.uiSettingsRepository.featureEnabled(AppFeature.rank), isFalse, reason: '冷启动后该记得');
    expect(b.uiSettingsRepository.featureEnabled(AppFeature.honor), isTrue);
  });

  test('精简模式按掉全部模块，但不动用户自己的选择', () async {
    final st = await fresh();
    st.uiSettingsRepository.setFeature(AppFeature.rank.id, false);
    st.uiSettingsRepository.setLiteMode(true);

    expect(st.uiSettingsRepository.liteMode, isTrue);
    for (final f in AppFeature.values) {
      expect(st.uiSettingsRepository.featureEnabled(f), isFalse, reason: '精简模式下都不显示');
    }
    expect(st.uiSettingsRepository.featuresOff, {AppFeature.rank.id}, reason: '只记着用户真关掉的那个');

    st.uiSettingsRepository.setLiteMode(false);
    expect(st.uiSettingsRepository.featureEnabled(AppFeature.rank), isFalse, reason: '用户自己的选择还在');
    expect(st.uiSettingsRepository.featureEnabled(AppFeature.honor), isTrue, reason: '别的模块回来了');
  });

  test('精简模式落盘：新实例还是精简的', () async {
    final a = await fresh();
    a.uiSettingsRepository.setFeature(AppFeature.sponsor.id, false);
    a.uiSettingsRepository.setLiteMode(true);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.uiSettingsRepository.liteMode, isTrue);
    expect(b.uiSettingsRepository.featuresOff, {AppFeature.sponsor.id});
  });

  test('认不出的模块 id 直接忽略', () async {
    final st = await fresh();
    st.uiSettingsRepository.setFeature('no-such-module', false);
    expect(st.uiSettingsRepository.featuresOff, isEmpty);
    expect(st.uiSettingsRepository.featureOn('no-such-module'), isTrue, reason: '不认识的 id 当没关');
    expect(appFeatureById('no-such-module'), isNull);
  });

  test('偏好里的脏 id 被过滤掉', () async {
    final st = await fresh({
      'featuresOff': ['rank', 'gone-module'],
    });
    expect(st.uiSettingsRepository.featuresOff, {AppFeature.rank.id});
    expect(st.uiSettingsRepository.featureEnabled(AppFeature.rank), isFalse);
  });
}
