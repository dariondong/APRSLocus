import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

Future<String> httpSend(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final m = method.toUpperCase();
    final req = await client.openUrl(m, uri);
    req.headers.set(HttpHeaders.userAgentHeader, 'APRSLocus');
    headers?.forEach((k, v) => req.headers.set(k, v));
    if (body != null && m != 'GET' && m != 'HEAD') {
      final bytes = utf8.encode(body);
      req.headers.contentLength = bytes.length;
      req.add(bytes);
    }
    final resp = await req.close().timeout(timeout);
    final text =
        await resp.transform(utf8.decoder).join().timeout(timeout);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw HttpStatusError(resp.statusCode, text);
    }
    return text;
  } finally {
    try {
      client.close(force: true);
    } catch (_) {}
  }
}

Stream<String> httpSendLines(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 30),
}) async* {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final m = method.toUpperCase();
    final req = await client.openUrl(m, uri);
    req.headers.set(HttpHeaders.userAgentHeader, 'APRSLocus');
    headers?.forEach((k, v) => req.headers.set(k, v));
    if (body != null && m != 'GET' && m != 'HEAD') {
      final bytes = utf8.encode(body);
      req.headers.contentLength = bytes.length;
      req.add(bytes);
    }
    final resp = await req.close().timeout(timeout);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      String err = '';
      try {
        err = await resp.transform(utf8.decoder).join().timeout(timeout);
      } catch (_) {}
      throw HttpStatusError(resp.statusCode, err);
    }
    yield* resp
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .timeout(timeout);
  } finally {
    try {
      client.close(force: true);
    } catch (_) {}
  }
}

class HttpStatusError implements Exception {
  final int status;
  final String body;
  HttpStatusError(this.status, this.body);
  @override
  String toString() => 'HTTP $status';
}

Future<Uint8List> httpGetBytes(
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final req = await _tileConn.getUrl(uri);
  req.headers.set(HttpHeaders.userAgentHeader, 'APRSLocus');
  headers?.forEach((k, v) => req.headers.set(k, v));
  final resp = await req.close().timeout(timeout);
  if (resp.statusCode < 200 || resp.statusCode >= 300) {
    String body = '';
    try {
      body = await resp.transform(utf8.decoder).join().timeout(timeout);
    } catch (_) {}
    throw HttpStatusError(resp.statusCode, body);
  }
  final bytes = <int>[];
  await for (final chunk in resp) {
    bytes.addAll(chunk);
  }
  return Uint8List.fromList(bytes);
}

HttpClient? _tileClient;

HttpClient get _tileConn {
  var c = _tileClient;
  if (c == null) {
    c = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..idleTimeout = const Duration(seconds: 15)
      ..maxConnectionsPerHost = 8;
    _tileClient = c;
  }
  return c;
}

Future<bool> httpAvailable() async => true;
