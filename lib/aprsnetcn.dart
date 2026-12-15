library;

import 'dart:convert';

import 'net/http_send.dart';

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

class AcnClient {
  AcnClient({required this.base});

  final String base;
  String _token = '';
  String _tokenFor = '';
  DateTime _expires = DateTime.fromMillisecondsSinceEpoch(0);

  static const Duration _ttl = Duration(hours: 11);

  bool _tokenOk(String account) =>
      _token.isNotEmpty &&
      _tokenFor == account.trim().toLowerCase() &&
      DateTime.now().isBefore(_expires);

  Future<void> login(String account, String password) async {
    final body = await httpSend(
      'POST',
      Uri.parse('$base/api/v1/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'account': account.trim(), 'password': password}),
      timeout: const Duration(seconds: 15),
    );
    final map = jsonDecode(body);
    final token = (map is Map) ? (map['token'] as String?) ?? '' : '';
    if (token.isEmpty) throw StateError('no-token');
    _token = token;
    _tokenFor = account.trim().toLowerCase();
    _expires = DateTime.now().add(_ttl);
  }

  Future<AcnInfo> info() async {
    final body = await httpSend(
      'GET',
      Uri.parse('$base/api/v1/version'),
      timeout: const Duration(seconds: 10),
    );
    final parsed = AcnInfo.fromJson(jsonDecode(body));
    if (parsed == null) throw StateError('no-info');
    return parsed;
  }

  Future<List<AcnStation>> stations({
    required String account,
    required String password,
    int hours = 24,
  }) async {
    if (!_tokenOk(account)) await login(account, password);
    final rows = await _get(account, password, hours);
    final out = <AcnStation>[];
    for (final row in rows) {
      final s = AcnStation.fromJson(row);
      if (s != null) out.add(s);
    }
    return out;
  }

  static const int _pageLimit = 2000;

  static const int _maxPages = 20;

  Future<List<Object?>> _get(
    String account,
    String password,
    int hours,
  ) async {
    final all = <Object?>[];
    for (var page = 0; page < _maxPages; page++) {
      final rows = await _getPage(account, password, hours, all.length);
      all.addAll(rows);
      if (rows.length < _pageLimit) break;
    }
    return all;
  }

  Future<List<Object?>> _getPage(
    String account,
    String password,
    int hours,
    int offset,
  ) async {
    final uri = Uri.parse('$base/api/v1/stations').replace(
      queryParameters: {
        'window': '${hours}h',
        'limit': '$_pageLimit',
        'offset': '$offset',
      },
    );
    Future<String> call() => httpSend(
          'GET',
          uri,
          headers: {'Authorization': 'Bearer $_token'},
          timeout: const Duration(seconds: 20),
        );
    String body;
    try {
      body = await call();
    } on HttpStatusError catch (e) {
      if (e.status != 401) rethrow;
      await login(account, password);
      body = await call();
    }
    final map = jsonDecode(body);
    final rows = (map is Map) ? map['stations'] : null;
    return rows is List ? rows : const <Object?>[];
  }
}
