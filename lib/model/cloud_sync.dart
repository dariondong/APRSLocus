import 'aprs_message.dart';

class SyncException implements Exception {
  final String code;
  final String? detail;
  const SyncException(this.code, [this.detail]);

  @override
  String toString() => 'SyncException($code${detail == null ? '' : ': $detail'})';
}

String syncMessageId(AprsMsg m) {
  final text = '${m.from}>${m.to}|${m.time.millisecondsSinceEpoch}|${m.text}';
  return '${m.time.millisecondsSinceEpoch.toRadixString(36)}-'
      '${_fnv1a32(text).toRadixString(16)}';
}

int _fnv1a32(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash = (hash ^ (unit & 0xff)) & 0xffffffff;
    hash = (hash * 0x01000193) & 0xffffffff;
    hash = (hash ^ ((unit >> 8) & 0xff)) & 0xffffffff;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

Map<String, dynamic> syncMessagePayload(AprsMsg m) => {
      'mid': syncMessageId(m),
      'ts': m.time.millisecondsSinceEpoch,
      'peer': m.sent ? m.to : m.from,
      'dir': m.sent ? 'out' : 'in',
      'text': m.text,
      'acked': m.acked,
      if (m.groupId != null && m.groupId!.isNotEmpty) 'grp': m.groupId!,
    };
