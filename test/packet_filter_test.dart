import 'package:aprslocus/models.dart';
import 'package:aprslocus/packet_filter.dart';
import 'package:flutter_test/flutter_test.dart';

/// ─── 数据包页的过滤（类型 / 来源 / 搜索）───
///
/// 这三个条件以前散在页面状态里，错了只会表现成「明明有这条却搜不到」或
/// 「选了来源还是混着别的」，编译与 analyze 都拦不住。抽成纯函数后用这里钉住。
Packet p(String src, String dest, String type, String source, {String? info}) =>
    Packet('$src>$dest:$source', src, dest, type, DateTime(2026, 12, 5),
        info: info, source: source);

void main() {
  final all = [
    p('BG7LZQ-9', 'APALOC', 'position', 'tnc'),
    p('BH7NOR-9', 'APALOC', 'position', 'aprsis', info: '2230.00N/11400.00E'),
    p('BG7LZQ', 'BA7KSM', 'message', 'aprsis', info: '你好'),
    p('BG7LZQ', 'APALOC', 'status', 'local'),
  ];

  test('默认不过滤', () {
    expect(filterPackets(all).length, all.length);
  });

  test('按类型过滤', () {
    expect(filterPackets(all, type: 'position').length, 2);
    expect(filterPackets(all, type: 'message').single.src, 'BG7LZQ');
  });

  test('按来源过滤（含 local）', () {
    expect(filterPackets(all, source: 'aprsis').length, 2);
    expect(filterPackets(all, source: 'tnc').single.src, 'BG7LZQ-9');
    expect(filterPackets(all, source: 'local').single.type, 'status');
  });

  test('类型 + 来源叠加', () {
    expect(filterPackets(all, type: 'position', source: 'aprsis').single.src,
        'BH7NOR-9');
  });

  test('全文搜索：呼号 / 目标 / 原始报文 / 解析摘要，大小写不敏感', () {
    expect(filterPackets(all, query: 'bh7nor').single.src, 'BH7NOR-9');
    expect(filterPackets(all, query: 'BA7KSM').single.type, 'message');
    expect(filterPackets(all, query: '2230.00n').length, 1,
        reason: '解析摘要（info）也要能搜到');
    expect(filterPackets(all, query: 'APALOC').length, 3);
  });

  test('搜索无结果时返回空；不改动原列表', () {
    final before = List<Packet>.from(all);
    expect(filterPackets(all, query: '不存在的呼号'), isEmpty);
    expect(all, before, reason: '纯函数不能动 AppState 的那份数据');
  });
}
