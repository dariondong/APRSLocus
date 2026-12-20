import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../model/hf_state.dart';

class HfCenter {
  HfCenter._();
  static final HfCenter instance = HfCenter._();

  final ValueNotifier<int> version = ValueNotifier<int>(0);

  HfNow? now;
  bool loading = false;
  int errorCode = 0;

  DateTime? _fetchedAt;
  bool _busy = false;

  bool get hasData => now != null;

  bool get fresh {
    final at = _fetchedAt;
    if (at == null || now == null) return false;
    return DateTime.now().difference(at) < kHfTtl;
  }

  Future<void> load({bool force = false}) async {
    if (_busy) return;
    if (!force && fresh) return;
    _busy = true;
    loading = true;
    version.value++;
    try {
      final xml = await _fetch(kHamQslUrl);
      final parsed = parseHamQsl(xml);
      if (parsed != null) {
        now = parsed;
        errorCode = 0;
        _fetchedAt = DateTime.now();
      } else {
        errorCode = 1;
      }
    } catch (_) {
      errorCode = 2;
    } finally {
      _busy = false;
      loading = false;
      version.value++;
    }
  }

  Future<String> _fetch(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSLocus');
      final res = await req.close().timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final bytes = await res
          .fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk))
          .timeout(const Duration(seconds: 15));
      return utf8.decode(bytes, allowMalformed: true);
    } finally {
      client.close(force: true);
    }
  }
}
