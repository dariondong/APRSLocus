const String kAcnServerHost = '8.138.199.11';

const int kAcnServerPort = 14580;

const int kAcnHttpPort = 8899;

String acnHttpBaseHost(String host, int port) {
  final h = host.trim();
  if (h.isEmpty) return '';
  return 'http://$h:$port';
}

class AcnStation {
  final String call;
  final double lat;
  final double lng;
  final String symbolTable;
  final String symbol;
  final double? speed;
  final double? course;
  final double? alt;
  final String comment;
  final DateTime lastSeen;
  final int packets;

  const AcnStation({
    required this.call,
    required this.lat,
    required this.lng,
    required this.symbolTable,
    required this.symbol,
    required this.speed,
    required this.course,
    required this.alt,
    required this.comment,
    required this.lastSeen,
    required this.packets,
  });

  static AcnStation? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final call = (raw['call'] as String?)?.trim().toUpperCase() ?? '';
    if (call.isEmpty) return null;
    final lat = _num(raw['lat']);
    final lng = _num(raw['lon']);
    final at = _parseBeijing((raw['last_seen'] as String?) ?? '');
    if (lat == null || lng == null || at == null) return null;
    final sym = raw['symbol'];
    var table = '/';
    var code = '/';
    if (sym is Map) {
      table = (sym['table'] as String?) ?? '/';
      code = (sym['code'] as String?) ?? '/';
    }
    return AcnStation(
      call: call,
      lat: lat,
      lng: lng,
      symbolTable: table,
      symbol: code,
      speed: _num(raw['speed']),
      course: _num(raw['course']),
      alt: _num(raw['alt']),
      comment: (raw['comment'] as String?) ?? '',
      lastSeen: at,
      packets: (raw['packets'] as num?)?.toInt() ?? 0,
    );
  }

  static double? _num(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static final RegExp _zoneTail = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

  static DateTime? _parseBeijing(String text) {
    final s = text.trim();
    if (s.isEmpty) return null;
    final filled = _zoneTail.hasMatch(s) ? s : '$s+08:00';
    return DateTime.tryParse(filled)?.toLocal();
  }
}

class AcnInfo {
  final String proto;
  final int retentionHours;
  final String passcodeMode;
  final int whitelistMaxAgeHours;
  final String defaultFilter;
  final List<String> filters;

  const AcnInfo({
    required this.proto,
    required this.retentionHours,
    required this.passcodeMode,
    required this.whitelistMaxAgeHours,
    required this.defaultFilter,
    required this.filters,
  });

  bool get feedAll => defaultFilter == 'all';

  static AcnInfo? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final proto = (raw['proto'] as String?)?.trim() ?? '';
    if (proto.isEmpty) return null;
    final list = raw['filters'];
    return AcnInfo(
      proto: proto,
      retentionHours: (raw['retention_hours'] as num?)?.toInt() ?? 24,
      passcodeMode: (raw['passcode_mode'] as String?) ?? '',
      whitelistMaxAgeHours:
          (raw['whitelist_max_age_hours'] as num?)?.toInt() ?? 0,
      defaultFilter: (raw['default_filter'] as String?) ?? '',
      filters: [
        if (list is List)
          for (final item in list) '$item',
      ],
    );
  }
}

class AcnSyncResult {
  final int added;
  final int total;
  final String? error;

  const AcnSyncResult({required this.added, required this.total, this.error});

  bool get ok => error == null;

  @override
  String toString() =>
      ok ? '同步 $total 台，新增 $added' : '同步失败：$error';
}
