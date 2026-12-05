import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ─── 悬浮小窗的显示内容 / 样式设置 ───
///
/// 小窗显示什么是用户设置，错了不会报错，只会表现成「勾了不显示」「顺序乱跳」
/// 或「重启后又变回去」。这里钉住：
///   1. 默认「速度 + 发射倒计时」（非卫星模式下最常用的两行）；
///   2. 勾选/取消后顺序始终按 [AppState.kMiniItemIds] 固定；
///   3. 认不出的样式值被忽略；
///   4. 从偏好读回时同样清洗（旧版本/脏数据不能把界面撑坏）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return st;
  }

  group('小窗显示内容', () {
    test('默认速度 + 发射倒计时', () async {
      final st = await fresh();
      expect(st.miniItems, ['speed', 'beaconIn']);
      expect(st.miniHas('speed'), isTrue);
      expect(st.miniHas('beaconIn'), isTrue);
      st.dispose();
    });

    test('勾选后按固定顺序插入，不受点选先后影响', () async {
      final st = await fresh();
      st.toggleMiniItem('batt'); // 先勾电量
      st.toggleMiniItem('alt'); // 再勾高度
      // 顺序按 kMiniItemIds（speed, alt, batt, beaconIn），而不是点选顺序
      expect(st.miniItems, ['speed', 'alt', 'batt', 'beaconIn']);
      st.dispose();
    });

    test('取消勾选 / 认不出的 id 都不产生副作用', () async {
      final st = await fresh();
      st.toggleMiniItem('speed');
      expect(st.miniItems, ['beaconIn']);
      st.toggleMiniItem('不存在');
      expect(st.miniItems, ['beaconIn']);
      st.dispose();
    });

    test('全部取消也允许（小窗只剩状态与按钮）', () async {
      final st = await fresh();
      st.toggleMiniItem('speed');
      st.toggleMiniItem('beaconIn');
      expect(st.miniItems, isEmpty);
      st.dispose();
    });
  });

  group('小窗样式', () {
    test('默认标准；三档都认', () async {
      final st = await fresh();
      expect(st.miniStyle, 'standard');
      st.setMiniStyle('compact');
      expect(st.miniStyle, 'compact');
      st.setMiniStyle('large');
      expect(st.miniStyle, 'large');
      st.dispose();
    });

    test('认不出的样式值被忽略', () async {
      final st = await fresh();
      st.setMiniStyle('超大');
      st.setMiniStyle('');
      expect(st.miniStyle, 'standard');
      st.dispose();
    });
  });

  group('从偏好读回时清洗', () {
    test('无效读数 id 被丢掉、未知样式回落标准', () async {
      SharedPreferences.setMockInitialValues({
        'miniItems': <String>['batt', '不存在的', 'speed', 'speed'],
        'miniStyle': 'weird',
      });
      final st = AppState();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(st.miniItems, ['speed', 'batt'], reason: '去重 + 丢无效 + 按固定顺序');
      expect(st.miniStyle, 'standard');
      st.dispose();
    });
  });
}
