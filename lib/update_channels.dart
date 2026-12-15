import 'dart:async';
import 'dart:convert';
import 'dart:io';

class UpdateChannel {
  final String id;

  final String name;

  final String base;

  final String host;

  final String icon;

  final String hint;

  const UpdateChannel({
    required this.id,
    required this.name,
    required this.base,
    this.host = '',
    this.icon = '',
    this.hint = '',
  });

  String get displayHost => host.isEmpty ? (Uri.tryParse(base)?.host ?? '') : host;
}

const List<UpdateChannel> kFallbackChannels = [
  UpdateChannel(
    id: 'github',
    name: 'GitHub',
    base: 'https://api.github.com/repos',
    host: 'api.github.com',
    icon: 'public',
  ),
  UpdateChannel(
    id: 'gitcode',
    name: 'GitCode',
    base: 'https://api.gitcode.com/api/v5/repos',
    host: 'api.gitcode.com',
    icon: 'cloud',
  ),
  UpdateChannel(
    id: 'qingling',
    name: 'Qingling',
    base: 'https://47.104.251.69/v1/repos',
    host: '47.104.251.69',
    icon: 'server',
    hint: 'qingling',
  ),
  UpdateChannel(
    id: 'aliyun',
    name: 'Aliyun OSS',
    base: 'https://aprslocus.oss-cn-guangzhou.aliyuncs.com',
    host: 'aprslocus.oss-cn-guangzhou.aliyuncs.com',
    icon: 'cloud_done',
  ),
  UpdateChannel(
    id: 'aliyun_hk',
    name: 'Aliyun OSS（香港）',
    base: 'https://aprslocushk.oss.theez.top',
    host: 'aprslocushk.oss.theez.top',
    icon: 'cloud_done',
  ),
];

const String kFallbackChannelId = 'github';

const int kMaxChannels = 8;

class UpdateChannelConfig {
  final List<UpdateChannel> channels;

  final String defaultId;

  const UpdateChannelConfig(this.channels, this.defaultId);

  static const UpdateChannelConfig fallback =
      UpdateChannelConfig(kFallbackChannels, kFallbackChannelId);

  UpdateChannel? byId(String id) {
    for (final c in channels) {
      if (c.id == id) return c;
    }
    return null;
  }

  String get resolvedDefault =>
      byId(defaultId) != null ? defaultId : channels.first.id;

  static UpdateChannelConfig parse(String? text) {
    if (text == null || text.trim().isEmpty) return fallback;
    try {
      final data = jsonDecode(text);
      final list = parseChannelList(data);
      if (list == null) return fallback;
      var d = '';
      if (data is Map) d = (data['default'] ?? '').toString().trim();
      if (!list.any((c) => c.id == d)) d = list.first.id;
      return UpdateChannelConfig(list, d);
    } catch (_) {
      return fallback;
    }
  }
}

List<UpdateChannel>? parseChannelList(Object? data) {
  if (data is! Map) return null;
  final raw = data['channels'];
  if (raw is! List) return null;
  final out = <UpdateChannel>[];
  for (final e in raw) {
    if (e is! Map) continue;
    final id = (e['id'] ?? '').toString().trim();
    final base = (e['base'] ?? '').toString().trim().replaceAll(RegExp(r'/+$'), '');
    if (id.isEmpty || id.length > 24) continue;
    final uri = Uri.tryParse(base);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) continue;
    if (out.any((c) => c.id == id)) continue;
    final name = (e['name'] ?? '').toString().trim();
    final host = (e['host'] ?? '').toString().trim();
    out.add(UpdateChannel(
      id: id,
      name: name.isEmpty ? id : name,
      base: base,
      host: host.isEmpty ? uri.host : host,
      icon: (e['icon'] ?? '').toString().trim(),
      hint: (e['hint'] ?? '').toString().trim(),
    ));
    if (out.length >= kMaxChannels) break;
  }
  return out.isEmpty ? null : out;
}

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
