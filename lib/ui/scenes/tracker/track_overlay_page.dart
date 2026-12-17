import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/backup_io.dart' if (dart.library.html) '../../../data/platform/backup_io_web.dart' as backup_io;
import '../../../data/sources/track_log_store.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../model/track_log.dart';
import '../../../utils/coord.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../map/tile_map.dart';
import 'track_day_page.dart' show dayLabelText;
import 'track_overlay_view_model.dart';

class TrackOverlayPage extends StatelessWidget {
  final TrackOverlayViewModel? viewModel;

  const TrackOverlayPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<TrackOverlayViewModel>.value(
        value: vm,
        child: const _TrackOverlayView(),
      );
    }
    return ChangeNotifierProvider<TrackOverlayViewModel>(
      create: (ctx) => TrackOverlayViewModel(
        settings: ctx.read<MapSettingsRepository>(),
        loadDays: TrackLogStore.instance.loadAll,
        saveImage: backup_io.saveImageBytes,
        shareImage: backup_io.shareImageBytes,
      ),
      child: const _TrackOverlayView(),
    );
  }
}

class _DayLine {
  final DayTrack day;
  final Color color;
  final Path path;

  const _DayLine(this.day, this.color, this.path);
}

class _TrackOverlayView extends StatefulWidget {
  const _TrackOverlayView();

  @override
  State<_TrackOverlayView> createState() => _TrackOverlayViewState();
}

class _TrackOverlayViewState extends State<_TrackOverlayView> {
  final GlobalKey _shotKey = GlobalKey();

  List<_DayLine> _lines = const [];
  List<DayTrack>? _lastDays;
  MapType? _lastTileType;
  Set<String> _lastHidden = const <String>{};

  double _zoom = 11;
  Offset _pan = Offset.zero;
  bool _fitDone = false;

  bool _isGcj = false;
  (double, double) _base = (0, 0);
  double _minX = 0, _maxX = 0, _minY = 0, _maxY = 0;

  MapType _tileTypeOf(TrackOverlayState state) {
    final want = state.mapType;
    for (final t in MapType.values) {
      if (t.name == want) {
        if (t == MapType.vector || t == MapType.vector_positron) {
          return MapType.osm;
        }
        return t;
      }
    }
    return MapType.gaode;
  }

  (double, double) _tc(double lat, double lng) =>
      _isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  static Color _colorOf(int i) {
    final palette = <Color>[
      C.blue,
      C.green,
      C.orange,
      C.purple,
      C.cyan,
      C.red,
      C.indigo,
      C.yellow,
    ];
    return palette[i % palette.length];
  }

  void _syncGeometry(TrackOverlayState state, MapType tileType) {
    final daysChanged = !identical(_lastDays, state.days);
    final tileChanged = _lastTileType != tileType;
    if (daysChanged || tileChanged) {
      _lastDays = state.days;
      _lastTileType = tileType;
      _lines = _buildLines(state.days, tileType);
      _fitDone = false;
    }
    if (!setEquals(_lastHidden, state.hiddenDays)) {
      _lastHidden = state.hiddenDays;
      _fitDone = false;
    }
  }

  List<_DayLine> _buildLines(List<DayTrack> days, MapType tileType) {
    _isGcj = isGcjMapType(tileType);
    final proj = projectionFor(tileType);
    final firstPt = days.isEmpty ? null : days.first.points.first;
    _base = firstPt == null ? (0, 0) : _tc(firstPt.lat, firstPt.lng);
    final basePx = proj.latLngToPx(_base.$1, _base.$2, 0);
    var minX = 0.0, maxX = 0.0, minY = 0.0, maxY = 0.0;
    final lines = <_DayLine>[];
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final path = Path();
      var started = false;
      for (final p in d.points) {
        final t = _tc(p.lat, p.lng);
        final px = proj.latLngToPx(t.$1, t.$2, 0);
        final x = px.dx - basePx.dx;
        final y = px.dy - basePx.dy;
        if (!started) {
          path.moveTo(x, y);
          started = true;
        } else {
          path.lineTo(x, y);
        }
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
      lines.add(_DayLine(d, _colorOf(i), path));
    }
    _minX = minX;
    _maxX = maxX;
    _minY = minY;
    _maxY = maxY;
    return lines;
  }

  void _ensureFit(Size size, Set<String> hiddenDays) {
    if (_fitDone) return;
    _fitDone = true;
    if (_lines.isEmpty) return;
    var loX = _minX, hiX = _maxX, loY = _minY, hiY = _maxY;
    var any = false;
    for (final l in _lines) {
      if (hiddenDays.contains(l.day.day)) continue;
      final b = l.path.getBounds();
      if (b.isEmpty) continue;
      if (!any) {
        loX = b.left;
        hiX = b.right;
        loY = b.top;
        hiY = b.bottom;
        any = true;
      } else {
        loX = math.min(loX, b.left);
        hiX = math.max(hiX, b.right);
        loY = math.min(loY, b.top);
        hiY = math.max(hiY, b.bottom);
      }
    }
    final availW = (size.width - 64).clamp(64.0, 100000.0);
    final availH = (size.height - 220).clamp(64.0, 100000.0);
    final spanX = math.max(hiX - loX, 1e-9);
    final spanY = math.max(hiY - loY, 1e-9);
    final z = math.min(math.log(availW / spanX) / math.ln2,
        math.log(availH / spanY) / math.ln2);
    _zoom = z.clamp(2.0, 18.0);
    final zs = math.pow(2.0, _zoom).toDouble();
    _pan = Offset(-(loX + hiX) / 2 * zs, -(loY + hiY) / 2 * zs);
  }

  Future<List<int>?> _capturePng() async {
    final obj = _shotKey.currentContext?.findRenderObject();
    if (obj is! RenderRepaintBoundary) return null;
    try {
      final img = await obj.toImage(pixelRatio: 2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      if (data == null) return null;
      return data.buffer.asUint8List();
    } on Object catch (error) {
      debugPrint('TrackOverlayPage capturePng failed: $error');
      return null;
    }
  }

  Future<void> _export(TrackOverlayViewModel vm) async {
    if (vm.state.busy) return;
    final s = S.of(context);
    final bytes = await _capturePng();
    if (!mounted) return;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.historyOverlayExportFailed)),
      );
      return;
    }
    await vm.exportCommand.execute(bytes);
    if (!mounted) return;
    final res = vm.exportCommand.result;
    final path = res is Ok<String?> ? res.value : null;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(path == null
          ? s.historyOverlayExportFailed
          : s.gpxSavedTo(path)),
    ));
  }

  Future<void> _share(TrackOverlayViewModel vm) async {
    if (vm.state.busy) return;
    final s = S.of(context);
    final bytes = await _capturePng();
    if (!mounted) return;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.historyOverlayExportFailed)),
      );
      return;
    }
    await vm.shareCommand.execute(bytes);
    if (!mounted) return;
    final res = vm.shareCommand.result;
    final ok = res is Ok<bool> && res.value;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.historyOverlayExportFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<TrackOverlayViewModel>();
    final state = context.watch<TrackOverlayViewModel>().state;
    final tileType = _tileTypeOf(state);
    if (!state.loading) {
      _syncGeometry(state, tileType);
    }
    final zscale = math.pow(2.0, _zoom).toDouble();
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.slate),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: C.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.layers_rounded, color: C.green, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.historyOverlay,
                  style: ts(16, w: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            if (backup_io.shareImageSupported)
              IconButton(
                tooltip: s.historyOverlayShare,
                onPressed: state.busy ? null : () => _share(vm),
                icon: Icon(Icons.ios_share_rounded, color: C.blue),
              ),
            IconButton(
              tooltip: s.historyOverlayExport,
              onPressed: state.busy ? null : () => _export(vm),
              icon: Icon(Icons.image_outlined, color: C.green),
            ),
          ],
        ),
        overWallpaper: false,
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(builder: (context, cons) {
              final size = Size(cons.maxWidth, cons.maxHeight);
              _ensureFit(size, state.hiddenDays);
              if (_lines.isEmpty) return _emptyCard();
              return RepaintBoundary(
                key: _shotKey,
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(builder: (ctx2, mc) {
                        final msize = Size(mc.maxWidth, mc.maxHeight);
                        return Stack(children: [
                          Positioned.fill(
                            child: TileMapView(
                              centerLat: _base.$1,
                              centerLng: _base.$2,
                              zoom: _zoom,
                              pan: _pan,
                              onPan: (d) => setState(() => _pan += d),
                              onViewChanged: (z, p) => setState(() {
                                _zoom = z;
                                _pan = p;
                              }),
                              onZoomRequest: (z, p) => setState(() {
                                _zoom = z;
                                _pan = p;
                              }),
                              onTap: (_) {},
                              mapType: tileType,
                              cacheEnabled: state.tileCacheOn,
                              offlineOnly: state.offlineOnly,
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _OverlayPainter(
                                  lines: _lines,
                                  off: state.hiddenDays,
                                  zscale: zscale,
                                  origin: Offset(msize.width / 2 + _pan.dx,
                                      msize.height / 2 + _pan.dy),
                                  rev: state.hiddenDays.length,
                                ),
                              ),
                            ),
                          ),
                        ]);
                      }),
                    ),
                    _legend(s, vm, state),
                  ],
                ),
              );
            }),
    );
  }

  Widget _emptyCard() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDeco(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.route_rounded, size: 34, color: C.grey),
              const SizedBox(height: 10),
              Text(S.of(context).historyOverlayEmpty,
                  textAlign: TextAlign.center,
                  style: ts(12, c: C.slate, h: 1.6)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(S s, TrackOverlayViewModel vm, TrackOverlayState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14, 10, 14, 10 + MediaQuery.of(context).viewPadding.bottom),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.layers_rounded, size: 14, color: C.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.historyOverlaySummary(
                    '${state.visibleDayCount}',
                    '${_lines.length}',
                    fmtKm(state.visibleDistanceKm),
                  ),
                  style: ts(11, c: C.slate, w: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (state.hasHiddenDays)
                GestureDetector(
                  onTap: vm.showAllDays,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: C.greenBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(s.historyOverlayAll,
                        style: ts(10, c: C.green, w: FontWeight.w700)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 104),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final l in _lines) _dayChip(vm, state, l),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayChip(
    TrackOverlayViewModel vm,
    TrackOverlayState state,
    _DayLine l,
  ) {
    final on = state.isDayVisible(l.day.day);
    final full = dayLabelText(context, l.day.day);
    final oneYear = _lines.isNotEmpty &&
        _lines.first.day.day.substring(0, 4) == l.day.day.substring(0, 4);
    final label = oneYear && full.length >= 10 ? full.substring(5) : full;
    return GestureDetector(
      onTap: () => vm.toggleDay(l.day.day),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: on ? l.color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: on ? l.color : C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: on ? l.color : C.greyLight,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: ts(10,
                  c: on ? l.color : C.grey,
                  w: FontWeight.w700),
            ),
            const SizedBox(width: 5),
            Text(
              fmtKm(l.day.distanceKm),
              style: ts(10, c: on ? C.slate : C.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final List<_DayLine> lines;
  final Set<String> off;
  final double zscale;
  final Offset origin;

  final int rev;

  const _OverlayPainter({
    required this.lines,
    required this.off,
    required this.zscale,
    required this.origin,
    required this.rev,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(zscale);
    for (var i = lines.length - 1; i >= 0; i--) {
      final l = lines[i];
      if (off.contains(l.day.day)) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (i == 0 ? 2.6 : 1.8) / zscale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = l.color.withValues(alpha: i == 0 ? 0.95 : 0.75);
      canvas.drawPath(l.path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter old) =>
      old.zscale != zscale ||
      old.origin != origin ||
      old.rev != rev ||
      old.lines.length != lines.length;

  @override
  bool hitTest(Offset position) => false;
}
