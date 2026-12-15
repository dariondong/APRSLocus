
import 'dart:convert';
import 'dart:io';

const String pinnedHost = '47.104.251.69';

const String _pinnedCertPem = '''
-----BEGIN CERTIFICATE-----
MIIB0DCCAXWgAwIBAgIUJUr75FpS/of9KNqwtgWXQdkL39QwCgYIKoZIzj0EAwIw
GDEWMBQGA1UEAwwNNDcuMTA0LjI1MS42OTAeFw0yNjEwMDkxODE4MjdaFw0zNjEw
MDYxODE4MjdaMBgxFjAUBgNVBAMMDTQ3LjEwNC4yNTEuNjkwWTATBgcqhkjOPQIB
BggqhkjOPQMBBwNCAARGzwlVC/tNdb/vm5Sp0BoEPS3TDAo6ZSueyJdOtG5I//VN
TlOvs0J9Ai4fJqoNM0x/sM0KI/xEJvAjDgg4NPK9o4GcMIGZMB0GA1UdDgQWBBRd
ydYP/P8FNqVhGKAjKT36xe/YvTAfBgNVHSMEGDAWgBRdydYP/P8FNqVhGKAjKT36
xe/YvTAkBgNVHREEHTAbhwQvaPtFghNhcHJzbG9jdXNsaW5rLmxvY2FsMAwGA1Ud
EwEB/wQCMAAwDgYDVR0PAQH/BAQDAgWgMBMGA1UdJQQMMAoGCCsGAQUFBwMBMAoG
CCqGSM49BAMCA0kAMEYCIQDMjDVSkANuhexc+GYVLprLLxDNqWAZRwqB4T4WNy4U
wQIhANeOEHd4LwWuoKPNcgeTHgWAObjr/90Wa0+mpSJl3nip
-----END CERTIFICATE-----
''';

SecurityContext? _pinnedContext;

SecurityContext get _pinned {
  final cached = _pinnedContext;
  if (cached != null) return cached;
  final ctx = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(utf8.encode(_pinnedCertPem));
  _pinnedContext = ctx;
  return ctx;
}

bool isPinnedHost(String url) {
  final host = Uri.tryParse(url)?.host;
  return host == pinnedHost;
}

SecurityContext? pinnedContextFor(String url) => isPinnedHost(url) ? _pinned : null;

HttpClient pinnedHttpClientFor(String url) => HttpClient(context: pinnedContextFor(url));
