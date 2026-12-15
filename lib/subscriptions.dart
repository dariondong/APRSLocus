import 'dart:convert';

import 'model/packet.dart';

enum SubKind { station, digi, keyword }

enum SubRole { source, path }

enum SubPacket { all, beacon, message }

String subRoleName(SubRole r) => r == SubRole.source ? 'source' : 'path';

SubRole? subRoleOf(String s) => switch (s) {
      'source' => SubRole.source,
      'path' => SubRole.path,
      _ => null,
    };

String subPacketName(SubPacket p) => switch (p) {
      SubPacket.all => 'all',
      SubPacket.beacon => 'beacon',
      SubPacket.message => 'message',
    };

SubPacket? subPacketOf(String s) => switch (s) {
      'all' => SubPacket.all,
      'beacon' => SubPacket.beacon,
      'message' => SubPacket.message,
      _ => null,
    };

String subKindName(SubKind k) => switch (k) {
      SubKind.station => 'station',
      SubKind.digi => 'digi',
      SubKind.keyword => 'keyword',
    };

SubKind? subKindOf(String s) {
  for (final k in SubKind.values) {
    if (subKindName(k) == s) return k;
  }
  return null;
}

class SubRule {
  final String id;
  final SubKind kind;

  final String value;

  bool asSource;

  bool asPath;

  SubPacket packet;
  bool enabled;
  int hits;
  final DateTime createdAt;

  SubRule({
    required this.id,
    required this.kind,
    required this.value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
    this.enabled = true,
    this.hits = 0,
    DateTime? createdAt,
  })  : asSource = asSource ?? kind != SubKind.digi,
        asPath = asPath ?? kind == SubKind.digi,
        packet = packet ?? SubPacket.all,
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': subKindName(kind),
        'value': value,
        'asSource': asSource,
        'asPath': asPath,
        'packet': subPacketName(packet),
        'enabled': enabled,
        'hits': hits,
        'at': createdAt.millisecondsSinceEpoch,
      };

  static SubRule? fromJson(Map<String, dynamic> j) {
    final kind = subKindOf('${j['kind']}');
    final value = '${j['value'] ?? ''}'.trim();
    final id = '${j['id'] ?? ''}';
    if (kind == null || value.isEmpty || id.isEmpty) return null;
    final at = j['at'];
    final src = j['asSource'];
    final path = j['asPath'];
    return SubRule(
      id: id,
      kind: kind,
      value: value,
      asSource: src is bool ? src : null,
      asPath: path is bool ? path : null,
      packet: j['packet'] is String ? subPacketOf('${j['packet']}') : null,
      enabled: j['enabled'] != false,
      hits: (j['hits'] as num?)?.toInt() ?? 0,
      createdAt: at is int
          ? DateTime.fromMillisecondsSinceEpoch(at)
          : DateTime.now(),
    );
  }
}

class SubHit {
  final String ruleId;
  final String call;
  final String raw;
  final String? info;
  final DateTime time;

  final SubRole? role;

  final String packet;
  SubHit({
    required this.ruleId,
    required this.call,
    required this.raw,
    this.info,
    required this.time,
    this.role,
    this.packet = 'other',
  });

  Map<String, dynamic> toJson() => {
        'rule': ruleId,
        'call': call,
        'raw': raw,
        if (info != null) 'info': info,
        if (role != null) 'role': subRoleName(role!),
        if (packet != 'other') 'packet': packet,
        'at': time.millisecondsSinceEpoch,
      };

  static SubHit? fromJson(Map<String, dynamic> j) {
    final raw = '${j['raw'] ?? ''}';
    if (raw.isEmpty) return null;
    return SubHit(
      ruleId: '${j['rule'] ?? ''}',
      call: '${j['call'] ?? ''}',
      raw: raw,
      info: j['info'] == null ? null : '${j['info']}',
      role: j['role'] == null ? null : subRoleOf('${j['role']}'),
      packet: '${j['packet'] ?? 'other'}',
      time: DateTime.fromMillisecondsSinceEpoch(
          (j['at'] as num?)?.toInt() ?? 0),
    );
  }
}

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
