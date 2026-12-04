import 'package:aprslocus/net/tnc.dart';
import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ─── 同一台设备的绑定接管（issue #42）───
///
/// 用户报的现象：设备绑定 TNC 并连接之后，想改绑 PKWDWPL 必须先回 TNC 页点
/// 「解除绑定」，否则这台设备在 PKWDWPL 的扫描列表里是灰的（「已被 TNC 使用，
/// 不能重复绑定」）—— 而那时 TNC 往往早就断开了，设备根本没人占着。反方向同理。
///
/// 原因不是「冲突守卫」本身，而是它的判据用了「**有没有被绑定**」；正确的判据是
/// 「有没有**正在被使用**」：
///   * 对方已断开 → 允许接管，接管时把对方那份绑定清掉；
///   * 对方还连着 → 不抢（两条链路同时读同一台设备会瓜分接收字节流，
///     症状是「TNC 能发不能收」，见 `AppState.deviceBoundBy` 的长注释）。
///
/// 这几条错了都不会编译失败、analyze 也全绿，只会表现成「还得手动解绑一次」
/// 或者（更糟）「两条链路抢同一根线导致收不到报文」，所以用测试钉住。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// 起一个干净的 AppState（构造里会异步载入配置，等一拍再动它）
  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return st;
  }

  /// 一台「电台的串口 / 蓝牙口」：TNC 与 PKWDWPL 都可能指向它
  const dev = TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'TH-D74');

  group('TNC → PKWDWPL：对方已断开就直接接管', () {
    test('接管成功，且对方那份绑定被清掉', () async {
      final st = await fresh();
      st.tnc.bind(dev);
      expect(st.deviceBoundBy(dev.id), AppState.srcTnc);

      // TNC 没连 —— 设备空着（绑定残留不算「在用」）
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
      st.tnc.connected = true; // 真实连接状态（不是界面账本）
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
