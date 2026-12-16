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

  test('连续台站变更合并全局通知并触发 stationsSignal', () async {
    final st = await fresh();
    var stateNotifies = 0;
    var stationSignals = 0;
    st.addListener(() => stateNotifies++);
    st.stationsSignal.addListener(() => stationSignals++);
    st.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER:!4807.20N/01130.00E>');
    expect(st.stations.any((s) => s.call == 'N2ABC'), isTrue);
    st.stationCoordinator.toggleFavorite('N2ABC');
    st.stationCoordinator.toggleFavorite('N2ABC');
    st.stationCoordinator.toggleFavorite('N2ABC');
    expect(stationSignals, 3);
    expect(stateNotifies, 1);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    expect(stateNotifies, 2);
    st.dispose();
  });
}
