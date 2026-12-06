import 'models.dart';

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
