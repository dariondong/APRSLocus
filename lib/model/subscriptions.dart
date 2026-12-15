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
