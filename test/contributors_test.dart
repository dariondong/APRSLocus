import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/contributors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ─── 关于页「代码贡献」名单（从 GitHub 拉）的自证性测试 ───
///
/// 名单走 GitHub contributors 接口，失败回退内置快照。这条链路上「错了也不
/// 报错」的地方有三类，都用纯函数钉住：
///
///  1. **过滤**：机器人 / `web-flow` / 仓库所有者不该出现在名单里（漏了就是
///     「贡献者名单里混进一个 bot」）；
///  2. **坏 JSON**：接口返回登录页 / 限流提示时，必须判定为「拉不到」→ 用快照，
///     而不是把一段 HTML 当成名单把关于页搞空白；
///  3. **节流**：6 小时内不重复拉（匿名接口 60 次/小时，关于页会被反复打开）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('解析 GitHub 的 contributors 响应', () {
    test('过滤掉所有者、机器人与 web-flow，其余原样保留', () {
      const raw = '''
[
  {"login": "dariondong", "contributions": 1512},
  {"login": "DarionDong", "contributions": 1},
  {"login": "nimenhagg", "contributions": 44},
  {"login": "web-flow", "contributions": 2},
  {"login": "github-actions[bot]", "contributions": 5},
  {"login": "somebody", "contributions": 3},
  {"login": "guanzi008", "contributions": 1}
]''';
      final list = Contributors.parse(raw);
      expect(list, isNotNull);
      expect(list!.map((e) => e.login), ['nimenhagg', 'somebody', 'guanzi008'],
          reason: '所有者（大小写不敏感）/ 机器人 / web-flow 不能出现在名单里');
      expect(list.first.commits, 44);
    });

    test('contributions 是字符串也认（GitHub 换字段类型时别把整份名单弄丢）', () {
      final list = Contributors.parse('[{"login":"a","contributions":"7"}]');
      expect(list, isNotNull);
      expect(list!.single.commits, 7);
    });

    test('头像地址随名单一起解析（关于页要显示 GitHub 头像）', () {
      final list = Contributors.parse(
          '[{"login":"a","contributions":1,'
          '"avatar_url":"https://avatars.githubusercontent.com/u/1?v=4"}]');
      expect(list!.single.avatar,
          'https://avatars.githubusercontent.com/u/1?v=4');
    });

    test('没有 avatar_url（匿名 / 老缓存）时是空串，界面退回首字符色块', () {
      final list = Contributors.parse('[{"login":"a","contributions":1}]');
      expect(list!.single.avatar, '');
    });

    test('缓存往返保留头像：toJson → parse 不丢 avatar_url', () {
      const c = Contributor('a', 3,
          avatar: 'https://avatars.githubusercontent.com/u/9?v=4');
      final back = Contributors.parse('[' + jsonEncode(c.toJson()) + ']');
      expect(back!.single.avatar, c.avatar);
      expect(back.single.commits, 3);
    });

    test('坏 JSON / 不是数组 → null（调用方据此回退快照）', () {
      expect(Contributors.parse('<html>rate limited</html>'), isNull);
      expect(Contributors.parse('{"message":"API rate limit exceeded"}'), isNull);
      expect(Contributors.parse('[]'), isEmpty);
    });

    test('缺 login 的条目被跳过，不会显示成空行', () {
      final list =
          Contributors.parse('[{"login":""},{"contributions":3}]');
      expect(list, isEmpty);
    });
  });

  group('内置快照（离线时的默认名单）', () {
    test('作者头像也随包携带（关于页名片卡用）', () {
      expect(File('assets/avatars/dariondong.jpg').existsSync(), isTrue);
    });

    test('非空、没有所有者、没有重复账号', () {
      expect(Contributors.kSnapshot, isNotEmpty);
      final logins = Contributors.kSnapshot.map((e) => e.login.toLowerCase());
      expect(logins, isNot(contains(Contributors.kOwner)));
      expect(logins.toSet().length, logins.length, reason: '同一账号不能列两行');
    });

    test('每位快照贡献者都有随包头像（网络不通也能显示 GitHub 头像）', () {
      for (final c in Contributors.kSnapshot) {
        final path = Contributors.localAvatarOf(c.login);
        expect(path, isNotNull, reason: '${c.login} 没有随包头像');
        expect(File(path!).existsSync(), isTrue,
            reason: '${c.login} 的随包头像文件不存在：$path');
      }
    });

    test('快照里每个账号都带头像地址（离线也尽量显示头像）', () {
      for (final c in Contributors.kSnapshot) {
        expect(c.avatar, contains('avatars.githubusercontent.com'),
            reason: '快照缺 ${c.login} 的头像');
      }
    });

    test('解析缓存与解析接口走同一个 parse（缓存坏了同样回退）', () {
      final json = '[{"login":"nimenhagg","contributions":44}]';
      expect(Contributors.parse(json)!.single.login, 'nimenhagg');
      expect(Contributors.parse('not json'), isNull);
    });
  });

  group('缓存与节流', () {
    test('本地没有缓存时 cached() 返回 null', () async {
      expect(await Contributors.cached(), isNull);
    });

    test('缓存坏了也返回 null（不把坏数据当名单用）', () async {
      SharedPreferences.setMockInitialValues(
          {'contributorsCacheJson': 'not json'});
      expect(await Contributors.cached(), isNull);
    });

    test('6 小时内不重复拉（refreshIfStale 返回 null，不发请求）', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({'contributorsCheckedAt': now});
      expect(await Contributors.refreshIfStale(), isNull,
          reason: '节流窗口内不该再打 GitHub 接口');
    });
  });
}
