import 'dart:math';

import '../utils/map_math.dart';

enum CustomMapProjection { mercator, chinaMercator, geographic }

enum CustomMapError implements Exception {
  name,
  template,
  serverParts,
  zoom,
  qr,
}

class CustomMapSource {
  CustomMapSource._({
    required this.name,
    required this.template,
    required this.projection,
    required this.serverParts,
    required this.tileSize,
    required this.maxZoom,
    required this.cacheId,
  });

  factory CustomMapSource({
    required String name,
    required String template,
    String service = '',
    String serverParts = '',
    CustomMapProjection projection = CustomMapProjection.mercator,
    int tileSize = 256,
    int maxZoom = 19,
  }) {
    final title = name.trim();
    if (title.isEmpty) throw CustomMapError.name;
    var url = template.trim();
    final origin = service.trim().replaceFirst(RegExp(r'/+$'), '');
    if (origin.isNotEmpty && !hasUrlScheme(url) && !url.startsWith('//')) {
      final base = hasUrlScheme(origin) ? origin : 'https://$origin';
      url = '$base/${url.replaceFirst(RegExp(r'^/'), '')}';
    }
    url = url.replaceAllMapped(_placeholder, (match) => '{${match[1]}}');
    if (tileSize == 512) {
      url = url
          .replaceAll('{x/2}', '{x}')
          .replaceAll('{y/2}', '{y}')
          .replaceAll('{-y/2}', '{-y}')
          .replaceAll('{z-1}', '{z}');
    }
    final slots = _placeholder.allMatches(url).map((match) => match[1]!);
    if (!slots.any((slot) => slot == 'x' || slot.startsWith('x/')) ||
        !slots.contains('z') ||
        (!slots.contains('y') && !slots.contains('-y')) ||
        RegExp(r'\s').hasMatch(url)) {
      throw CustomMapError.template;
    }
    final parts = _parseServerParts(serverParts);
    if ((url.contains('{serverpart}') || url.contains('{s}')) &&
        parts.isEmpty) {
      throw CustomMapError.serverParts;
    }
    final minZoom = projection == CustomMapProjection.geographic ? 1 : 0;
    if (maxZoom < minZoom || maxZoom > 24) throw CustomMapError.zoom;
    if (tileSize != 256 && tileSize != 512) throw CustomMapError.template;
    final random = Random.secure();
    final source = CustomMapSource._(
      name: title,
      template: url,
      projection: projection,
      serverParts: List.unmodifiable(parts),
      tileSize: tileSize,
      maxZoom: maxZoom,
      cacheId: List.generate(
        12,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
    );
    final probe = source.tileUri(0, 0, minZoom);
    if (probe == null) throw CustomMapError.template;
    return source;
  }

  static final _placeholder = RegExp(
    r'\{\$?(x(?:/[1-9]\d{0,3})?|-?y(?:/[1-9]\d{0,3})?|z|z-1|s|serverpart)\}',
  );
  static final _serverPart = RegExp(r'^[A-Za-z0-9-]{1,32}$');
  static final _cacheId = RegExp(r'^[a-f0-9]{24}$');
  static final _urlScheme = RegExp(
    r'^[a-z][a-z0-9+.-]*://',
    caseSensitive: false,
  );

  static bool hasUrlScheme(String url) => _urlScheme.hasMatch(url);

  final String name;
  final String template;
  final CustomMapProjection projection;
  final List<String> serverParts;
  final int tileSize;
  final int maxZoom;
  final String cacheId;

  String get cacheSource => 'custom_$cacheId';
  bool sameDefinition(CustomMapSource other) =>
      name == other.name &&
      template == other.template &&
      projection == other.projection &&
      serverParts.join(',') == other.serverParts.join(',') &&
      tileSize == other.tileSize &&
      maxZoom == other.maxZoom;

  String get ovitalTemplate =>
      template.replaceAllMapped(_placeholder, (match) => '{\$${match[1]}}');

  MapType get mapType => switch (projection) {
    CustomMapProjection.mercator => MapType.customMercator,
    CustomMapProjection.chinaMercator => MapType.customGcj,
    CustomMapProjection.geographic => MapType.customGeographic,
  };

  int get minZoom => projection == CustomMapProjection.geographic ? 1 : 0;

  int tileLevel(int displayLevel) =>
      (displayLevel - (tileSize == 512 ? 1 : 0)).clamp(minZoom, maxZoom);

  int rowsAt(int zoom) =>
      1 << (projection == CustomMapProjection.geographic ? zoom - 1 : zoom);

  Uri? tileUri(int x, int y, int z) {
    if (z < minZoom ||
        z > maxZoom ||
        x < 0 ||
        x >= (1 << z) ||
        y < 0 ||
        y >= rowsAt(z)) {
      return null;
    }
    final part = serverParts.isEmpty
        ? ''
        : serverParts[(x + y) % serverParts.length];
    final url = template.replaceAllMapped(_placeholder, (match) {
      final slot = match[1]!;
      final division = slot.indexOf('/');
      if (division != -1) {
        final value = switch (slot[0]) {
          'x' => x,
          '-' => rowsAt(z) - 1 - y,
          _ => y,
        };
        return '${value ~/ int.parse(slot.substring(division + 1))}';
      }
      return switch (slot) {
        'z' => '$z',
        'z-1' => '${z - 1}',
        'x' => '$x',
        'y' => '$y',
        '-y' => '${rowsAt(z) - 1 - y}',
        _ => part,
      };
    });
    if (url.contains('{') || url.contains('}')) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment ||
        uri.port < 1 ||
        uri.port > 65535) {
      return null;
    }
    return uri;
  }

  static List<String> _parseServerParts(String input) {
    if (input.trim().isEmpty) return const [];
    final text = input.trim().replaceAll('至', '-');
    final numbers = RegExp(r'^(\d{1,3})-(\d{1,3})$').firstMatch(text);
    final letters = RegExp(r'^([a-z])-([a-z])$|^([A-Z])-([A-Z])$')
        .firstMatch(text);
    if (numbers != null || letters != null) {
      final first = numbers != null
          ? int.parse(numbers[1]!)
          : (letters![1] ?? letters[3]!).codeUnitAt(0);
      final last = numbers != null
          ? int.parse(numbers[2]!)
          : (letters![2] ?? letters[4]!).codeUnitAt(0);
      if (last < first || last - first >= 32) throw CustomMapError.serverParts;
      return [
        for (var value = first; value <= last; value++)
          numbers != null ? '$value' : String.fromCharCode(value),
      ];
    }
    final parts = text.split(RegExp(r'[,，\s]+'));
    if (parts.length > 32 || parts.any((part) => !_serverPart.hasMatch(part))) {
      throw CustomMapError.serverParts;
    }
    return parts;
  }

  Map<String, Object> toJson() => {
    'name': name,
    'template': template,
    'projection': projection.name,
    'serverParts': serverParts.join(','),
    'tileSize': tileSize,
    'maxZoom': maxZoom,
    'cacheId': cacheId,
  };

  static CustomMapSource? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    try {
      final source = CustomMapSource(
        name: value['name'] as String,
        template: value['template'] as String,
        projection: CustomMapProjection.values.byName(
          value['projection'] as String,
        ),
        serverParts: value['serverParts'] as String? ?? '',
        tileSize: value['tileSize'] as int? ?? 256,
        maxZoom: value['maxZoom'] as int? ?? 19,
      );
      final id = value['cacheId'];
      if (id is! String || !_cacheId.hasMatch(id)) return source;
      return CustomMapSource._(
        name: source.name,
        template: source.template,
        projection: source.projection,
        serverParts: source.serverParts,
        tileSize: source.tileSize,
        maxZoom: source.maxZoom,
        cacheId: id,
      );
    } on CustomMapError {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}
