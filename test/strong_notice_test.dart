import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/model/strong_notice.dart';



const _json = '''
{
  "updated": "2026-11-13",
  "items": [
    {
      "id": "a",
      "level": "warn",
      "title": {"zh": "今晚维护", "zh_TW": "今晚維護", "en": "Maintenance tonight"},
      "body": {"zh": "服务器要到凌晨两点。"},
      "actions": [{"label": {"zh": "看看进度"}, "url": "https://example.com/x"}]
    },
    {
      "id": "b",
      "level": "critical",
      "title": "一句话标题",
      "body": "一句话正文",
      "hard": false,
      "every": true,
      "until": "2026-11-30"
    },
    {
      "id": "c",
      "title": "缺正文"
    }
  ]
}
''';

void main() {
  test('按语言取文案，缺了就退到 zh 再退 en', () {
    final all = StrongNotice.parseAll(_json, 'zh');
    expect(all.length, 2);
    expect(all.first.title, '今晚维护');
    expect(StrongNotice.parseAll(_json, 'zh_TW').first.title, '今晚維護');
    expect(
      StrongNotice.parseAll(_json, 'en').first.title,
      'Maintenance tonight',
    );
    expect(StrongNotice.parseAll(_json, 'ja').first.title, 'Maintenance tonight');
    expect(
      StrongNotice.parseAll('{"items":[{"id":"x","title":{"zh":"只有中文"},"body":{"zh":"b"}}]}', 'ja')
          .single
          .title,
      '只有中文',
    );
    expect(StrongNotice.parseAll(_json, 'en')[1].title, '一句话标题');
  });

  test('级别认不出就当 info，动作缺地址也留着', () {
    final n = StrongNotice(
      id: 'x',
      level: 'warning',
      title: 't',
      body: 'b',
    );
    final parsed = StrongNotice.parseAll(
      '{"items":[{"id":"x","level":"warning","title":"t","body":"b"}]}',
      'zh',
    ).single;
    expect(parsed.level, 'info');
    final acts = StrongNotice.parseAll(_json, 'zh').first.actions;
    expect(acts.length, 1);
    expect(acts.first.label, '看看进度');
    expect(acts.first.url, 'https://example.com/x');
    expect(n.id, 'x');
  });

  test('弹过的不再弹，every 的那条每次都弹', () {
    final now = DateTime.utc(2026, 11, 20, 4);
    final a = StrongNotice.parseAll(_json, 'zh').first;
    final b = StrongNotice.parseAll(_json, 'zh').last;
    expect(StrongNotice.pick(_json, 'zh', {}, now: now)?.id, 'a');
    expect(StrongNotice.pick(_json, 'zh', {a.key}, now: now)?.id, 'b');
    expect(StrongNotice.pick(_json, 'zh', {a.key, b.key}, now: now)?.id, 'b');
  });

  test('同一个 id 改了正文，就算新的一条（用户反馈「内容更新了不触发」）', () {
    StrongNotice one(String body) => StrongNotice.parseAll(
          '{"items":[{"id":"x","title":"恢复更新","body":"$body"}]}',
          'zh',
        ).single;
    final before = one('审计完毕。');
    final after = one('审计完毕。可以恢复更新。');
    expect(before.key == after.key, isFalse);
    expect(after.worthShowing({before.key}), isTrue);
    expect(after.worthShowing({after.key}), isFalse);
  });

  test('过了 until 那天就不再弹（按北京时间）', () {
    final n = StrongNotice.parseAll(_json, 'zh').last;
    expect(n.until, '2026-11-30');
    expect(n.worthShowing({}, now: DateTime.utc(2026, 11, 30, 15, 59)), isTrue);
    expect(n.worthShowing({}, now: DateTime.utc(2026, 11, 30, 16, 1)), isFalse);
  });

  test('until 写错当没写（宁可弹出来，也不要因为格式错而永远不弹）', () {
    final n = StrongNotice.parseAll(
      '{"items":[{"id":"x","title":"t","body":"b","until":"2026/11/30"}]}',
      'zh',
    ).single;
    expect(n.worthShowing({}, now: DateTime.utc(2030, 1, 1)), isTrue);
  });

  test('空文件 / 坏 JSON / 缺 items 都给空表', () {
    expect(StrongNotice.parseAll('', 'zh'), isEmpty);
    expect(StrongNotice.parseAll(null, 'zh'), isEmpty);
    expect(StrongNotice.parseAll('{oops', 'zh'), isEmpty);
    expect(StrongNotice.parseAll('{"updated":"2026-11-13"}', 'zh'), isEmpty);
    expect(StrongNotice.parseAll('{"items":[]}', 'zh'), isEmpty);
    expect(StrongNotice.pick('{"items":[]}', 'zh', {}), isNull);
  });

  test('取址与官网那份文件一致', () {
    expect(StrongNotice.url, endsWith('/assets/strong_notice.json'));
  });
}
