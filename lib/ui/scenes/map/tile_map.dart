import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../model/custom_map_source.dart';
import '../../../utils/coord.dart';
import '../../../utils/map_math.dart';
import 'map_viewport.dart';

import '../../../data/network/http_send.dart';
import '../../../data/cache/tile_cache.dart';

export '../../../utils/map_math.dart';

class TileMapView extends StatefulWidget {
  final double centerLat, centerLng;
  final double _zoom;
  final Offset _pan;
  final ValueListenable<MapViewport>? viewport;
  final ValueChanged<Offset> onPan;
  final void Function(double zoom, Offset pan) onViewChanged;
  final void Function(double zoom, Offset pan) onZoomRequest;
  final void Function(Offset localPos) onTap;
  final Widget? overlay;
  final double minZoom, maxZoom;
  final MapType mapType;

  final bool cacheEnabled;

  final bool offlineOnly;

  double get zoom => viewport?.value.zoom ?? _zoom;

  Offset get pan => viewport?.value.pan ?? _pan;

  const TileMapView({
    super.key,
    required this.centerLat,
    required this.centerLng,
    required double zoom,
    required Offset pan,
    this.viewport,
    required this.onPan,
    required this.onViewChanged,
    required this.onZoomRequest,
    required this.onTap,
    this.overlay,
    this.minZoom = 3,
    this.maxZoom = 19,
    this.mapType = MapType.gaode,
    this.cacheEnabled = true,
    this.offlineOnly = false,
  }) : _zoom = zoom,
       _pan = pan;

  @override
  State<TileMapView> createState() => _TileMapViewState();
}

class _TileMapViewState extends State<TileMapView> {
  static const Duration _kGestureWindow = Duration(milliseconds: 120);
  static const Duration _kZoomGestureWindow = Duration(milliseconds: 420);
  bool _gesturing = false;
  Timer? _gestureTimer;
  DateTime _gestureUntil = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _gestureTimer?.cancel();
    _gestureTimer = null;
    super.dispose();
  }

  void _markGesturing([Duration window = _kGestureWindow]) {
    _gesturing = true;
    final until = DateTime.now().add(window);
    if (until.isAfter(_gestureUntil)) _gestureUntil = until;
    _gestureTimer ??= Timer(window, _onGestureTimer);
  }

  void _onGestureTimer() {
    _gestureTimer = null;
    if (!mounted) return;
    final rem = _gestureUntil.difference(DateTime.now());
    if (rem > Duration.zero) {
      _gestureTimer = Timer(rem, _onGestureTimer);
      return;
    }
    setState(() => _gesturing = false);
  }

  Offset _lastFocal = Offset.zero;
  Offset? _anchorWorld;
  double _startZoom = 11.0;

  DateTime? _lastTapAt;
  Offset? _lastTapPos;
  static const int _kDoubleTapMs = 320;
  static const double _kDoubleTapSlop = 40;

  void _handleTapUp(TapUpDetails d, Size size) {
    final now = DateTime.now();
    final prevAt = _lastTapAt;
    final prev = _lastTapPos;
    final isDouble = prevAt != null &&
        prev != null &&
        now.difference(prevAt).inMilliseconds <= _kDoubleTapMs &&
        (d.localPosition - prev).distance <= _kDoubleTapSlop;
    if (!isDouble) {
      _lastTapAt = now;
      _lastTapPos = d.localPosition;
      widget.onTap(d.localPosition);
      return;
    }
    _lastTapAt = null;
    _lastTapPos = null;
    final newZoom =
        (widget.zoom + 1).clamp(widget.minZoom, widget.maxZoom).toDouble();
    if ((newZoom - widget.zoom).abs() < 0.001) return;
    _markGesturing(_kZoomGestureWindow);
    widget.onZoomRequest(newZoom, _panForFocus(d.localPosition, newZoom, size));
  }

  Offset _worldAt(Offset screen, Size size) {
    final proj = projectionFor(widget.mapType);
    final c = proj.latLngToPx(widget.centerLat, widget.centerLng, widget.zoom);
    final center = Offset(size.width / 2, size.height / 2);
    return (screen - center) + c - widget.pan;
  }

  void _handleScaleStart(ScaleStartDetails d, Size size) {
    _markGesturing();
    _lastFocal = d.localFocalPoint;
    _startZoom = widget.zoom;
    _anchorWorld = _worldAt(d.localFocalPoint, size);
  }

  Offset _panToAnchor(Offset focal, double newZoom, Size size) {
    final sf = math.pow(2, newZoom - _startZoom).toDouble();
    final proj = projectionFor(widget.mapType);
    final c1 = proj.latLngToPx(widget.centerLat, widget.centerLng, newZoom);
    final center = Offset(size.width / 2, size.height / 2);
    final anchor1 = (_anchorWorld ?? Offset.zero) * sf;
    return (focal - center) + c1 - anchor1;
  }

  void _handleScaleUpdate(ScaleUpdateDetails d, Size size) {
    _markGesturing();
    final dz = math.log(d.scale) / math.ln2;
    final focalDelta = d.localFocalPoint - _lastFocal;
    _lastFocal = d.localFocalPoint;
    if (dz.abs() > 0.02) {
      final newZoom = (_startZoom + dz).clamp(widget.minZoom, widget.maxZoom);
      final anchored = _panToAnchor(d.localFocalPoint, newZoom, size);
      if ((newZoom - widget.zoom).abs() > 0.005) {
        widget.onViewChanged(newZoom, anchored);
        return;
      }
    }
    if (focalDelta != Offset.zero) {
      widget.onPan(focalDelta);
    }
  }

  Offset _panForFocus(Offset localFocus, double newZoom, Size size) {
    final sf = math.pow(2, newZoom - widget.zoom).toDouble();
    final proj = projectionFor(widget.mapType);
    final c1 = proj.latLngToPx(widget.centerLat, widget.centerLng, newZoom);
    final center = Offset(size.width / 2, size.height / 2);
    final focusWorld = _worldAt(localFocus, size);
    return (localFocus - center) + c1 - focusWorld * sf;
  }

  void _handleScroll(PointerScrollEvent e, Size size) {
    final dZoom = (-e.scrollDelta.dy / 120).clamp(-2.0, 2.0);
    final newZoom = (widget.zoom + dZoom)
        .clamp(widget.minZoom, widget.maxZoom)
        .toDouble();
    if ((newZoom - widget.zoom).abs() < 0.001) return;
    _markGesturing(_kZoomGestureWindow);
    widget.onZoomRequest(newZoom, _panForFocus(e.localPosition, newZoom, size));
  }

  Widget _buildTileStack(
    BuildContext context,
    Size size,
    double dpr,
    CustomMapSource? custom,
    Widget? overlayChild,
  ) {
    final zoom = widget.zoom;
    final pan = widget.pan;
    final displayLevel = zoom.round().clamp(0, 19);
    final z = custom?.tileLevel(displayLevel) ?? displayLevel;
    final hd = dpr > 1.01 && supportsHd(widget.mapType);
    final proj = projectionFor(widget.mapType);
    final centerPx = proj.latLngToPx(widget.centerLat, widget.centerLng, zoom);
    final left = centerPx.dx - pan.dx - size.width / 2;
    final top = centerPx.dy - pan.dy - size.height / 2;
    final scale = math.pow(2, zoom - z).toDouble();
    final tilePx = 256.0 * scale;
    final tx0 = (left / tilePx).floor();
    final tx1 = ((left + size.width) / tilePx).floor();
    final ty0 = (top / tilePx).floor();
    final ty1 = ((top + size.height) / tilePx).floor();

    final tiles = <Widget>[];
    final n = 1 << z;
    final wrap = !isBaiduMapType(widget.mapType);
    for (var tx = tx0; tx <= tx1; tx++) {
      for (var ty = ty0; ty <= ty1; ty++) {
        if (widget.mapType.isCustom &&
            (custom == null || ty < 0 || ty >= custom.rowsAt(z))) {
          continue;
        }
        final wx = wrap ? ((tx % n + n) % n) : tx;
        tiles.add(Positioned(
          key: ValueKey('t$z-$tx-$ty-${custom?.cacheSource ?? widget.mapType.name}'),
          left: tx * tilePx - left,
          top: ty * tilePx - top,
          child: _Tile(
            tx: wx,
            ty: ty,
            z: z,
            scale: scale,
            mapType: widget.mapType,
            customMap: custom,
            hd: hd,
            cacheEnabled: widget.cacheEnabled,
            offlineOnly: widget.offlineOnly,
            deferLoad: _gesturing,
          ),
        ));
      }
    }

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.mapType.isCustom)
            ColoredBox(color: C.mapBg)
          else
            CustomPaint(
              size: size,
              painter: _FallbackPainter(
                zoom: zoom,
                pan: pan,
                centerLat: widget.centerLat,
                centerLng: widget.centerLng,
                proj: proj,
                gcj: isGcjMapType(widget.mapType),
              ),
            ),
          ...tiles,
          if (overlayChild != null) overlayChild,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final vp = widget.viewport;
    final custom = widget.mapType.isCustom
        ? context.select<MapSettingsRepository?, CustomMapSource?>(
            (repo) => repo?.customMap?.mapType == widget.mapType
                ? repo?.customMap
                : null,
          )
        : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) _handleScroll(e, size);
          },
          child: GestureDetector(
            onScaleStart: (d) => _handleScaleStart(d, size),
            onScaleUpdate: (d) => _handleScaleUpdate(d, size),
            onTapUp: (d) => _handleTapUp(d, size),
            behavior: HitTestBehavior.opaque,
            child: vp != null
                ? AnimatedBuilder(
                    animation: vp,
                    child: widget.overlay,
                    builder: (ctx, overlayChild) =>
                        _buildTileStack(ctx, size, dpr, custom, overlayChild),
                  )
                : _buildTileStack(context, size, dpr, custom, widget.overlay),
          ),
        );
      },
    );
  }
}

class _FallbackPainter extends CustomPainter {
  static int? _cachedLabelColor;
  static List<({double lat, double lng, TextPainter tp})> _cachedLabels =
      const [];

  static const List<({String text, double lat, double lng, double size})>
      _labelDefs = [
    (text: '北京城区', lat: 39.9087, lng: 116.3975, size: 13.0),
    (text: '海淀', lat: 39.96, lng: 116.30, size: 10.0),
    (text: '朝阳', lat: 39.92, lng: 116.44, size: 10.0),
    (text: '西城', lat: 39.91, lng: 116.37, size: 10.0),
    (text: '东城', lat: 39.91, lng: 116.41, size: 10.0),
  ];

  final double zoom;
  final Offset pan;
  final double centerLat, centerLng;
  final bool gcj;
  final MapProjection proj;
  _FallbackPainter({
    required this.zoom,
    required this.pan,
    required this.centerLat,
    required this.centerLng,
    this.gcj = true,
    this.proj = const WebMercatorProjection(),
  });

  (double, double) _tc(double lat, double lng) =>
      gcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  Offset _s(double lat, double lng, Offset c) {
    final p = proj.latLngToPx(lat, lng, zoom);
    return Offset(
      p.dx - c.dx + pan.dx,
      p.dy - c.dy + pan.dy,
    );
  }

  List<({double lat, double lng, TextPainter tp})> _labels() {
    final color = C.slate.withValues(alpha: 0.7);
    final key = color.toARGB32();
    if (_cachedLabelColor == key) return _cachedLabels;
    final built = <({double lat, double lng, TextPainter tp})>[];
    for (final def in _labelDefs) {
      final tp = TextPainter(
        text: TextSpan(
          text: def.text,
          style: ts(def.size, c: color, w: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      built.add((lat: def.lat, lng: def.lng, tp: tp));
    }
    _cachedLabelColor = key;
    _cachedLabels = built;
    return built;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = C.mapBg);

    final cPx = proj.latLngToPx(centerLat, centerLng, zoom);
    final gp = Paint()..color = C.mapGrid..strokeWidth = 0.5;
    const sp = 60.0;
    final ox = pan.dx % sp;
    final oy = pan.dy % sp;
    for (double x = ox; x < size.width; x += sp) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gp);
    }
    for (double y = oy; y < size.height; y += sp) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gp);
    }

    final ring = _tc(39.9087, 116.3975);
    final rc = _s(ring.$1, ring.$2, cPx);
    final dLng = (_s(ring.$1, ring.$2 + 0.01, cPx).dx - rc.dx) / 0.01;
    final dLat = (_s(ring.$1 + 0.01, ring.$2, cPx).dy - rc.dy) / 0.01;
    final road = Paint()
      ..color = C.mapGridStrong.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final roadLight = Paint()
      ..color = C.mapGrid.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const rings = [0.030, 0.055, 0.085, 0.115];
    for (final r in rings) {
      canvas.drawOval(
        Rect.fromCenter(
          center: rc,
          width: 2 * r * dLng,
          height: 2 * r * dLat,
        ),
        r == rings.first ? roadLight : road,
      );
    }

    void roadLine(double lat1, double lng1, double lat2, double lng2,
        {bool major = false}) {
      final p1 = _s(lat1, lng1, cPx);
      final p2 = _s(lat2, lng2, cPx);
      canvas.drawLine(p1, p2, major ? road : roadLight);
    }

    final a = _tc(39.9075, 116.30);
    final b = _tc(39.9075, 116.50);
    final c = _tc(39.85, 116.3975);
    final d = _tc(39.95, 116.3975);
    roadLine(a.$1, a.$2, b.$1, b.$2, major: true);
    roadLine(c.$1, c.$2, d.$1, d.$2, major: true);

    for (final lat in [39.88, 39.92, 39.94]) {
      final p1 = _tc(lat, 116.32);
      final p2 = _tc(lat, 116.48);
      roadLine(p1.$1, p1.$2, p2.$1, p2.$2);
    }
    for (final lng in [116.35, 116.42, 116.45]) {
      final p1 = _tc(39.86, lng);
      final p2 = _tc(39.95, lng);
      roadLine(p1.$1, p1.$2, p2.$1, p2.$2);
    }

    final water = Paint()..color = C.water;
    final lake = _tc(39.999, 116.266);
    final lp = _s(lake.$1, lake.$2, cPx);
    canvas.drawOval(
        Rect.fromCenter(center: lp, width: 0.02 * dLng, height: 0.012 * dLat),
        water);
    final river = _tc(39.90, 116.44);
    final rp = _s(river.$1, river.$2, cPx);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: rp, width: 0.03 * dLng, height: 0.008 * dLat),
        const Radius.circular(6),
      ),
      water,
    );

    for (final item in _labels()) {
      final t = _tc(item.lat, item.lng);
      final p = _s(t.$1, t.$2, cPx);
      item.tp.paint(canvas, p - Offset(item.tp.width / 2, item.tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackPainter old) =>
      old.zoom != zoom ||
      old.pan != pan ||
      old.gcj != gcj ||
      old.centerLat != centerLat ||
      old.centerLng != centerLng;
}

class _Tile extends StatefulWidget {
  final int tx, ty, z;
  final double scale;
  final MapType mapType;
  final CustomMapSource? customMap;

  final bool hd;

  final bool cacheEnabled;

  final bool offlineOnly;

  final bool deferLoad;

  const _Tile({
    required this.tx,
    required this.ty,
    required this.z,
    required this.scale,
    this.mapType = MapType.gaode,
    this.customMap,
    this.hd = false,
    this.cacheEnabled = true,
    this.offlineOnly = false,
    this.deferLoad = false,
  });

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  Uint8List? _bytes;

  Uint8List? _annBytes;

  int _upSteps = 0;

  (int, int) _quad = (0, 0);

  int _annUpSteps = 0;
  (int, int) _annQuad = (0, 0);

  List<({Uint8List bytes, int col, int row})>? _parts;
  int _partsSteps = 0;

  bool _triedWrite = false;

  bool _triedAnnWrite = false;

  @override
  void initState() {
    super.initState();
    _load(allowAsync: !widget.deferLoad);
    if (!widget.deferLoad) _resolveAnnotation();
  }

  void _load({bool allowAsync = true}) {
    final src = _src;
    final hit = TileMem.get(src, widget.z, widget.tx, widget.ty);
    if (hit != null) {
      _bytes = hit;
      _upSteps = 0;
      _quad = (0, 0);
      _parts = null;
      return;
    }
    if (widget.hd) {
      final lo = TileMem.get(_baseSource, widget.z, widget.tx, widget.ty);
      if (lo != null) {
        _bytes = lo;
        _upSteps = 0;
        _quad = (0, 0);
        _parts = null;
        return;
      }
    }
    final kids = _memChildren(2);
    if (kids != null) {
      _bytes = null;
      _upSteps = 0;
      _parts = kids.parts;
      _partsSteps = kids.steps;
      if (allowAsync) _resolve();
      return;
    }
    final up = _memAncestor();
    if (up != null) {
      _bytes = up.bytes;
      _upSteps = up.upSteps;
      _quad = up.quad;
      _parts = null;
      if (allowAsync) _resolve();
      return;
    }
    if (allowAsync) _resolve();
  }

  ({Uint8List bytes, int upSteps, (int, int) quad})? _memAncestor() {
    final me = TileId(widget.z, widget.tx, widget.ty);
    var cur = me.parent;
    for (var steps = 1; steps <= 4 && cur != null; steps++) {
      final hi = widget.hd
          ? TileMem.get(hdSourceName(widget.mapType), cur.z, cur.x, cur.y)
          : null;
      if (hi != null) return (bytes: hi, upSteps: steps, quad: me.quadIn(cur));
      final lo = TileMem.get(_baseSource, cur.z, cur.x, cur.y);
      if (lo != null) return (bytes: lo, upSteps: steps, quad: me.quadIn(cur));
      cur = cur.parent;
    }
    return null;
  }

  ({List<({Uint8List bytes, int col, int row})> parts, int steps})?
      _memChildren(int maxSteps) {
    for (var steps = 1; steps <= maxSteps; steps++) {
      final f = 1 << steps;
      final cz = widget.z + steps;
      if (cz > 19) return null;
      final out = <({Uint8List bytes, int col, int row})>[];
      var complete = true;
      for (var row = 0; row < f && complete; row++) {
        for (var col = 0; col < f && complete; col++) {
          final x = (widget.tx << steps) + col;
          final y = (widget.ty << steps) + row;
          final b = (widget.hd
                  ? TileMem.get(hdSourceName(widget.mapType), cz, x, y)
                  : null) ??
              TileMem.get(_baseSource, cz, x, y);
          if (b == null) {
            complete = false;
            break;
          }
          out.add((bytes: b, col: col, row: row));
        }
      }
      if (complete && out.isNotEmpty) return (parts: out, steps: steps);
    }
    return null;
  }

  @override
  void didUpdateWidget(covariant _Tile old) {
    super.didUpdateWidget(old);
    if (old.mapType != widget.mapType ||
        old.customMap?.cacheSource != widget.customMap?.cacheSource ||
        old.hd != widget.hd ||
        old.offlineOnly != widget.offlineOnly ||
        old.cacheEnabled != widget.cacheEnabled ||
        old.z != widget.z ||
        old.tx != widget.tx ||
        old.ty != widget.ty) {
      _bytes = null;
      _annBytes = null;
      _upSteps = 0;
      _parts = null;
      _triedWrite = false;
      _triedAnnWrite = false;
      _load(allowAsync: !widget.deferLoad);
      if (!widget.deferLoad) _resolveAnnotation();
    }
    if (old.deferLoad && !widget.deferLoad) {
      _load();
      _resolveAnnotation();
    }
  }

  bool _sameDatum(MapType other) =>
      !widget.mapType.isCustom && !other.isCustom &&
      sameDatum(widget.mapType, other);

  List<MapType> get _onlineCandidates => <MapType>[
        widget.mapType,
        if (widget.mapType != MapType.carto &&
            _sameDatum(MapType.carto) &&
            MapType.carto.canDownloadOffline)
          MapType.carto,
        if (widget.mapType != MapType.osm &&
            _sameDatum(MapType.osm) &&
            MapType.osm.canDownloadOffline)
          MapType.osm,
      ];

  double get _px => 256.0 * widget.scale;

  String get _baseSource => widget.customMap?.cacheSource ?? widget.mapType.name;

  String get _src => widget.hd ? hdSourceName(widget.mapType) : _baseSource;

  void _setBytes(Uint8List? b, {int upSteps = 0, (int, int) quad = (0, 0)}) {
    if (!mounted) return;
    setState(() {
      _bytes = b;
      _upSteps = b == null ? 0 : upSteps;
      _quad = quad;
      _parts = null;
    });
  }

  void _setAnnBytes(Uint8List? b, {int upSteps = 0, (int, int) quad = (0, 0)}) {
    if (!mounted) return;
    setState(() {
      _annBytes = b;
      _annUpSteps = b == null ? 0 : upSteps;
      _annQuad = quad;
    });
  }

  Widget _tileImageBytes(Uint8List bytes, int upSteps, (int, int) quad) {
    final px = _px;
    if (upSteps == 0) return _imgBytes(bytes, px);
    final f = 1 << upSteps;
    return ClipRect(
      child: OverflowBox(
        maxWidth: px * f,
        maxHeight: px * f,
        alignment: Alignment.topLeft,
        child: Transform.translate(
          offset: Offset(-quad.$1 * px, -quad.$2 * px),
          child: _imgBytes(bytes, px * f),
        ),
      ),
    );
  }

  Widget _tileImage() => _tileImageBytes(_bytes!, _upSteps, _quad);

  Widget _imgBytes(Uint8List bytes, double size) => Image(
        image: ResizeImage(
          MemoryImage(bytes),
          width: widget.customMap?.tileSize ?? 256,
          allowUpscaling: true,
        ),
        width: size,
        height: size,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
      );

  Future<void> _resolve() async {
    final src = _src;

    if (TileCache.available) {
      final hit = await TileCache.get(src, widget.z, widget.tx, widget.ty);
      if (hit != null) {
        TileMem.put(src, widget.z, widget.tx, widget.ty, hit);
        return _setBytes(hit);
      }
      if (widget.hd) {
        final lo = await TileCache.get(
            _baseSource, widget.z, widget.tx, widget.ty);
        if (lo != null) {
          TileMem.put(
              _baseSource, widget.z, widget.tx, widget.ty, lo);
          return _setBytes(lo);
        }
      }
    }

    if (!widget.offlineOnly) {
      for (final t in _onlineCandidates) {
        final isHd = widget.hd && t == widget.mapType;
        final custom = widget.customMap;
        final url = custom == null
            ? tileUrl(t, widget.tx, widget.ty, widget.z, hd: isHd)
            : custom.tileUri(widget.tx, widget.ty, widget.z)?.toString() ?? '';
        if (url.isEmpty) continue;
        final key = custom?.cacheSource ?? (isHd ? hdSourceName(t) : t.name);
        try {
          final bytes = await httpGetBytes(
            Uri.parse(url),
            headers: custom == null ? tileHeaders : const {},
            timeout: const Duration(seconds: 15),
          );
          if (!looksLikeImage(bytes)) continue;
          TileMem.put(
              key, widget.z, widget.tx, widget.ty,
              bytes);
          if (widget.cacheEnabled && !_triedWrite) {
            _triedWrite = true;
            unawaited(TileCache.put(
                key,
                widget.z,
                widget.tx,
                widget.ty,
                bytes));
          }
          return _setBytes(bytes);
        } catch (_) {
        }
      }
    }

    final up = await _upscaleFromAncestor();
    if (up != null) {
      return _setBytes(up.bytes, upSteps: up.upSteps, quad: up.quad);
    }

    if (TileCache.available) {
      if (widget.hd) {
        final lo = await TileCache.get(
            _baseSource, widget.z, widget.tx, widget.ty);
        if (lo != null) return _setBytes(lo);
      }
      for (final t in MapType.values) {
        if (t == widget.mapType || !_sameDatum(t)) continue;
        final hit = await TileCache.get(t.name, widget.z, widget.tx, widget.ty);
        if (hit != null) {
          TileMem.put(t.name, widget.z, widget.tx, widget.ty, hit);
          return _setBytes(hit);
        }
      }
    }

    if (_bytes == null && _parts == null) _setBytes(null);
  }

  Future<({Uint8List bytes, int upSteps, (int, int) quad})?>
      _upscaleFromAncestor() async {
    final me = TileId(widget.z, widget.tx, widget.ty);
    var cur = me.parent;
    for (var steps = 1; steps <= 4 && cur != null; steps++) {
      if (widget.hd) {
        final hi = TileMem.get(
                hdSourceName(widget.mapType), cur.z, cur.x, cur.y) ??
            (TileCache.available
                ? await TileCache.get(
                    hdSourceName(widget.mapType), cur.z, cur.x, cur.y)
                : null);
        if (hi != null) {
          return (bytes: hi, upSteps: steps, quad: me.quadIn(cur));
        }
      }
      final hit = TileMem.get(_baseSource, cur.z, cur.x, cur.y) ??
          (TileCache.available
              ? await TileCache.get(_baseSource, cur.z, cur.x, cur.y)
              : null);
      if (hit != null) {
        return (bytes: hit, upSteps: steps, quad: me.quadIn(cur));
      }
      cur = cur.parent;
    }
    return null;
  }

  Future<void> _resolveAnnotation() async {
    final annLayer = annotationLayerOf(widget.mapType);
    if (annLayer == null) {
      if (_annBytes != null) _setAnnBytes(null);
      return;
    }
    final key = annotationSourceName(widget.mapType);

    if (TileCache.available) {
      final hit = await TileCache.get(key, widget.z, widget.tx, widget.ty);
      if (hit != null) return _setAnnBytes(hit);
    }

    if (!widget.offlineOnly) {
      final url = annotationUrl(widget.mapType, widget.tx, widget.ty, widget.z);
      if (url.isNotEmpty) {
        try {
          final bytes = await httpGetBytes(
            Uri.parse(url),
            headers: tileHeaders,
            timeout: const Duration(seconds: 15),
          );
          if (looksLikeImage(bytes)) {
            if (widget.cacheEnabled && !_triedAnnWrite) {
              _triedAnnWrite = true;
              unawaited(
                  TileCache.put(key, widget.z, widget.tx, widget.ty, bytes));
            }
            return _setAnnBytes(bytes);
          }
        } catch (_) {
        }
      }
    }

    if (TileCache.available) {
      final me = TileId(widget.z, widget.tx, widget.ty);
      var cur = me.parent;
      for (var steps = 1; steps <= 4 && cur != null; steps++) {
        final hit = await TileCache.get(key, cur.z, cur.x, cur.y);
        if (hit != null) {
          return _setAnnBytes(hit, upSteps: steps, quad: me.quadIn(cur));
        }
        cur = cur.parent;
      }

      for (final t in MapType.values) {
        if (t == widget.mapType) continue;
        if (annotationLayerOf(t) != annLayer) continue;
        final hit =
            await TileCache.get(annotationSourceName(t), widget.z, widget.tx, widget.ty);
        if (hit != null) return _setAnnBytes(hit);
      }
    }

    _setAnnBytes(null);
  }

  @override
  Widget build(BuildContext context) {
    final parts = _parts;
    final hasBase = _bytes != null;
    final hasAnn = _annBytes != null;
    if (!hasBase && !hasAnn && parts == null) {
      return SizedBox(width: _px, height: _px);
    }
    Widget stack = Stack(
      fit: StackFit.passthrough,
      children: [
        if (parts != null) ..._composedParts(parts),
        if (parts == null && hasBase) _tileImage(),
        if (hasAnn) _tileImageBytes(_annBytes!, _annUpSteps, _annQuad),
      ],
    );
    return SizedBox(width: _px, height: _px, child: stack);
  }

  List<Widget> _composedParts(
      List<({Uint8List bytes, int col, int row})> parts) {
    final f = 1 << _partsSteps;
    final cell = _px / f;
    return [
      for (final p in parts)
        Positioned(
          left: p.col * cell,
          top: p.row * cell,
          width: cell,
          height: cell,
          child: _imgBytes(p.bytes, cell),
        ),
    ];
  }
}
