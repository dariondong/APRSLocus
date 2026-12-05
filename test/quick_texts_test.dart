import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ─── 聊天「常用文本」的存储与清洗 ───
///
/// 常用文本是**用户数据**：存坏了不会报错，只会表现成「加进去的句子变样了」
/// 或「重启后没了」。这里钉住四件事：
///   1. 默认只有一条 `73`（不往界面里塞写死的中文例句）；
///   2. 加的时候 trim / 去重 / 按 67 字符截断 / 条数上限；
///   3. 删只删指定的那一条；
///   4. 从偏好读回来时同样清洗（旧版本/手改过的数据不能把界面撑坏）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return st;
  }

  group('常用文本：默认值与增删', () {
    test('默认只有一条 73', () async {
      final st = await fresh();
      expect(st.quickTexts, ['73']);
      st.dispose();
    });

    test('加一条会 trim、去重、按 67 字符截断', () async {
      final st = await fresh();
      expect(st.addQuickText('  收到  '), isTrue);
      expect(st.quickTexts, ['73', '收到']);
      expect(st.addQuickText('收到'), isFalse, reason: '重复的不该加两遍');
      final long = 'x' * 100;
      expect(st.addQuickText(long), isTrue);
      expect(st.quickTexts.last.length, AppState.kQuickTextMaxLen);
      st.dispose();
    });

    test('空串 / 纯空白不加', () async {
      final st = await fresh();
      expect(st.addQuickText(''), isFalse);
      expect(st.addQuickText('   '), isFalse);
      expect(st.quickTexts, ['73']);
      st.dispose();
    });

    test('最多 12 条，超了不再加', () async {
      final st = await fresh();
      for (var i = 0; i < 20; i++) {
        st.addQuickText('t$i');
      }
      expect(st.quickTexts.length, AppState.kQuickTextMax);
      expect(st.quickTexts.first, '73');
      st.dispose();
    });

    test('删只删指定的一条，不存在时返回 false', () async {
      final st = await fresh();
      st.addQuickText('QTH?');
      expect(st.removeQuickText('QTH?'), isTrue);
      expect(st.quickTexts, ['73']);
      expect(st.removeQuickText('不存在的'), isFalse);
      st.dispose();
    });
  });

  group('常用文本：从偏好读回时也要清洗', () {
    test('空串/重复/超长/超条数的脏数据都被清掉', () async {
      final long = 'y' * 100;
      SharedPreferences.setMockInitialValues({
        'quickTexts': <String>[
          '  hello  ',
          '',
          '   ',
          'hello',
          long,
          for (var i = 0; i < 20; i++) 'item$i',
        ],
      });
      final st = AppState();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(st.quickTexts.first, 'hello');
      expect(st.quickTexts.length, AppState.kQuickTextMax);
      expect(st.quickTexts.any((e) => e.isEmpty), isFalse);
      expect(
        st.quickTexts.every((e) => e.length <= AppState.kQuickTextMaxLen),
        isTrue,
      );
      st.dispose();
    });
  });
}
