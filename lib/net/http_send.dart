import 'dart:typed_data';

import 'http_send_io.dart'
    if (dart.library.html) 'http_send_web.dart' as impl;

export 'http_send_io.dart'
    if (dart.library.html) 'http_send_web.dart'
    show HttpStatusError, httpAvailable;

Future<String> httpSend(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 20),
}) =>
    impl.httpSend(method, uri, headers: headers, body: body, timeout: timeout);

Stream<String> httpSendLines(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout = const Duration(seconds: 30),
}) =>
    impl.httpSendLines(method, uri,
        headers: headers, body: body, timeout: timeout);

Future<Uint8List> httpGetBytes(
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = const Duration(seconds: 20),
}) =>
    impl.httpGetBytes(uri, headers: headers, timeout: timeout);

Future<bool> isHttpAvailable() => impl.httpAvailable();
