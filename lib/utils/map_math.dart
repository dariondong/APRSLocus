import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'coord.dart';


class MapProj {
  static Offset latLngToPx(double lat, double lng, num zoom) {
    final n = 256 * math.pow(2, zoom);
    final x = (lng + 180) / 360 * n;
    final s = math.sin(lat * math.pi / 180);
    final y =
        (1 - math.log((1 + s) / (1 - s)) / (2 * math.pi)) / 2 * n;
    return Offset(x.toDouble(), y.toDouble());
  }

  static (double, double) pxToLatLng(Offset px, num zoom) {
    final n = 256 * math.pow(2, zoom);
    final lng = px.dx / n * 360 - 180;
    final y = px.dy / n;
    final a = math.exp(math.pi * (1 - 2 * y));
    final lat = (2 * math.atan(a) - math.pi / 2) * 180 / math.pi;
    return (lat.toDouble(), lng.toDouble());
  }
}

enum MapDatum { wgs84, gcj02, bd09 }

MapDatum datumOf(MapType t) {
  if (isBaiduMapType(t)) return MapDatum.bd09;
  if (isGcjMapType(t)) return MapDatum.gcj02;
  return MapDatum.wgs84;
}

bool sameDatum(MapType a, MapType b) => datumOf(a) == datumOf(b);

abstract class MapProjection {
  Offset latLngToPx(double lat, double lng, num zoom);
  (double, double) pxToLatLng(Offset px, num zoom);
}

class WebMercatorProjection implements MapProjection {
  const WebMercatorProjection();
  @override
  Offset latLngToPx(double lat, double lng, num zoom) =>
      MapProj.latLngToPx(lat, lng, zoom);
  @override
  (double, double) pxToLatLng(Offset px, num zoom) =>
      MapProj.pxToLatLng(px, zoom);
}

class BaiduProjection implements MapProjection {
  const BaiduProjection();

  static double _unit(int z0) => math.pow(2, 18 - z0).toDouble();

  static double _offset(int z0) => 128.0 * (1 << z0);

  @override
  Offset latLngToPx(double lat, double lng, num zoom) {
    final bd = Bd09.wgsToBd09(lat, lng);
    final pt = BaiduPlane.lngLatToPoint(bd.$2, bd.$1);
    final z0 = zoom.floor();
    final u = _unit(z0);
    final off = _offset(z0);
    final sf = math.pow(2, zoom - z0).toDouble();
    return Offset((pt.$1 / u + off) * sf, (off - pt.$2 / u) * sf);
  }

  @override
  (double, double) pxToLatLng(Offset px, num zoom) {
    final z0 = zoom.floor();
    final u = _unit(z0);
    final off = _offset(z0);
    final sf = math.pow(2, zoom - z0).toDouble();
    final pX = (px.dx / sf - off) * u;
    final pY = (off - px.dy / sf) * u;
    final bd = BaiduPlane.pointToLngLat(pX, pY);
    return Bd09.bd09ToWgs(bd.$2, bd.$1);
  }
}

class GeographicProjection implements MapProjection {
  const GeographicProjection();

  @override
  Offset latLngToPx(double lat, double lng, num zoom) {
    final width = worldWidthAtZoom(zoom);
    return Offset((lng + 180) * width / 360, (90 - lat) * width / 360);
  }

  @override
  (double, double) pxToLatLng(Offset px, num zoom) {
    final width = worldWidthAtZoom(zoom);
    return (90 - px.dy * 360 / width, px.dx * 360 / width - 180);
  }
}

MapProjection projectionFor(MapType t) => switch (t) {
  MapType.baidu || MapType.baidu_sat => const BaiduProjection(),
  MapType.customGeographic => const GeographicProjection(),
  _ => const WebMercatorProjection(),
};

double worldWidthAtZoom(num zoom) => 256 * math.pow(2, zoom).toDouble();

(int, int) worldCopyRange(
    double x, double left, double right, double worldWidth) {
  final k0 = ((left - x) / worldWidth).ceil();
  final k1 = ((right - x) / worldWidth).floor();
  return (k0, k1);
}

({double west, double east}) wrapLongitudeRange(double west, double east) {
  if (east - west >= 360) return (west: -180, east: 180);
  return (west: wrapLng(west), east: wrapLng(east));
}

class BaiduPlane {
  BaiduPlane._();

  static const List<double> _latBands = [75, 60, 45, 30, 15, 0];
  static const List<double> _pointBands = [
    1.289059486E7,
    8362377.87,
    5591021,
    3481989.83,
    1678043.12,
    0,
  ];

  static const List<List<double>> _ll2pt = [
    [
      -0.0015702102444, 111320.7020616939, 1704480524535203, -10338987376042340,
      26112667856603880, -35149669176653700, 26595700718403920,
      -10725012454188240, 1800819912950474, 82.5
    ],
    [
      8.277824516172526E-4, 111320.7020463578, 6.477955746671607E8,
      -4.082003173641316E9, 1.077490566351142E10, -1.517187553151559E10,
      1.205306533862167E10, -5.124939663577472E9, 9.133119359512032E8, 67.5
    ],
    [
      0.00337398766765, 111320.7020202162, 4481351.045890365,
      -2.339375119931662E7, 7.968221547186455E7, -1.159649932797253E8,
      9.723671115602145E7, -4.366194633752821E7, 8477230.501135234, 52.5
    ],
    [
      0.00220636496208, 111320.7020209128, 51751.86112841131,
      3796837.749470245, 992013.7397791013, -1221952.21711287,
      1340652.697009075, -620943.6990984312, 144416.9293806241, 37.5
    ],
    [
      -3.441963504368392E-4, 111320.7020576856, 278.2353980772752,
      2485758.690035394, 6070.750963243378, 54821.18345352118,
      9540.606633304236, -2710.55326746645, 1405.483844121726, 22.5
    ],
    [
      -3.218135878613132E-4, 111320.7020701615, 0.00369383431289,
      823725.6402795718, 0.46104986909093, 2351.343141331292,
      1.58060784298199, 8.77738589078284, 0.37238884252424, 7.45
    ],
  ];

  static const List<List<double>> _pt2ll = [
    [
      1.410526172116255E-8, 8.98305509648872E-6, -1.9939833816331,
      200.9824383106796, -187.2403703815547, 91.6087516669843,
      -23.38765649603339, 2.57121317296198, -0.03801003308653, 1.73379812E7
    ],
    [
      -7.435856389565537E-9, 8.983055097726239E-6, -0.78625201886289,
      96.32687599759846, -1.85204757529826, -59.36935905485877,
      47.40033549296737, -16.50741931063887, 2.28786674699375, 1.026014486E7
    ],
    [
      -3.030883460898826E-8, 8.98305509983578E-6, 0.30071316287616,
      59.74293618442277, 7.357984074871, -25.38371002664745,
      13.45380521110908, -3.29883767235584, 0.32710905363475, 6856817.37
    ],
    [
      -1.981981304930552E-8, 8.983055099779535E-6, 0.03278182852591,
      40.31678527705744, 0.65659298677277, -4.44255534477492,
      0.85341911805263, 0.12923347998204, -0.04625736007561, 4482777.06
    ],
    [
      3.09191371068437E-9, 8.983055096812155E-6, 6.995724062E-5,
      23.10934304144901, -2.3663490511E-4, -0.6321817810242,
      -0.00663494467273, 0.03430082397953, -0.00466043876332, 2555164.4
    ],
    [
      2.890871144776878E-9, 8.983055095805407E-6, -3.068298E-8,
      7.47137025468032, -3.53937994E-6, -0.02145144861037,
      -1.234426596E-5, 1.0322952773E-4, -3.23890364E-6, 826088.5
    ],
  ];

  static (double, double) _poly(double lng, double lat, List<double> b) {
    final x = (b[0] + b[1] * lng.abs()) * (lng < 0 ? -1 : 1);
    final t = lat.abs() / b[9];
    var d = b[2];
    var p = t;
    for (var i = 3; i <= 8; i++) {
      d += b[i] * p;
      p *= t;
    }
    return (x, d * (lat < 0 ? -1 : 1));
  }

  static double _wrapLng(double lng) {
    while (lng > 180) {
      lng -= 360;
    }
    while (lng < -180) {
      lng += 360;
    }
    return lng;
  }

  static (double, double) lngLatToPoint(double lng, double lat) {
    final x = _wrapLng(lng);
    final y = lat.clamp(-74.0, 74.0).toDouble();
    List<double>? c;
    for (var i = 0; i < _latBands.length; i++) {
      if (y >= _latBands[i]) {
        c = _ll2pt[i];
        break;
      }
    }
    if (c == null) {
      for (var i = 0; i < _latBands.length; i++) {
        if (y <= -_latBands[i]) {
          c = _ll2pt[i];
          break;
        }
      }
    }
    return _poly(x, y, c!);
  }

  static (double, double) pointToLngLat(double px, double py) {
    List<double>? c;
    for (var i = 0; i < _pointBands.length; i++) {
      if (py.abs() >= _pointBands[i]) {
        c = _pt2ll[i];
        break;
      }
    }
    c ??= _pt2ll.last;
    return _poly(px, py, c);
  }
}

const Map<String, String> tileHeaders = {
  'User-Agent':
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36',
  'Referer': 'https://www.amap.com/',
};

String _gaodeUrl(int tx, int ty, int z, {int style = 7, bool hd = false}) {
  final s = ((tx * 7 + ty * 13) % 4) + 1;
  final host = hd ? 'wprd0$s' : 'webrd0$s';
  final scl = hd ? '&scl=2' : '';
  return 'https://$host.is.autonavi.com/appmaptile'
      '?lang=zh_cn&size=1&scale=1$scl&style=$style&x=$tx&y=$ty&z=$z';
}

bool supportsHd(MapType t) => t == MapType.gaode;

String hdSourceName(MapType t) => '${t.name}_hd';

bool isGcjMapType(MapType t) =>
    t == MapType.gaode ||
    t == MapType.gaode_sat ||
    t == MapType.tencent ||
    t == MapType.tencent_sat ||
    t == MapType.customGcj;

bool isSatelliteMapType(MapType t) {
  final n = t.name;
  return n.contains('_sat') || n.endsWith('_img');
}

bool isBaiduMapType(MapType t) =>
    t == MapType.baidu || t == MapType.baidu_sat;

String _baiduUrl(int bx, int by, int z, {bool sat = false}) {
  final s = (bx * 7 + by * 13) % 4;
  if (sat) {
    return 'https://shangetu$s.map.bdimg.com/it/u=x=$bx;y=$by;z=$z;'
        'v=009;type=sate&fm=46&udt=20150601';
  }
  return 'https://maponline$s.bdimg.com/tile/?qt=vtile&x=$bx&y=$by&z=$z'
      '&styles=pl&scaler=1&udt=20200101';
}

String _tencentUrl(int tx, int ty, int z, {bool sat = false}) {
  final tmsY = (1 << z) - 1 - ty;
  if (sat) {
    return 'https://p0.map.gtimg.com/sateTiles/$z/${tx ~/ 16}/${tmsY ~/ 16}'
        '/${tx}_$tmsY.jpg';
  }
  return 'https://rt0.map.gtimg.com/realtimerender'
      '?z=$z&x=$tx&y=$tmsY&type=vector&style=0';
}

const _cartoLightUrl =
    'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png?key='
    'cb1_2tpj_1_0a343408cea16e942cf61257';
const _cartoDarkUrl =
    'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png?key='
    'cb1_2tpj_1_0a343408cea16e942cf61257';
const _cartoVoyagerUrl =
    'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?key='
    'cb1_2tpj_1_0a343408cea16e942cf61257';
const _osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _osmHotUrl = 'https://tile-{s}.openstreetmap.fr/hot/{z}/{x}/{y}.png';
const _openTopoUrl = 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
const _esriStreetUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}';
const _esriSatUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
const _esriTopoUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Topo_Map/MapServer/tile/{z}/{y}/{x}';
const _esriReliefUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Shaded_Relief/MapServer/tile/{z}/{y}/{x}';
const _esriHillshadeUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/Elevation/World_Hillshade/MapServer/tile/{z}/{y}/{x}';

const String _tdtKey = String.fromEnvironment('TIANDITU_KEY');
const String _tdtQuery =
    '?SERVICE=WMTS&REQUEST=GetTile&VERSION=1.0.0&STYLE=default'
    '&TILEMATRIXSET=w&FORMAT=tiles';

String _tdtHost(int tx, int ty) => 't${(tx * 7 + ty * 13) % 8}.tianditu.gov.cn';

String _tdtTile(String layer, int tx, int ty, int z) {
  if (_tdtKey.isEmpty) return '';
  return 'https://${_tdtHost(tx, ty)}/${layer}_w/wmts$_tdtQuery'
      '&LAYER=$layer&TILEMATRIX=$z&TILEROW=$ty&TILECOL=$tx&tk=$_tdtKey';
}

const Map<MapType, String> _tdtAnnotations = {
  MapType.tianditu: 'cva',
  MapType.tianditu_img: 'cia',
  MapType.tianditu_ter: 'cta',
};

String? annotationLayerOf(MapType t) => _tdtAnnotations[t];

String annotationUrl(MapType t, int tx, int ty, int z) {
  final l = _tdtAnnotations[t];
  return l == null ? '' : _tdtTile(l, tx, ty, z);
}

String annotationSourceName(MapType t) => '${t.name}_ann';

String _fillTemplate(String tpl, int tx, int ty, int z) {
  final s = ['a', 'b', 'c'][(tx + ty) % 3];
  return tpl
      .replaceAll('{z}', '$z')
      .replaceAll('{x}', '$tx')
      .replaceAll('{y}', '$ty')
      .replaceAll('{s}', s);
}

String tileUrl(MapType t, int tx, int ty, int z, {bool hd = false}) {
  switch (t) {
    case MapType.gaode:
      return _gaodeUrl(tx, ty, z, style: 7, hd: hd);
    case MapType.gaode_sat:
      return _gaodeUrl(tx, ty, z, style: 6);
    case MapType.tencent:
      return _tencentUrl(tx, ty, z);
    case MapType.tencent_sat:
      return _tencentUrl(tx, ty, z, sat: true);
    case MapType.carto:
      return _fillTemplate(_cartoLightUrl, tx, ty, z);
    case MapType.carto_dark:
      return _fillTemplate(_cartoDarkUrl, tx, ty, z);
    case MapType.carto_voyager:
      return _fillTemplate(_cartoVoyagerUrl, tx, ty, z);
    case MapType.osm:
      return _fillTemplate(_osmUrl, tx, ty, z);
    case MapType.osm_hot:
      return _fillTemplate(_osmHotUrl, tx, ty, z);
    case MapType.open_topo:
      return _fillTemplate(_openTopoUrl, tx, ty, z);
    case MapType.esri_street:
      return _fillTemplate(_esriStreetUrl, tx, ty, z);
    case MapType.esri_sat:
      return _fillTemplate(_esriSatUrl, tx, ty, z);
    case MapType.esri_topo:
      return _fillTemplate(_esriTopoUrl, tx, ty, z);
    case MapType.esri_relief:
      return _fillTemplate(_esriReliefUrl, tx, ty, z);
    case MapType.esri_hillshade:
      return _fillTemplate(_esriHillshadeUrl, tx, ty, z);
    case MapType.tianditu:
      return _tdtTile('vec', tx, ty, z);
    case MapType.tianditu_img:
      return _tdtTile('img', tx, ty, z);
    case MapType.tianditu_ter:
      return _tdtTile('ter', tx, ty, z);
    case MapType.baidu:
    case MapType.baidu_sat:
      if (z < 1) return '';
      final half = 1 << (z - 1);
      return _baiduUrl(tx - half, half - 1 - ty, z,
          sat: t == MapType.baidu_sat);
    case MapType.vector:
    case MapType.vector_positron:
    case MapType.customMercator:
    case MapType.customGcj:
    case MapType.customGeographic:
      return '';
  }
}

enum MapType {
  gaode('高德地图', group: '高德'),
  gaode_sat('高德卫星', group: '高德'),
  tencent('腾讯地图', group: '高德'),
  tencent_sat('腾讯卫星', group: '高德'),
  baidu('百度地图', group: '高德'),
  baidu_sat('百度卫星', group: '高德'),
  vector('矢量地图', group: '其他'),
  vector_positron('Carto Positron(浅色矢量)', group: '其他'),
  carto('Carto 浅色', group: '其他'),
  carto_dark('Carto 深色', group: '其他'),
  carto_voyager('Carto 航行者', group: '其他'),
  osm('OSM 标准', group: '其他'),
  osm_hot('OSM 人道', group: '其他'),
  open_topo('OpenTopo 地形', group: '地形'),
  esri_topo('Esri 地形(等高线)', group: '地形'),
  esri_relief('Esri 地形浮雕', group: '地形'),
  esri_hillshade('Esri 山体阴影', group: '地形'),
  tianditu('天地图 矢量', group: '天地图'),
  tianditu_img('天地图 影像', group: '天地图'),
  tianditu_ter('天地图 地形', group: '天地图'),
  esri_street('Esri 街道', group: '其他'),
  esri_sat('Esri 影像', group: '其他'),
  customMercator('', group: 'custom'),
  customGcj('', group: 'custom'),
  customGeographic('', group: 'custom');

  const MapType(this.label, {this.group = '高德'});
  final String label;
  final String group;

  bool get isCustom => group == 'custom';
  static Iterable<MapType> get builtIn => values.where((type) => !type.isCustom);

  bool get canDownloadOffline =>
      !isCustom && this != MapType.vector && this != MapType.vector_positron;
}

MapType mapTypeByName(String name) => MapType.values.firstWhere(
      (t) => t.name == name,
      orElse: () => MapType.gaode,
    );

class GeoBounds {
  final double south, west, north, east;

  const GeoBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  bool get isValid =>
      south.isFinite &&
      west.isFinite &&
      north.isFinite &&
      east.isFinite &&
      north > south &&
      east > west;

  double get centerLat => (south + north) / 2;
  double get centerLng => (west + east) / 2;

  double get latSpan => north - south;
  double get lngSpan => east - west;

  GeoBounds normalized() {
    var s = south.clamp(-85.05112878, 85.05112878).toDouble();
    var n = north.clamp(-85.05112878, 85.05112878).toDouble();
    var w = west;
    var e = east;
    while (w < -180) {
      w += 360;
      e += 360;
    }
    while (w > 180) {
      w -= 360;
      e -= 360;
    }
    if (n < s) {
      final t = s;
      s = n;
      n = t;
    }
    return GeoBounds(south: s, west: w, north: n, east: e);
  }

  GeoBounds toGcj() {
    final a = Gcj.wgsToGcj(south, west);
    final b = Gcj.wgsToGcj(north, east);
    return GeoBounds(
      south: math.min(a.$1, b.$1),
      west: math.min(a.$2, b.$2),
      north: math.max(a.$1, b.$1),
      east: math.max(a.$2, b.$2),
    );
  }

  GeoBounds toBd09() {
    final a = Bd09.wgsToBd09(south, west);
    final b = Bd09.wgsToBd09(north, east);
    return GeoBounds(
      south: math.min(a.$1, b.$1),
      west: math.min(a.$2, b.$2),
      north: math.max(a.$1, b.$1),
      east: math.max(a.$2, b.$2),
    );
  }

  Map<String, dynamic> toJson() => {
        's': south,
        'w': west,
        'n': north,
        'e': east,
      };

  static GeoBounds fromJson(Map<String, dynamic> j) => GeoBounds(
        south: (j['s'] as num).toDouble(),
        west: (j['w'] as num).toDouble(),
        north: (j['n'] as num).toDouble(),
        east: (j['e'] as num).toDouble(),
      );

  String describe() {
    String f(double v, bool lat) {
      final dir = lat ? (v >= 0 ? 'N' : 'S') : (v >= 0 ? 'E' : 'W');
      return '${v.abs().toStringAsFixed(3)}°$dir';
    }

    return '${f(south, true)}–${f(north, true)}, '
        '${f(west, false)}–${f(east, false)}';
  }

  @override
  String toString() => describe();

  @override
  bool operator ==(Object other) =>
      other is GeoBounds &&
      other.south == south &&
      other.west == west &&
      other.north == north &&
      other.east == east;

  @override
  int get hashCode => Object.hash(south, west, north, east);
}

class TileId {
  final int z, x, y;
  const TileId(this.z, this.x, this.y);

  TileId? get parent =>
      z <= 0 ? null : TileId(z - 1, x >> 1, y >> 1);

  (int, int) get quadInParent => (x & 1, y & 1);

  (int, int) quadIn(TileId ancestor) {
    final d = z - ancestor.z;
    return (x - (ancestor.x << d), y - (ancestor.y << d));
  }

  @override
  String toString() => '$z/$x/$y';

  @override
  bool operator ==(Object other) =>
      other is TileId && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);
}

const int kMaxOfflineTiles = 200000;

const int kTileBytesEstimate = 16 * 1024;

int tileXFor(double lat, double lng, int z,
        [MapProjection proj = const WebMercatorProjection()]) =>
    (proj.latLngToPx(lat, lng, z).dx / 256).floor();

int tileYFor(double lat, double lng, int z,
        [MapProjection proj = const WebMercatorProjection()]) =>
    (proj.latLngToPx(lat, lng, z).dy / 256).floor();

({int x0, int x1, int y0, int y1}) tileRange(GeoBounds b, int z,
    [MapProjection proj = const WebMercatorProjection()]) {
  final n = 1 << z;
  final x0 = tileXFor(b.north, b.west, z, proj);
  var x1 = tileXFor(b.north, b.east, z, proj);
  if (x1 - x0 + 1 > n) x1 = x0 + n - 1;
  final y0 = tileYFor(b.north, b.west, z, proj).clamp(0, n - 1);
  final y1 = tileYFor(b.south, b.west, z, proj).clamp(0, n - 1);
  return (x0: x0, x1: x1, y0: y0, y1: y1);
}

int countTilesIn(GeoBounds b, int minZoom, int maxZoom,
    [MapProjection proj = const WebMercatorProjection()]) {
  if (!b.isValid || maxZoom < minZoom) return 0;
  var total = 0;
  for (var z = minZoom; z <= maxZoom; z++) {
    final r = tileRange(b, z, proj);
    final w = r.x1 - r.x0 + 1;
    final h = r.y1 - r.y0 + 1;
    if (w <= 0 || h <= 0) continue;
    total += w * h;
  }
  return total;
}

void forEachTile(
  GeoBounds b,
  int minZoom,
  int maxZoom,
  bool Function(int z, int x, int y) onTile, [
  MapProjection proj = const WebMercatorProjection(),
]) {
  if (!b.isValid) return;
  for (var z = minZoom; z <= maxZoom; z++) {
    final n = 1 << z;
    final r = tileRange(b, z, proj);
    for (var y = r.y0; y <= r.y1; y++) {
      for (var x = r.x0; x <= r.x1; x++) {
        final wx = ((x % n) + n) % n;
        if (!onTile(z, wx, y)) return;
      }
    }
  }
}

GeoBounds viewBounds({
  required double centerLat,
  required double centerLng,
  required double zoom,
  required Offset pan,
  required Size size,
  MapProjection proj = const WebMercatorProjection(),
  bool gcj = false,
}) {
  final c = proj.latLngToPx(centerLat, centerLng, zoom);
  final vc = c - pan;
  final tl = vc - Offset(size.width / 2, size.height / 2);
  final br = Offset(tl.dx + size.width, tl.dy + size.height);
  var a = proj.pxToLatLng(tl, zoom);
  var b = proj.pxToLatLng(br, zoom);
  if (gcj) {
    a = Gcj.gcjToWgs(a.$1, a.$2);
    b = Gcj.gcjToWgs(b.$1, b.$2);
  }
  final latMin = math.min(a.$1, b.$1);
  final latMax = math.max(a.$1, b.$1);
  var lngMin = math.min(a.$2, b.$2);
  var lngMax = math.max(a.$2, b.$2);
  if (lngMax - lngMin >= 360) {
    lngMin = -180;
    lngMax = 180;
  } else {
    lngMin = lngMin.clamp(-180.0, 180.0).toDouble();
    lngMax = lngMax.clamp(-180.0, 180.0).toDouble();
  }
  return GeoBounds(
    south: latMin.clamp(-85.05112878, 85.05112878).toDouble(),
    west: lngMin,
    north: latMax.clamp(-85.05112878, 85.05112878).toDouble(),
    east: lngMax,
  );
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
  final mb = kb / 1024;
  if (mb < 1024) return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  final gb = mb / 1024;
  return '${gb.toStringAsFixed(2)} GB';
}
