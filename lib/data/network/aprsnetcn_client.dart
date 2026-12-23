import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;

import '../../model/acn.dart';
import 'http_send.dart';

({int rawCount, List<AcnStation> stations}) _decodeAcnPageTask(String body) {
  final map = jsonDecode(body);
  final rows = (map is Map) ? map['stations'] : null;
  if (rows is! List) {
    return (rawCount: 0, stations: const <AcnStation>[]);
  }
  final out = <AcnStation>[];
  for (final row in rows) {
    final s = AcnStation.fromJson(row);
    if (s != null) out.add(s);
  }
  return (rawCount: rows.length, stations: out);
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
    return _get(account, password, hours);
  }

  static const int _pageLimit = 2000;

  static const int _maxPages = 20;

  Future<List<AcnStation>> _get(
    String account,
    String password,
    int hours,
  ) async {
    final all = <AcnStation>[];
    var offset = 0;
    for (var page = 0; page < _maxPages; page++) {
      final result = await _getPage(account, password, hours, offset);
      all.addAll(result.stations);
      offset += result.rawCount;
      if (result.rawCount < _pageLimit) break;
    }
    return all;
  }

  Future<({int rawCount, List<AcnStation> stations})> _getPage(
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
    return compute(_decodeAcnPageTask, body);
  }
}
