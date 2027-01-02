import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../model/station.dart';
import '../../../utils/map_math.dart';
import '../../presentation/station_presentation.dart';
import '../../../model/aprs_symbol_meta.dart';
import '../../theme/symbol_images.dart';
import '../../theme/theme.dart';
import 'map_viewport.dart';
import 'station_marker_index.dart';

class _PlacedStationStore {
  List<PlacedStation> items = const [];
}

Station? hitTestPlacedStations(
  List<PlacedStation> placed,
  Offset localPosition, {
  double radius = 28.0,
}) {
  final maxDist2 = radius * radius;
  for (var i = placed.length - 1; i >= 0; i--) {
    final p = placed[i];
    final d = p.position - localPosition;
    if (d.dx * d.dx + d.dy * d.dy <= maxDist2) {
      return p.station;
    }
  }
  return null;
}

class _LabelPainterCache {
  static const int _maxEntries = 1200;

  final Map<int, TextPainter> _entries = {};
  int? _themeKey;

  void syncTheme({required bool isSatellite, required Color fgLight}) {
    final nextKey = Object.hash(isSatellite, fgLight.toARGB32());
    if (_themeKey == nextKey) return;
    clear();
    _themeKey = nextKey;
  }

  TextPainter get(Station s, {required bool isSatellite}) {
    final key = Object.hash(s.call, s.color.toARGB32());
    final hit = _entries.remove(key);
    if (hit != null) {
      _entries[key] = hit;
      return hit;
    }
    if (_entries.length >= _maxEntries) {
      _entries.remove(_entries.keys.first)?.dispose();
    }
    final tp = TextPainter(
      text: TextSpan(
        text: s.call,
        style: ts(
          9,
          c: isSatellite ? Colors.white : s.color,
          w: FontWeight.w700,
          h: 1.0,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 112);
    _entries[key] = tp;
    return tp;
  }

  void clear() {
    for (final tp in _entries.values) {
      tp.dispose();
    }
    _entries.clear();
  }

  void dispose() => clear();
}

class StationMarkerLayer extends StatefulWidget {
  final ValueListenable<MapViewport> viewport;
  final MapType mapType;
  final List<Station> stations;
  final String? selectedCall;
  final bool showLabelsAlways;
  final bool isSatellite;
  final bool frozen;
  final Animation<double> pulse;
  final ValueChanged<Station> onTap;
  final ValueChanged<Station> onDoubleTap;
  final ValueChanged<Station> onLongPress;

  const StationMarkerLayer({
    super.key,
    required this.viewport,
    required this.mapType,
    required this.stations,
    required this.selectedCall,
    required this.showLabelsAlways,
    required this.isSatellite,
    this.frozen = false,
    required this.pulse,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
  });

  @override
  State<StationMarkerLayer> createState() => _StationMarkerLayerState();
}

class _StationMarkerLayerState extends State<StationMarkerLayer> {
  static const Duration _kDoubleTapWindow = Duration(milliseconds: 320);

  final StationMarkerIndex _index = StationMarkerIndex();
  final _PlacedStationStore _placed = _PlacedStationStore();
  final _LabelPainterCache _labelCache = _LabelPainterCache();
  late Listenable _repaint;
  int _indexRevision = 0;

  Timer? _doubleTapTimer;
  String? _lastTapCall;

  @override
  void initState() {
    super.initState();
    _index.sync(widget.stations, widget.mapType);
    _repaint = Listenable.merge([
      widget.viewport,
      widget.pulse,
      AprsSymbolImages.updates,
    ]);
  }

  @override
  void didUpdateWidget(covariant StationMarkerLayer old) {
    super.didUpdateWidget(old);
    if (!identical(old.viewport, widget.viewport) ||
        !identical(old.pulse, widget.pulse)) {
      _repaint = Listenable.merge([
        widget.viewport,
        widget.pulse,
        AprsSymbolImages.updates,
      ]);
    }
    if (old.mapType != widget.mapType) {
      _index.sync(widget.frozen ? old.stations : widget.stations, widget.mapType);
      _indexRevision++;
    } else if (!widget.frozen &&
        (old.frozen ||
            !identical(old.stations, widget.stations) ||
            _index.needsSync(widget.stations, widget.mapType))) {
      _index.sync(widget.stations, widget.mapType);
      _indexRevision++;
    }
  }

  void _clearPendingTap() {
    _doubleTapTimer?.cancel();
    _doubleTapTimer = null;
    _lastTapCall = null;
  }

  @override
  void dispose() {
    _clearPendingTap();
    _labelCache.dispose();
    super.dispose();
  }

  Station? _hitTest(Offset position) =>
      hitTestPlacedStations(_placed.items, position);

  @override
  Widget build(BuildContext context) {
    return _StationHitTarget(
      hitTestStation: (pos) => _hitTest(pos) != null,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapUp: (d) {
          final s = _hitTest(d.localPosition);
          if (s == null) return;
          if (_lastTapCall == s.call) {
            _clearPendingTap();
            widget.onDoubleTap(s);
            return;
          }
          _clearPendingTap();
          _lastTapCall = s.call;
          _doubleTapTimer = Timer(_kDoubleTapWindow, _clearPendingTap);
          widget.onTap(s);
        },
        onLongPressStart: (d) {
          _clearPendingTap();
          final s = _hitTest(d.localPosition);
          if (s != null) widget.onLongPress(s);
        },
        child: CustomPaint(
          size: Size.infinite,
          painter: StationMarkerPainter(
            index: _index,
            store: _placed,
            labelCache: _labelCache,
            viewport: widget.viewport,
            mapType: widget.mapType,
            stations: widget.stations,
            selectedCall: widget.selectedCall,
            showLabelsAlways: widget.showLabelsAlways,
            isSatellite: widget.isSatellite,
            frozen: widget.frozen,
            indexRevision: _indexRevision,
            pulse: widget.pulse,
            repaint: _repaint,
          ),
        ),
      ),
    );
  }
}

class StationMarkerPainter extends CustomPainter {
  static const List<double> _grayscale = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  static final Paint _iconPaint = Paint()..filterQuality = FilterQuality.medium;
  static final Paint _grayPaint = Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = const ColorFilter.matrix(_grayscale);
  static final Paint _haloPaint = Paint()
    ..colorFilter = const ColorFilter.mode(
      Color(0xE6101418),
      BlendMode.srcIn,
    )
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8);
  static final Paint _pulsePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  static final Paint _fallbackFill = Paint()..style = PaintingStyle.fill;
  static final Paint _fallbackStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  static final Paint _labelFill = Paint()..style = PaintingStyle.fill;
  static final Paint _labelBorder = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  final StationMarkerIndex index;
  final _PlacedStationStore store;
  final _LabelPainterCache labelCache;
  final ValueListenable<MapViewport> viewport;
  final MapType mapType;
  final List<Station> stations;
  final String? selectedCall;
  final bool showLabelsAlways;
  final bool isSatellite;
  final bool frozen;
  final int indexRevision;
  final Animation<double> pulse;

  StationMarkerPainter({
    required this.index,
    required this.store,
    required this.labelCache,
    required this.viewport,
    required this.mapType,
    required this.stations,
    required this.selectedCall,
    required this.showLabelsAlways,
    required this.isSatellite,
    this.frozen = false,
    this.indexRevision = 0,
    required this.pulse,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final vp = viewport.value;
    final transform = MapTransform(
      viewport: vp,
      mapType: mapType,
      size: size,
    );
    final placed = index.queryViewport(
      transform,
      selectedCall: selectedCall,
      limit: 900,
    );
    store.items = placed;
    if (placed.isEmpty) return;

    final showLabels = showLabelsAlways || placed.length <= 60 || vp.zoom >= 13;
    final now = DateTime.now();
    final pulseVal = pulse.value;
    final rot = vp.rot;
    final white = C.white;
    final grey = C.grey;
    final labelBg = isSatellite
        ? const Color(0xD9101418)
        : white.withValues(alpha: 0.92);
    final satBorder = Colors.white.withValues(alpha: 0.28);

    if (showLabels) {
      labelCache.syncTheme(isSatellite: isSatellite, fgLight: white);
      _labelFill.color = labelBg;
      if (isSatellite) _labelBorder.color = satBorder;
    }

    final ui.Image? atlas = AprsSymbolImages.atlas();

    for (final p in placed) {
      final s = p.station;
      final status = s.effectiveStatusAt(now);
      final sel = s.call == selectedCall;
      final offline = status == St.offline;
      final pulsing = status == St.moving || sel;
      final iconSize = sel ? 30.0 : 24.0;

      canvas.save();
      canvas.translate(p.position.dx, p.position.dy);
      if (rot != 0) canvas.rotate(-rot);

      if (pulsing && pulseVal > 0) {
        final radius = (sel ? 16.0 : 12.0) * (1.0 + pulseVal * 0.9);
        _pulsePaint.color = s.color.withValues(alpha: (1.0 - pulseVal) * 0.5);
        canvas.drawCircle(Offset.zero, radius, _pulsePaint);
      }

      final table = s.symbolTable.isEmpty ? '/' : s.symbolTable;
      final base = AprsSym.baseSlot(table, s.symbol);
      if (atlas != null && base >= 0) {
        final overlay = AprsSym.overlaySlot(table);
        final dst = Rect.fromCenter(
          center: Offset.zero,
          width: iconSize,
          height: iconSize,
        );
        if (isSatellite) {
          canvas.drawImageRect(
            atlas,
            AprsSymbolImages.srcRect(base),
            dst,
            _haloPaint,
          );
        }
        AprsSymbolImages.draw(
          canvas,
          atlas,
          base,
          overlay,
          dst,
          offline ? _grayPaint : _iconPaint,
        );
      } else {
        final r = sel ? 9.0 : 7.0;
        _fallbackFill.color = offline ? grey : s.color;
        _fallbackStroke.color = white;
        canvas.drawCircle(Offset.zero, r, _fallbackFill);
        canvas.drawCircle(Offset.zero, r, _fallbackStroke);
      }

      if (!sel && showLabels) {
        final tp = labelCache.get(s, isSatellite: isSatellite);
        final w = tp.width + 8.0;
        final h = tp.height + 2.0;
        final rect = Rect.fromLTWH(-w * 0.5, 12.0, w, h);
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
        canvas.drawRRect(rrect, _labelFill);
        if (!isSatellite) {
          _labelBorder.color = s.color.withValues(alpha: 0.5);
        }
        canvas.drawRRect(rrect, _labelBorder);
        tp.paint(canvas, Offset(-tp.width * 0.5, 13.0));
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant StationMarkerPainter old) {
    if (old.frozen != frozen) return true;
    if (old.mapType != mapType ||
        old.selectedCall != selectedCall ||
        old.showLabelsAlways != showLabelsAlways ||
        old.isSatellite != isSatellite ||
        !identical(old.viewport, viewport) ||
        !identical(old.pulse, pulse)) {
      return true;
    }
    if (frozen) return false;
    return old.indexRevision != indexRevision ||
        !identical(old.stations, stations);
  }
}

class _StationHitTarget extends SingleChildRenderObjectWidget {
  final bool Function(Offset position) hitTestStation;

  const _StationHitTarget({
    required this.hitTestStation,
    required super.child,
  });

  @override
  _RenderStationHitTarget createRenderObject(BuildContext context) =>
      _RenderStationHitTarget(hitTestStation);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStationHitTarget renderObject,
  ) {
    renderObject.hitTestStation = hitTestStation;
  }
}

class _RenderStationHitTarget extends RenderProxyBox {
  bool Function(Offset position) hitTestStation;

  _RenderStationHitTarget(this.hitTestStation);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position) || !hitTestStation(position)) {
      return false;
    }
    return super.hitTest(result, position: position);
  }
}
