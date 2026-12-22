import 'dart:async';
import 'dart:typed_data';

import 'package:http/browser_client.dart';

Future<String> httpSend(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 20),
}) async {
  throw UnsupportedError('http-unsupported');
}

Future<Uint8List> httpGetBytes(
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final client = BrowserClient();
  try {
    final response = await client.get(uri, headers: headers).timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusError(response.statusCode, response.body);
    }
    return response.bodyBytes;
  } finally {
    client.close();
  }
}

Stream<String> httpSendLines(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 30),
}) async* {
  throw UnsupportedError('http-unsupported');
}

class HttpStatusError implements Exception {
  final int status;
  final String body;
  HttpStatusError(this.status, this.body);
  @override
  String toString() => 'HTTP $status';
}

Future<bool> httpAvailable() async => false;
