import 'dart:convert';
import 'dart:io';

const bool supported = true;

Future<String> httpGetText(String url) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..userAgent = 'Mozilla/5.0';
  try {
    final req = await client.getUrl(Uri.parse(url));
    req
      ..followRedirects = true
      ..maxRedirects = 5;
    req.headers.set(HttpHeaders.acceptHeader, 'text/html');
    final res = await req.close().timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw HttpException('HTTP ${res.statusCode}');
    }
    return await res.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}
