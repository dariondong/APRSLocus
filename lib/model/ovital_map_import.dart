import 'dart:convert';

import 'package:gbk_codec/gbk_codec.dart';

import 'custom_map_source.dart';

CustomMapSource importOvitalMap(String text) {
  final qr = text.trim();
  final queryStart = qr.indexOf('?');
  if (qr.length > 12000 ||
      queryStart < 0 ||
      !const {
        'ovobj',
        'ovobj://',
      }.contains(qr.substring(0, queryStart).toLowerCase())) {
    throw CustomMapError.qr;
  }
  try {
    final fields = <String, String>{};
    for (final field in qr.substring(queryStart + 1).split('&')) {
      if (field.isEmpty) continue;
      final eq = field.indexOf('=');
      if (eq <= 0) throw CustomMapError.qr;
      final key = field.substring(0, eq);
      if (fields.containsKey(key)) throw CustomMapError.qr;
      fields[key] = Uri.decodeComponent(field.substring(eq + 1));
    }
    if (fields['t'] != '37' || (fields['mt'] ?? '1') != '1') {
      throw CustomMapError.qr;
    }

    final name = _decodeField(fields['na']);
    final host = _decodeField(fields['hn']);
    final template = _decodeField(fields['ul']).trim();
    final port = _number(fields, 'pt', 0);
    final escaped = template.toLowerCase();
    final isGeographic = RegExp(
      r'[?&](?:tilematrixset=c|t=[a-z]+_c)(?:&|$)|_c/wmts(?:\?|/|$)',
    ).hasMatch(escaped);
    final coord = _number(fields, 'po', 0);
    final china = _number(fields, 'pn', 0);
    if ((coord != 0 && coord != 1 && !isGeographic) ||
        (china != 0 && china != 1) ||
        (china == 1 && isGeographic) ||
        port < 0 ||
        port > 65535) {
      throw CustomMapError.qr;
    }
    final projection = isGeographic
        ? CustomMapProjection.geographic
        : china == 1
        ? CustomMapProjection.chinaMercator
        : CustomMapProjection.mercator;
    final service = host.isEmpty || CustomMapSource.hasUrlScheme(template)
        ? ''
        : _serviceUrl(host, port);
    final hasServerPart = RegExp(r'\{\$?(serverpart|s)\}')
        .hasMatch('$service$template');
    final usesTencentTileGrid =
        RegExp(
          r'^https?://[^/?#]*\.map\.gtimg\.com(?:[:/]|$)',
          caseSensitive: false,
        ).hasMatch('$service$template') &&
        RegExp(r'/(sateTiles/|realtimerender\?)').hasMatch(template);
    return CustomMapSource(
      name: name,
      service: service,
      template: usesTencentTileGrid
          ? template.replaceAllMapped(
              RegExp(r'\{\$?y((?:/\d+)?)\}'),
              (match) => '{-y${match[1]}}',
            )
          : template,
      serverParts: hasServerPart ? _hostRange(fields) : '',
      projection: projection,
      tileSize: _number(fields, 'ms', 256),
      maxZoom: _number(fields, 'ml', 19),
    );
  } on FormatException {
    throw CustomMapError.qr;
  } on ArgumentError {
    throw CustomMapError.qr;
  }
}

int _number(Map<String, String> fields, String key, int fallback) =>
    fields[key] == null ? fallback : int.parse(fields[key]!);

String _decodeField(String? value) {
  if (value == null || value.isEmpty) return '';
  final standard = value.replaceAll('-', '/').replaceAll('_', '+');
  final bytes = base64.decode(base64.normalize(standard));
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return gbk_bytes.decode(bytes);
  }
}

String _serviceUrl(String host, int port) {
  final origin = CustomMapSource.hasUrlScheme(host)
      ? host
      : '${port == 443 ? 'https' : 'http'}://$host';
  if (port == 0) return origin;
  final authorityEnd = origin.indexOf('/', origin.indexOf('://') + 3);
  final authority = authorityEnd < 0
      ? origin
      : origin.substring(0, authorityEnd);
  final suffix = authorityEnd < 0 ? '' : origin.substring(authorityEnd);
  final hasPort = RegExp(r':\d+$').hasMatch(authority);
  return hasPort ? origin : '$authority:$port$suffix';
}

String _hostRange(Map<String, String> fields) {
  final first = _number(fields, 'hs', 0);
  final last = _number(fields, 'he', first);
  bool isLetter(int value) =>
      (value >= 65 && value <= 90) || (value >= 97 && value <= 122);
  if (first >= 0 && last <= 999 && last >= first && last - first < 32) {
    if (isLetter(first) && isLetter(last)) {
      return '${String.fromCharCode(first)}-${String.fromCharCode(last)}';
    }
    return '$first-$last';
  }
  throw CustomMapError.serverParts;
}
