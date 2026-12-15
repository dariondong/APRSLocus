import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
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

  const dev = TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'TH-D74');

  group('TNC → PKWDWPL：对方已断开就直接接管', () {
    test('接管成功，且对方那份绑定被清掉', () async {
      final st = await fresh();
      st.tnc.bind(dev);
      expect(st.deviceBoundBy(dev.id), AppState.srcTnc);

      final ok = st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev);
      expect(ok, isTrue);
      expect(st.tnc.device, isNull, reason: '同一台设备只能留一条链路指向它');
      expect(st.tncPkwdwplConflict, isFalse, reason: '不清掉就会一直报冲突');
      st.dispose();
    });

    test('接管后 PKWDWPL 能正常绑定，不再被判「已被 TNC 使用」', () async {
      final st = await fresh();
      st.tnc.bind(dev);
      st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev);
      st.pkwdwpl.bind(dev);

      expect(st.deviceBoundBy(dev.id), AppState.srcPkwdwpl);
      expect(st.tncPkwdwplConflict, isFalse);
      expect(st.pkwdwpl.device?.id, dev.id);
      st.dispose();
    });
  });

  group('TNC → PKWDWPL：对方还连着就不抢', () {
    test('返回 false，不动对方的绑定', () async {
      final st = await fresh();
      st.tnc.bind(dev);
      st.tnc.connected = true;
      st.adoptDeviceLink(AppState.srcTnc, true);

      final ok = st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev);
      expect(ok, isFalse);
      expect(st.deviceBoundBy(dev.id), AppState.srcTnc,
          reason: '两条链路同时读同一台设备会瓜分字节流（能发不能收）');
      st.dispose();
    });
  });

  group('反方向：PKWDWPL 断开后 TNC 可以直接接管', () {
    test('PKWDWPL 已断开 → TNC 接管成功', () async {
      final st = await fresh();
      st.pkwdwpl.bind(dev);
      expect(st.deviceBoundBy(dev.id), AppState.srcPkwdwpl);

      final ok = st.takeOverDeviceBinding(AppState.srcTnc, dev);
      expect(ok, isTrue);
      expect(st.pkwdwpl.device, isNull);
      st.dispose();
    });

    test('PKWDWPL 还连着 → 拒绝', () async {
      final st = await fresh();
      st.pkwdwpl.bind(dev);
      st.pkwdwpl.connected = true;

      final ok = st.takeOverDeviceBinding(AppState.srcTnc, dev);
      expect(ok, isFalse);
      expect(st.deviceBoundBy(dev.id), AppState.srcPkwdwpl);
      st.dispose();
    });
  });

  group('没有冲突时不受影响', () {
    test('设备没被任何链路绑定：直接可用，不产生副作用', () async {
      final st = await fresh();
      expect(st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev), isTrue);
      expect(st.tnc.device, isNull);
      expect(st.pkwdwpl.device, isNull);
      st.dispose();
    });

    test('设备本来就绑在这条链路上：返回 true，不动它', () async {
      final st = await fresh();
      st.pkwdwpl.bind(dev);
      expect(st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev), isTrue);
      expect(st.pkwdwpl.device?.id, dev.id);
      st.dispose();
    });

    test('其它链路占着（盒子 / K10 等）不在 TNC↔PKWDWPL 接管范围内', () async {
      final st = await fresh();
      st.k10.bind(dev);
      expect(st.takeOverDeviceBinding(AppState.srcPkwdwpl, dev), isFalse);
      expect(st.k10.device?.id, dev.id, reason: 'K10 的设备不该被 PKWDWPL 抢走');
      st.dispose();
    });
  });
}
