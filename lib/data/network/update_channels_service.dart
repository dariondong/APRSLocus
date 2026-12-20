import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../model/update_channel.dart';

const String kUpdateChannelsUrl =
    'https://aprslocus.theez.top/assets/update_channels.json';

Future<String?> fetchUpdateChannelsJson({
  required String userAgent,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client
        .getUrl(Uri.parse(kUpdateChannelsUrl))
        .timeout(timeout);
    req.headers.set(HttpHeaders.userAgentHeader, userAgent);
    final resp = await req.close().timeout(timeout);
    if (resp.statusCode != 200) return null;
    return await resp.transform(utf8.decoder).join().timeout(timeout);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
