import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> fresh() async {
    final harness = TestAppContainer();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return harness.container;
  }

  int countNotifies(AppContainer st, void Function() action) {
    var n = 0;
    void listener() => n++;
    st.appLifecycleService.addListener(listener);
    action();
    st.appLifecycleService.removeListener(listener);
    return n;
  }

  test('persist() 本身不再通知', () async {
    final st = await fresh();
    expect(countNotifies(st, st.preferencesCoordinator.schedulePersist), 0);
    st.dispose();
  });

  test('setter 每次状态变更只通知一次', () async {
    final st = await fresh();
    expect(countNotifies(st, () => st.identityRepository.setSsid('7')), 1);
    expect(countNotifies(st, () => st.appThemeRepository.setDarkMode(true)), 1);
    expect(countNotifies(st, () => st.uiSettingsRepository.setCoordFormat('dm')), 1);
    expect(countNotifies(st, () => st.uiSettingsRepository.setMapCenterCoord(true)), 1);
    expect(countNotifies(st, () => st.uiSettingsRepository.setMapFollowMode(1)), 1);
    expect(countNotifies(st, () => st.uiSettingsRepository.toggleMiniItem('batt')), 1);
    st.dispose();
  });

  test('值未变化时不通知', () async {
    final st = await fresh();
    expect(countNotifies(st, () => st.uiSettingsRepository.setCoordFormat(st.uiSettingsRepository.coordFormat)), 0);
    expect(countNotifies(st, () => st.uiSettingsRepository.setMiniStyle(st.uiSettingsRepository.miniStyle)), 0);
    st.dispose();
  });
}
