import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../model/strong_notice.dart';

Future<String?> fetchStrongNoticeJson({
  required String userAgent,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client
        .getUrl(Uri.parse(StrongNotice.url))
        .timeout(timeout);
    req.headers.set(HttpHeaders.userAgentHeader, userAgent);
    req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    final resp = await req.close().timeout(timeout);
    if (resp.statusCode != 200) {
      await resp.drain<void>();
      return null;
    }
    return await resp.transform(utf8.decoder).join().timeout(timeout);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
