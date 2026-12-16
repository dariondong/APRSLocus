import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return st;
  }

  int countNotifies(AppState st, void Function() action) {
    var n = 0;
    void listener() => n++;
    st.addListener(listener);
    action();
    st.removeListener(listener);
    return n;
  }

  test('persist() 本身不再通知', () async {
    final st = await fresh();
    expect(countNotifies(st, st.persist), 0);
    st.dispose();
  });

  test('setter 每次状态变更只通知一次', () async {
    final st = await fresh();
    expect(countNotifies(st, () => st.setSsid('7')), 1);
    expect(countNotifies(st, () => st.setDarkMode(true)), 1);
    expect(countNotifies(st, () => st.setCoordFormat('dm')), 1);
    expect(countNotifies(st, () => st.setMapCenterCoord(true)), 1);
    expect(countNotifies(st, () => st.setMapFollowMode(1)), 1);
    expect(countNotifies(st, () => st.toggleMiniItem('batt')), 1);
    st.dispose();
  });

  test('值未变化时不通知', () async {
    final st = await fresh();
    expect(countNotifies(st, () => st.setCoordFormat(st.coordFormat)), 0);
    expect(countNotifies(st, () => st.setMiniStyle(st.miniStyle)), 0);
    st.dispose();
  });
}
