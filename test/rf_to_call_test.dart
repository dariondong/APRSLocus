import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('TNC 的 ToCall 可配置，APRS-IS 仍固定 APALOC,TCPIP*', () {
    final st = AppState()..dataSource = AppState.srcTnc;
    st.tnc.config.path = '';
    st.tnc.config.toCall = 'APDW15';
    expect(st.txPath, 'APDW15');

    st.dataSource = AppState.srcAprsIs;
    expect(st.txPath, 'APALOC,TCPIP*');
  });

  test('音频/外部硬件的 ToCall 与中继路径同时生效', () {
    final st = AppState()..dataSource = AppState.srcAudio;
    st.audio.config.path = 'WIDE1-1,WIDE2-1';
    st.audio.config.toCall = 'APRS';
    expect(st.txPath, 'APRS,WIDE1-1,WIDE2-1');
  });

  test('ToCall 规范化与非法值回退', () {
    expect(AppState.normalizeToCall(' apdw15 '), 'APDW15');
    expect(AppState.normalizeToCall(''), 'APALOC');
    expect(AppState.normalizeToCall('APRS-16'), isNull);
    expect(AppState.normalizeToCall('TOOLONG'), isNull);

    final st = AppState()..dataSource = AppState.srcTnc;
    st.tnc.config.path = '';
    st.tnc.config.toCall = 'bad value!';
    expect(st.txPath, 'APALOC');
  });
}
