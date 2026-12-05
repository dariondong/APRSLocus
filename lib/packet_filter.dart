import 'models.dart';

/// ─── 数据包页的过滤（纯函数，可单测） ───
///
/// 之前这三个条件散在 `_PacketsPageState._list` 里，页面一改就没人敢动、
/// 也没法单测。抽出来之后：
///   * 类型（position / message / …）+ 来源（APRS-IS / TNC / 音频 / …）+ 全文搜索
///     三者**同时**生效；
///   * 搜索大小写不敏感，命中 呼号 / 目标 / 原始报文 / 解析摘要 任一即算；
///   * 返回新列表，不动传入的 [packets]（同一个 `AppState.packets` 被多处读）。
List<Packet> filterPackets(
  List<Packet> packets, {
  String type = 'all',
  String source = 'all',
  String query = '',
}) {
  final q = query.trim().toUpperCase();
  return packets.where((p) {
    if (type != 'all' && p.type != type) return false;
    if (source != 'all' && p.source != source) return false;
    if (q.isEmpty) return true;
    return p.src.toUpperCase().contains(q) ||
        p.dest.toUpperCase().contains(q) ||
        p.raw.toUpperCase().contains(q) ||
        (p.info?.toUpperCase().contains(q) ?? false);
  }).toList();
}
