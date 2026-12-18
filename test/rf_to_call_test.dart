import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/domain/radio/rf_to_call.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  AppContainer fresh() {
    final harness = TestAppContainer();
    addTearDown(harness.dispose);
    return harness.container;
  }

  test('TNC 的 ToCall 可配置，APRS-IS 仍固定 APALOC,TCPIP*', () {
    final st = fresh()..linkOrchestrator.dataSource = AppContainer.srcTnc;
    st.linkOrchestrator.tnc.config.path = '';
    st.linkOrchestrator.tnc.config.toCall = 'APDW15';
    expect(st.linkOrchestrator.txPath, 'APDW15');

    st.linkOrchestrator.dataSource = AppContainer.srcAprsIs;
    expect(st.linkOrchestrator.txPath, 'APALOC,TCPIP*');
  });

  test('音频/外部硬件的 ToCall 与中继路径同时生效', () {
    final st = fresh()..linkOrchestrator.dataSource = AppContainer.srcAudio;
    st.linkOrchestrator.audio.config.path = 'WIDE1-1,WIDE2-1';
    st.linkOrchestrator.audio.config.toCall = 'APRS';
    expect(st.linkOrchestrator.txPath, 'APRS,WIDE1-1,WIDE2-1');
  });

  test('ToCall 规范化与非法值回退', () {
    expect(RfToCall.normalize(' apdw15 '), 'APDW15');
    expect(RfToCall.normalize(''), 'APALOC');
    expect(RfToCall.normalize('APRS-16'), isNull);
    expect(RfToCall.normalize('TOOLONG'), isNull);

    final st = fresh()..linkOrchestrator.dataSource = AppContainer.srcTnc;
    st.linkOrchestrator.tnc.config.path = '';
    st.linkOrchestrator.tnc.config.toCall = 'bad value!';
    expect(st.linkOrchestrator.txPath, 'APALOC');
  });
}
