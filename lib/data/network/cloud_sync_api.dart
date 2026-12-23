import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;

import '../../model/cloud_sync.dart';
import 'http_send.dart';

const int kSyncJsonOffloadBytes = 32 * 1024;
const int kSyncJsonOffloadItems = 64;

String _encodeSyncJsonTask(Object body) => jsonEncode(body);

Map<String, dynamic> _decodeSyncMapTask(String text) {
  final data = jsonDecode(text);
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return {};
}

bool _validateJsonTask(String text) {
  try {
    jsonDecode(text);
    return true;
  } catch (_) {
    return false;
  }
}

bool _validateJsonObjectTask(String text) {
  try {
    return jsonDecode(text) is Map;
  } catch (_) {
    return false;
  }
}

class SyncLogin {
  final String token;
  final String call;
  final String device;
  final DateTime? expires;

  const SyncLogin({
    required this.token,
    required this.call,
    required this.device,
    this.expires,
  });
}

class SyncApi {
  SyncApi({required this.base, this.token = ''});

  final String base;
  String token;

  static String baseFor(String server, int port) {
    var host = server.trim();
    if (host.isEmpty) return '';
    while (host.endsWith('/')) {
      host = host.substring(0, host.length - 1);
    }
    if (host.contains('://')) return host;
    final hasPort = RegExp(r':\d+$').hasMatch(host);
    return 'http://$host${hasPort ? '' : ':$port'}';
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$base$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Object? body,
    String? rawBody,
    bool offloadEncode = false,
    Map<String, String>? query,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (base.isEmpty) throw const SyncException('no-server');
    String? encodedBody;
    if (rawBody != null) {
      encodedBody = rawBody;
    } else if (body != null) {
      encodedBody = offloadEncode
          ? await compute(_encodeSyncJsonTask, body)
          : jsonEncode(body);
    }
    String text;
    try {
      text = await httpSend(
        method,
        _uri(path, query),
        headers: _headers,
        body: encodedBody,
        timeout: timeout,
      );
    } on HttpStatusError catch (error) {
      throw SyncException(_codeOf(error), error.body);
    } catch (error) {
      throw SyncException('network', '$error');
    }
    if (text.trim().isEmpty) return {};
    try {
      return text.length >= kSyncJsonOffloadBytes
          ? await compute(_decodeSyncMapTask, text)
          : _decodeSyncMapTask(text);
    } catch (error) {
      throw SyncException('bad-response', '$error');
    }
  }

  String _codeOf(HttpStatusError error) {
    try {
      final data = jsonDecode(error.body);
      if (data is Map && data['error'] is String) {
        final code = data['error'] as String;
        final reason = data['reason'];
        return reason is String && reason.isNotEmpty ? '$code:$reason' : code;
      }
    } catch (_) {}
    if (error.status == 401) return 'unauthorized';
    if (error.status == 403) return 'forbidden';
    if (error.status == 404) return 'missing';
    if (error.status == 429) return 'rate-limited';
    return 'http-${error.status}';
  }

  Future<SyncLogin> login({
    required String account,
    required String password,
    required String device,
    String ver = '',
    String platform = '',
    String abi = '',
  }) async {
    final data = await _call('POST', '/api/v1/sync/login', body: {
      'account': account,
      'password': password,
      'device': {
        'id': device,
        'ver': ver,
        'platform': platform,
        'abi': abi,
      },
    });
    final issued = (data['token'] as String?) ?? '';
    if (issued.isEmpty) throw const SyncException('bad-response');
    token = issued;
    return SyncLogin(
      token: issued,
      call: (data['call'] as String?) ?? '',
      device: (data['device'] as String?) ?? '',
      expires: DateTime.tryParse((data['expires'] as String?) ?? ''),
    );
  }

  Future<Map<String, dynamic>> state() => _call('GET', '/api/v1/sync/state');

  Future<void> logout() => _call('POST', '/api/v1/sync/logout');

  Future<int> pushMessages(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) return 0;
    final data = await _call(
      'POST',
      '/api/v1/sync/messages',
      body: {'items': items},
      offloadEncode: items.length >= kSyncJsonOffloadItems,
    );
    return (data['added'] as num?)?.toInt() ?? 0;
  }

  Future<List<Map<String, dynamic>>> pullMessages(int since) async {
    const page = 1000;
    const most = 20000;
    final out = <Map<String, dynamic>>[];
    var offset = 0;
    while (offset < most) {
      final data = await _call('GET', '/api/v1/sync/messages', query: {
        'since': '$since',
        'limit': '$page',
        'offset': '$offset',
      });
      final rows = (data['messages'] as List?) ?? const [];
      for (final row in rows) {
        if (row is Map) out.add(Map<String, dynamic>.from(row));
      }
      if (rows.length < page) break;
      offset += rows.length;
    }
    return out;
  }

  Future<int> pushTrack(String day, List<Map<String, dynamic>> points) async {
    final data = await _call(
      'PUT',
      '/api/v1/sync/tracks/$day',
      body: {'points': points},
      offloadEncode: points.length >= kSyncJsonOffloadItems,
    );
    return (data['points'] as num?)?.toInt() ?? 0;
  }

  Future<List<Map<String, dynamic>>> trackDays() async {
    final data = await _call('GET', '/api/v1/sync/tracks');
    final rows = (data['days'] as List?) ?? const [];
    return [
      for (final row in rows)
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  Future<List<Map<String, dynamic>>> pullTrack(String day) async {
    try {
      final data = await _call('GET', '/api/v1/sync/tracks/$day');
      final rows = (data['points'] as List?) ?? const [];
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    } on SyncException catch (error) {
      if (error.code == 'missing') return const [];
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> backups() async {
    final data = await _call('GET', '/api/v1/sync/backup');
    final rows = (data['backups'] as List?) ?? const [];
    return [
      for (final row in rows)
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  Future<String> pushBackup(String text, String label) async {
    final valid = text.length >= kSyncJsonOffloadBytes
        ? await compute(_validateJsonTask, text)
        : _validateJsonTask(text);
    if (!valid) {
      throw const SyncException('bad-backup');
    }
    final data = await _call(
      'PUT',
      '/api/v1/sync/backup',
      rawBody: text,
      query: {'label': label},
      timeout: const Duration(seconds: 60),
    );
    final info = data['backup'];
    return info is Map ? ((info['id'] as String?) ?? '') : '';
  }

  Future<Map<String, dynamic>> pullBackup(String id) =>
      _call('GET', '/api/v1/sync/backup/$id',
          timeout: const Duration(seconds: 60));

  Future<String> pullBackupJson(String id) async {
    if (base.isEmpty) throw const SyncException('no-server');
    String text;
    try {
      text = await httpSend(
        'GET',
        _uri('/api/v1/sync/backup/$id'),
        headers: _headers,
        timeout: const Duration(seconds: 60),
      );
    } on HttpStatusError catch (error) {
      throw SyncException(_codeOf(error), error.body);
    } catch (error) {
      throw SyncException('network', '$error');
    }
    if (text.trim().isEmpty) return '{}';
    final valid = text.length >= kSyncJsonOffloadBytes
        ? await compute(_validateJsonObjectTask, text)
        : _validateJsonObjectTask(text);
    if (!valid) throw const SyncException('bad-response');
    return text;
  }

  Future<int> clearAll() async {
    final data = await _call('DELETE', '/api/v1/sync');
    return (data['removed'] as num?)?.toInt() ?? 0;
  }

  Future<void> dropDevice(String device) =>
      _call('DELETE', '/api/v1/sync/devices/$device');
}
