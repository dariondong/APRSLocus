import 'dart:convert';

import '../../model/packet.dart';
import '../../model/subscriptions.dart';

String subBaseCall(String call) {
  final i = call.indexOf('-');
  return (i < 0 ? call : call.substring(0, i)).toUpperCase();
}

List<String> subPathOf(String raw) {
  final colon = raw.indexOf(':');
  final head = colon < 0 ? raw : raw.substring(0, colon);
  final comma = head.indexOf(',');
  if (comma < 0) return const [];
  return head
      .substring(comma + 1)
      .split(',')
      .map((e) => e.replaceAll('*', '').trim().toUpperCase())
      .where((e) => e.isNotEmpty)
      .toList();
}

String subPacketKindOf(Packet p) {
  switch (p.type) {
    case 'position':
    case 'status':
    case 'weather':
    case 'object':
      return 'beacon';
    case 'message':
      return 'message';
  }
  return 'other';
}

bool _packetOk(SubRule rule, Packet p) => switch (rule.packet) {
      SubPacket.all => true,
      SubPacket.beacon => subPacketKindOf(p) == 'beacon',
      SubPacket.message => subPacketKindOf(p) == 'message',
    };

SubRole? subMatch(SubRule rule, Packet p) {
  if (!rule.enabled) return null;
  final v = rule.value.trim();
  if (v.isEmpty) return null;
  if (!_packetOk(rule, p)) return null;
  switch (rule.kind) {
    case SubKind.station:
    case SubKind.digi:
      final up = v.toUpperCase();
      final src = p.src.toUpperCase();
      final byPrefix = up.endsWith('*');
      bool hit(String call) => byPrefix
          ? call.startsWith(up.substring(0, up.length - 1))
          : subBaseCall(call) == subBaseCall(up);
      if (rule.asSource && hit(src)) return SubRole.source;
      if (rule.asPath && subPathOf(p.raw).any(hit)) return SubRole.path;
      return null;
    case SubKind.keyword:
      final q = v.toLowerCase();
      final ok = p.raw.toLowerCase().contains(q) ||
          (p.info?.toLowerCase().contains(q) ?? false);
      return ok ? SubRole.source : null;
  }
}

bool subMatches(SubRule rule, Packet p) => subMatch(rule, p) != null;

String encodeSubscriptions(List<SubRule> rules, List<SubHit> hits) =>
    jsonEncode({
      'rules': [for (final r in rules) r.toJson()],
      'hits': [for (final h in hits) h.toJson()],
    });

({List<SubRule> rules, List<SubHit> hits}) decodeSubscriptions(String raw) {
  final rules = <SubRule>[];
  final hits = <SubHit>[];
  try {
    final m = jsonDecode(raw);
    if (m is! Map) return (rules: rules, hits: hits);
    for (final e in (m['rules'] as List? ?? const [])) {
      if (e is Map) {
        final r = SubRule.fromJson(Map<String, dynamic>.from(e));
        if (r != null) rules.add(r);
      }
    }
    for (final e in (m['hits'] as List? ?? const [])) {
      if (e is Map) {
        final h = SubHit.fromJson(Map<String, dynamic>.from(e));
        if (h != null) hits.add(h);
      }
    }
  } catch (_) {
  }
  return (rules: rules, hits: hits);
}
