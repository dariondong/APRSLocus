import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/sources/track_log_store.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../model/track_log.dart';
import '../../../utils/coord.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../map/tile_map.dart';
import 'track_day_view_model.dart';

String dayLabelText(BuildContext context, String day) {
  final s = S.of(context);
  final now = DateTime.now();
  if (day == TrackLogStore.dayKey(now)) return s.dateToday;
  if (day == TrackLogStore.dayKey(now.subtract(const Duration(days: 1)))) {
    return s.dateYesterday;
  }
  return day;
}

class TrackDayPage extends StatelessWidget {
  final DayTrack day;
  final TrackDayViewModel? viewModel;

  const TrackDayPage({
    super.key,
    required this.day,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<TrackDayViewModel>.value(
        value: vm,
        child: const _TrackDayView(),
      );
    }
    return ChangeNotifierProvider<TrackDayViewModel>(
      create: (ctx) => TrackDayViewModel(
        settings: ctx.read<MapSettingsRepository>(),
        day: day,
      ),
      child: const _TrackDayView(),
    );
  }
}

class _TrackDayView extends StatefulWidget {
  const _TrackDayView();

  @override
  State<_TrackDayView> createState() => _TrackDayViewState();
}

class _TrackDayViewState extends State<_TrackDayView>
    with SingleTickerProviderStateMixin {
  static const double _followZoom = 15.0;

  late Float64List _lx, _ly;
  late (double, double) _base;
  MapType? _preparedTileType;
  DayTrack? _preparedDay;

  double _zoom = 11;
  Offset _manualPan = Offset.zero;
  bool _fitDone = false;

  late final AnimationController _ac;
  bool _resumeAfterSeek = false;

  final Path _donePath = Path();
  final Path _fullPath = Path();
  int _drawnTo = 0;
  int _rev = 0;

  @override
  void initState() {
    super.initState();
    final vm = context.read<TrackDayViewModel>();
    _prepare(vm.state);
    _ac = AnimationController(vsync: this, duration: vm.state.baseDuration);
    _ac.addListener(() {
      if (mounted) vm.setProgress(_ac.value);
    });
    _ac.addStatusListener((st) {
      if (st == AnimationStatus.completed && vm.state.playing) {
        vm.setPlaying(false);
      }
    });
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  MapType _tileTypeOf(TrackDayState state) {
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

  void _prepare(TrackDayState state) {
    final tileType = _tileTypeOf(state);
    if (identical(_preparedDay, state.day) && _preparedTileType == tileType) {
      return;
    }
    _preparedDay = state.day;
    _preparedTileType = tileType;

    final pts = state.day.points;
    final n = pts.length;
    final isGcj = isGcjMapType(tileType);
    final proj = projectionFor(tileType);
    (double, double) tc(double lat, double lng) =>
        isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

    final first = pts.isEmpty ? (0.0, 0.0) : tc(pts.first.lat, pts.first.lng);
    _base = first;
    final c0 = proj.latLngToPx(_base.$1, _base.$2, 0);

    _lx = Float64List(n);
    _ly = Float64List(n);

    for (var i = 0; i < n; i++) {
      final t = tc(pts[i].lat, pts[i].lng);
      final p = proj.latLngToPx(t.$1, t.$2, 0);
      _lx[i] = p.dx - c0.dx;
      _ly[i] = p.dy - c0.dy;
    }

    _fullPath.reset();
    if (n > 0) {
      _fullPath.moveTo(_lx[0], _ly[0]);
      for (var i = 1; i < n; i++) {
        _fullPath.lineTo(_lx[i], _ly[i]);
      }
      _rev++;
    }
    _drawnTo = 0;
    _donePath.reset();
    if (n > 0) _donePath.moveTo(_lx[0], _ly[0]);
    _fitDone = false;
  }

  Offset _localOfIndex(int idx) => Offset(_lx[idx], _ly[idx]);

  double get _zscale => math.pow(2.0, _zoom).toDouble();

  Offset _panOf(TrackDayState state) {
    if (state.follow && state.pointCount > 0) {
      return _localOfIndex(state.currentIndex) * -_zscale;
    }
    return _manualPan;
  }

  void _ensureFit(Size size, int n) {
    if (_fitDone) return;
    _fitDone = true;
    if (n == 0) return;
    if (n == 1) {
      _zoom = 15;
      return;
    }
    var minX = _lx[0], maxX = _lx[0], minY = _ly[0], maxY = _ly[0];
    for (var i = 1; i < n; i++) {
      if (_lx[i] < minX) minX = _lx[i];
      if (_lx[i] > maxX) maxX = _lx[i];
      if (_ly[i] < minY) minY = _ly[i];
      if (_ly[i] > maxY) maxY = _ly[i];
    }
    final availW = (size.width - 72).clamp(64.0, 100000.0);
    final availH = (size.height - 250).clamp(64.0, 100000.0);
    final spanX = math.max(maxX - minX, 1e-9);
    final spanY = math.max(maxY - minY, 1e-9);
    final z = math.min(
        math.log(availW / spanX) / math.ln2, math.log(availH / spanY) / math.ln2);
    _zoom = z.clamp(2.0, 18.0);
    final zs = math.pow(2.0, _zoom).toDouble();
    _manualPan = Offset(-(minX + maxX) / 2 * zs, -(minY + maxY) / 2 * zs);
  }

  void _syncDrawn(int idx, int n) {
    if (n == 0) return;
    if (idx < _drawnTo) {
      _donePath.reset();
      _donePath.moveTo(_lx[0], _ly[0]);
      for (var i = 1; i <= idx; i++) {
        _donePath.lineTo(_lx[i], _ly[i]);
      }
      _drawnTo = idx;
      _rev++;
      return;
    }
    if (idx == _drawnTo) return;
    for (var i = _drawnTo + 1; i <= idx; i++) {
      _donePath.lineTo(_lx[i], _ly[i]);
    }
    _drawnTo = idx;
    _rev++;
  }

  void _toggle(TrackDayViewModel vm, TrackDayState state) {
    if (!state.canPlay) return;
    if (state.playing) {
      _ac.stop();
      vm.setPlaying(false);
      return;
    }
    if (_ac.value >= 1) _ac.value = 0;
    _ac.duration = state.scaledDuration;
    _ac.forward();
    vm.setPlaying(true);
  }

  void _setSpeed(TrackDayViewModel vm, TrackDayState state, double s) {
    vm.setSpeed(s);
    if (state.playing) {
      _ac.duration = vm.state.scaledDuration;
      _ac.forward();
    }
  }

  void _seek(TrackDayViewModel vm, double p) {
    final clamped = p.clamp(0.0, 1.0);
    _ac.value = clamped;
    vm.setProgress(clamped);
  }

  void _toggleFollow(TrackDayViewModel vm, TrackDayState state) {
    if (state.follow) {
      _manualPan = _panOf(state);
      vm.setFollow(false);
    } else {
      if (_zoom < _followZoom) _zoom = _followZoom;
      vm.setFollow(true);
    }
  }

  static String _hms(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<TrackDayViewModel>();
    final state = context.watch<TrackDayViewModel>().state;
    _prepare(state);
    final day = state.day;
    final n = state.pointCount;
    final tileType = _tileTypeOf(state);
    return Scaffold(
      backgroundColor: C.pageFill,
      extendBodyBehindAppBar: true,
      appBar: MaterialAppBar(AppBar(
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
              child: Icon(Icons.route_rounded, color: C.green, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                dayLabelText(context, day.day),
                style: ts(16, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ), overWallpaper: false),
      body: LayoutBuilder(builder: (context, cons) {
        final size = Size(cons.maxWidth, cons.maxHeight);
        _ensureFit(size, n);
        final idx = state.currentIndex;
        _syncDrawn(idx, n);
        final pan = _panOf(state);
        return Stack(
          children: [
            Positioned.fill(
              child: TileMapView(
                centerLat: _base.$1,
                centerLng: _base.$2,
                zoom: _zoom,
                pan: pan,
                onPan: (d) {
                  setState(() {
                    if (state.follow) {
                      _manualPan = pan;
                      vm.setFollow(false);
                    }
                    _manualPan += d;
                  });
                },
                onViewChanged: (z, p) {
                  vm.setFollow(false);
                  setState(() {
                    _zoom = z;
                    _manualPan = p;
                  });
                },
                onZoomRequest: (z, p) => setState(() {
                  _zoom = z;
                  if (!state.follow) _manualPan = p;
                }),
                onTap: (_) {},
                mapType: tileType,
                cacheEnabled: state.tileCacheOn,
                offlineOnly: state.offlineOnly,
              ),
            ),
            if (n > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ReplayPainter(
                      n: n,
                      idx: idx,
                      lx: _lx,
                      ly: _ly,
                      zscale: _zscale,
                      origin: Offset(size.width / 2 + pan.dx,
                          size.height / 2 + pan.dy),
                      full: _fullPath,
                      done: _donePath,
                      course: day.points[idx].course,
                      rev: _rev,
                    ),
                  ),
                ),
              ),
            if (!state.canPlay)
              Center(
                child: MaterialSurface(
                  radius: 16,
                  blurSigma: C.chipBlur,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: C.chipFill,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 16, color: C.grey),
                        const SizedBox(width: 8),
                        Text(s.historyEmpty, style: ts(12, c: C.slate)),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.chartOpen && state.hasEnoughCharts) ...[
                      _charts(s, vm, state),
                      const SizedBox(height: 8),
                    ],
                    _controls(s, vm, state, idx),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _controls(
    S s,
    TrackDayViewModel vm,
    TrackDayState state,
    int idx,
  ) {
    final pts = state.day.points;
    final p = pts.isEmpty ? null : pts[idx];
    final done = state.isDone;
    final label = state.playing
        ? s.historyPause
        : (done ? s.historyReplay : s.historyPlay);
    return MaterialSurface(
      radius: 18,
      blurSigma: C.chipBlur,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Tooltip(
                  message: label,
                  child: GestureDetector(
                    onTap: state.canPlay ? () => _toggle(vm, state) : null,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: C.accentDeco(
                        radius: 12,
                        fallback: const [
                          Color(0xFF16A34A),
                          Color(0xFF0B7A37),
                        ],
                      ),
                      child: Icon(
                        state.playing
                            ? Icons.pause_rounded
                            : (done
                                ? Icons.replay_rounded
                                : Icons.play_arrow_rounded),
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p == null ? '--:--:--' : _hms(p.time),
                        style: ts(15, w: FontWeight.w800),
                      ),
                      Text(
                        p == null
                            ? ''
                            : '${p.speedKmh.toStringAsFixed(0)} km/h · '
                                '${fmtKm(state.cumKm[idx])}',
                        style: ts(10, c: C.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Tooltip(
                  message: s.historyFollow,
                  child: GestureDetector(
                    onTap: () => _toggleFollow(vm, state),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: state.follow ? C.blue : C.bgSoft,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                            color: state.follow ? C.blue : C.border),
                      ),
                      child: Icon(
                        Icons.my_location_rounded,
                        size: 17,
                        color: state.follow ? Colors.white : C.grey,
                      ),
                    ),
                  ),
                ),
                if (!state.chartOpen) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: s.historyChartsShow,
                    child: GestureDetector(
                      onTap: () => vm.setChartOpen(true),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: C.bgSoft,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: C.border),
                        ),
                        child: Icon(Icons.show_chart_rounded,
                            size: 17, color: C.grey),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: C.green,
                inactiveTrackColor: C.border,
                thumbColor: C.green,
                trackHeight: 3,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: state.progress.clamp(0.0, 1.0),
                onChangeStart: !state.canPlay
                    ? null
                    : (_) {
                        _resumeAfterSeek = state.playing;
                        if (state.playing) {
                          _ac.stop();
                          vm.setPlaying(false);
                        }
                      },
                onChanged: !state.canPlay ? null : (v) => _seek(vm, v),
                onChangeEnd: (_) {
                  if (_resumeAfterSeek) _toggle(vm, vm.state);
                  _resumeAfterSeek = false;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Text(
                    '${fmtKm(state.totalDistanceKm)} · ${state.day.count}',
                    style: ts(10, c: C.grey),
                  ),
                  const Spacer(),
                  for (final sp in const [0.5, 1.0, 2.0, 4.0]) ...[
                    GestureDetector(
                      onTap: () => _setSpeed(vm, state, sp),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: state.speed == sp ? C.blue : C.bgSoft,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                              color: state.speed == sp ? C.blue : C.border),
                        ),
                        child: Text(
                          '×${sp == sp.roundToDouble() ? sp.toInt() : sp}',
                          style: ts(10,
                              c: state.speed == sp ? Colors.white : C.grey,
                              w: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _charts(S s, TrackDayViewModel vm, TrackDayState state) {
    final day = state.day;
    final cur = state.chartCursor;
    final rows = <Widget>[];
    if (state.visibleSeries.contains('hr') && day.hasHr) {
      rows.add(_chartRow(
        s.historyChartHr,
        state.chartHr,
        state.chartBucketCount,
        cur,
        C.red,
        '${day.minHr ?? 0}–${day.maxHr ?? 0}',
      ));
    }
    if (state.visibleSeries.contains('spd')) {
      rows.add(_chartRow(
        s.historyChartSpeed,
        state.chartSpd,
        state.chartBucketCount,
        cur,
        C.blue,
        '${day.maxSpeedKmh.toStringAsFixed(0)} km/h',
      ));
    }
    if (state.visibleSeries.contains('dist')) {
      rows.add(_chartRow(
        s.historyChartDist,
        state.chartDist,
        state.chartBucketCount,
        cur,
        C.green,
        fmtKm(day.distanceKm),
      ));
    }
    return MaterialSurface(
      radius: 18,
      blurSigma: C.chipBlur,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart_rounded, size: 15, color: C.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(s.historyCharts,
                      style: ts(11, c: C.slate, w: FontWeight.w700)),
                ),
                Tooltip(
                  message: s.historyChartsHide,
                  child: GestureDetector(
                    onTap: () => vm.setChartOpen(false),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: C.bgSoft,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: C.border),
                      ),
                      child: Icon(Icons.visibility_off_rounded,
                          size: 15, color: C.grey),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (day.hasHr)
                  _seriesChip(vm, state, 'hr', s.historyChartHr, C.red),
                _seriesChip(vm, state, 'spd', s.historyChartSpeed, C.blue),
                _seriesChip(vm, state, 'dist', s.historyChartDist, C.green),
              ],
            ),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _seriesChip(
    TrackDayViewModel vm,
    TrackDayState state,
    String key,
    String label,
    Color color,
  ) {
    final on = state.visibleSeries.contains(key);
    return GestureDetector(
      onTap: () => vm.toggleSeries(key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: on ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: on ? color : C.border),
        ),
        child: Text(label,
            style: ts(10, c: on ? color : C.grey, w: FontWeight.w700)),
      ),
    );
  }

  Widget _chartRow(
    String label,
    Float64List? data,
    int bucketCount,
    int cur,
    Color color,
    String range,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(label,
                style: ts(10, c: color, w: FontWeight.w700)),
          ),
          Expanded(
            child: SizedBox(
              height: 34,
              child: CustomPaint(
                painter: _SeriesPainter(
                  data: data,
                  n: bucketCount,
                  cur: cur,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 76,
            child: Text(
              range,
              textAlign: TextAlign.right,
              style: ts(10, c: C.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplayPainter extends CustomPainter {
  final int n, idx;
  final Float64List lx, ly;
  final double zscale;
  final Offset origin;
  final Path full, done;
  final double? course;
  final int rev;

  _ReplayPainter({
    required this.n,
    required this.idx,
    required this.lx,
    required this.ly,
    required this.zscale,
    required this.origin,
    required this.full,
    required this.done,
    required this.course,
    required this.rev,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (n == 0) return;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(zscale);
    final w = 1 / zscale;

    if (n > 1) {
      canvas.drawPath(
        full,
        Paint()
          ..color = C.blue.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 * w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        done,
        Paint()
          ..color = C.green
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4 * w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawCircle(Offset(lx[0], ly[0]), 4 * w,
          Paint()..color = C.greyLight);
      canvas.drawCircle(Offset(lx[n - 1], ly[n - 1]), 4.5 * w,
          Paint()..color = C.orange);
    }

    final cur = Offset(lx[idx], ly[idx]);
    canvas.drawCircle(cur, 7.5 * w, Paint()..color = Colors.white);
    canvas.drawCircle(cur, 5 * w, Paint()..color = C.green);
    final c = course;
    if (c != null && c >= 0) {
      final rad = c * math.pi / 180;
      final dir = Offset(math.sin(rad), -math.cos(rad));
      final tip = cur + dir * (15 * w);
      final left = cur + Offset(-dir.dy, dir.dx) * (6 * w) + dir * (8 * w);
      final right = cur - Offset(-dir.dy, dir.dx) * (6 * w) + dir * (8 * w);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(right.dx, right.dy)
          ..close(),
        Paint()..color = C.green,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ReplayPainter old) =>
      old.rev != rev ||
      old.idx != idx ||
      old.zscale != zscale ||
      old.origin != origin ||
      old.course != course ||
      !identical(old.lx, lx);
}

class _SeriesPainter extends CustomPainter {
  final Float64List? data;
  final int n;
  final int cur;
  final Color color;

  _SeriesPainter({
    required this.data,
    required this.n,
    required this.cur,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final d = data;
    if (d == null || n < 2 || d.length < 2) return;
    final dx = size.width / (n - 1);
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      Paint()
        ..color = C.border
        ..strokeWidth = 1,
    );
    final path = Path();
    var pen = false;
    for (var i = 0; i < n; i++) {
      final v = d[i];
      if (v.isNaN) {
        pen = false;
        continue;
      }
      final x = i * dx;
      final y = size.height - 2 - v.clamp(0.0, 1.0) * (size.height - 4);
      if (pen) {
        path.lineTo(x, y);
      } else {
        path.moveTo(x, y);
        pen = true;
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
    if (cur >= 0 && cur < n) {
      final x = cur * dx;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = color.withValues(alpha: 0.55)
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SeriesPainter old) =>
      old.cur != cur || !identical(old.data, data) || old.color != color;
}
