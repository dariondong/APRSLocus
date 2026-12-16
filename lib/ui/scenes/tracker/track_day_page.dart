import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../utils/coord.dart';
import '../../widgets/app_surface.dart';
import '../../../utils/geo.dart';
import '../../theme/theme.dart';
import '../map/tile_map.dart';

import '../../widgets/common_widgets.dart';
import '../../../model/track_log.dart';
import '../../../data/sources/track_log_store.dart';

String dayLabelText(BuildContext context, String day) {
  final s = S.of(context);
  final now = DateTime.now();
  if (day == TrackLogStore.dayKey(now)) return s.dateToday;
  if (day == TrackLogStore.dayKey(now.subtract(const Duration(days: 1)))) {
    return s.dateYesterday;
  }
  return day;
}

class TrackDayPage extends StatefulWidget {
  final DayTrack day;

  const TrackDayPage({super.key, required this.day});

  @override
  State<TrackDayPage> createState() => _TrackDayPageState();
}

class _TrackDayPageState extends State<TrackDayPage>
    with SingleTickerProviderStateMixin {
  static const double _gapCapSec = 45;

  static const double _followZoom = 15.0;

  late final MapSettingsRepository _settings;

  late Float64List _lx, _ly;
  late Float64List _animT;
  late Float64List _cumKm;
  double _totalAnim = 0;

  late (double, double) _base;
  bool _isGcj = false;
  int get _n => widget.day.points.length;

  double _zoom = 11;
  Offset _manualPan = Offset.zero;
  bool _follow = false;
  bool _fitDone = false;

  late final AnimationController _ac;
  bool _playing = false;
  double _speed = 1;
  bool _resumeAfterSeek = false;

  bool _chartOpen = true;

  final Set<String> _series = {'hr', 'spd', 'dist'};

  int _cN = 0;
  Float64List? _cHr, _cSpd, _cDist;

  final Path _donePath = Path();
  final Path _fullPath = Path();
  int _drawnTo = 0;
  int _rev = 0;

  @override
  void initState() {
    super.initState();
    _settings = context.read<MapSettingsRepository>();
    _prepare();
    _ac = AnimationController(vsync: this, duration: _baseDuration);
    _ac.addListener(() => setState(() {}));
    _ac.addStatusListener((st) {
      if (st == AnimationStatus.completed && _playing) {
        setState(() => _playing = false);
      }
    });
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  Duration get _baseDuration {
    final ms = (_n * 200).clamp(10000, 30000);
    return Duration(milliseconds: ms.toInt());
  }

  Duration get _scaledDuration => Duration(
      microseconds: (_baseDuration.inMicroseconds / _speed).round());

  MapType get _tileType {
    final want = _settings.mapType;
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

  MapProjection get _proj => projectionFor(_tileType);

  void _prepare() {
    final pts = widget.day.points;
    _isGcj = isGcjMapType(_tileType);
    final first = pts.isEmpty ? (0.0, 0.0) : _tc(pts.first.lat, pts.first.lng);
    _base = first;
    final c0 = _proj.latLngToPx(_base.$1, _base.$2, 0);

    _lx = Float64List(_n);
    _ly = Float64List(_n);
    _animT = Float64List(_n);
    _cumKm = Float64List(_n);

    var anim = 0.0;
    var km = 0.0;
    for (var i = 0; i < _n; i++) {
      final t = _tc(pts[i].lat, pts[i].lng);
      final p = _proj.latLngToPx(t.$1, t.$2, 0);
      _lx[i] = p.dx - c0.dx;
      _ly[i] = p.dy - c0.dy;
      if (i > 0) {
        final dt = pts[i].time
            .difference(pts[i - 1].time)
            .inMilliseconds
            .abs() /
            1000.0;
        anim += dt > _gapCapSec ? _gapCapSec : dt;
        km += haversine(
            pts[i - 1].lat, pts[i - 1].lng, pts[i].lat, pts[i].lng);
      }
      _animT[i] = anim;
      _cumKm[i] = km;
    }
    _totalAnim = anim;

    if (_n > 0) {
      _fullPath.moveTo(_lx[0], _ly[0]);
      for (var i = 1; i < _n; i++) {
        _fullPath.lineTo(_lx[i], _ly[i]);
      }
      _rev++;
    }
    _syncDrawn(0);
    _prepareCharts();
  }

  int get _index {
    if (_n < 2) return 0;
    if (_totalAnim <= 0) {
      return ((_ac.value * (_n - 1)).round()).clamp(0, _n - 1);
    }
    final t = _ac.value * _totalAnim;
    var lo = 0, hi = _n - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_animT[mid] <= t) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  Offset get _localOfIndex => Offset(_lx[_index], _ly[_index]);

  double get _zscale => math.pow(2.0, _zoom).toDouble();

  Offset get _pan {
    if (_follow && _n > 0) return _localOfIndex * -_zscale;
    return _manualPan;
  }

  void _ensureFit(Size size) {
    if (_fitDone) return;
    _fitDone = true;
    if (_n == 0) return;
    if (_n == 1) {
      _zoom = 15;
      return;
    }
    var minX = _lx[0], maxX = _lx[0], minY = _ly[0], maxY = _ly[0];
    for (var i = 1; i < _n; i++) {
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

  void _syncDrawn(int idx) {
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

  void _toggle() {
    if (_n < 2) return;
    if (_playing) {
      _ac.stop();
      setState(() => _playing = false);
      return;
    }
    if (_ac.value >= 1) _ac.value = 0;
    _ac.duration = _scaledDuration;
    _ac.forward();
    setState(() => _playing = true);
  }

  void _setSpeed(double s) {
    setState(() => _speed = s);
    if (_playing) {
      _ac.duration = _scaledDuration;
      _ac.forward();
    }
  }

  void _seek(double p) {
    _ac.value = p.clamp(0.0, 1.0);
    setState(() {});
  }

  void _toggleFollow() {
    setState(() {
      if (_follow) {
        _manualPan = _pan;
        _follow = false;
      } else {
        _follow = true;
        if (_zoom < _followZoom) _zoom = _followZoom;
      }
    });
  }

  static String _hms(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final day = widget.day;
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
        _ensureFit(size);
        final idx = _n == 0 ? 0 : _index;
        _syncDrawn(idx);
        final pan = _pan;
        return Stack(
          children: [
            Positioned.fill(
              child: TileMapView(
                centerLat: _base.$1,
                centerLng: _base.$2,
                zoom: _zoom,
                pan: pan,
                onPan: (d) => setState(() {
                  if (_follow) {
                    _manualPan = _pan;
                    _follow = false;
                  }
                  _manualPan += d;
                }),
                onViewChanged: (z, p) => setState(() {
                  _follow = false;
                  _zoom = z;
                  _manualPan = p;
                }),
                onZoomRequest: (z, p) => setState(() {
                  _zoom = z;
                  if (!_follow) _manualPan = p;
                }),
                onTap: (_) {},
                mapType: _tileType,
                cacheEnabled: _settings.tileCacheOn,
                offlineOnly: _settings.offlineOnly,
              ),
            ),
            if (_n > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ReplayPainter(
                      n: _n,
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
            if (_n < 2)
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
                    if (_chartOpen && _cN >= 2) ...[
                      _charts(s, idx),
                      const SizedBox(height: 8),
                    ],
                    _controls(s, idx),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _controls(S s, int idx) {
    final pts = widget.day.points;
    final p = pts.isEmpty ? null : pts[idx];
    final done = _ac.value >= 1;
    final label = _playing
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
                    onTap: _n < 2 ? null : _toggle,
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
                        _playing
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
                                '${fmtKm(_cumKm[idx])}',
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
                    onTap: _toggleFollow,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _follow ? C.blue : C.bgSoft,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                            color: _follow ? C.blue : C.border),
                      ),
                      child: Icon(
                        Icons.my_location_rounded,
                        size: 17,
                        color: _follow ? Colors.white : C.grey,
                      ),
                    ),
                  ),
                ),
                if (!_chartOpen) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: s.historyChartsShow,
                    child: GestureDetector(
                      onTap: () => setState(() => _chartOpen = true),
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
                value: _ac.value.clamp(0.0, 1.0),
                onChangeStart: _n < 2
                    ? null
                    : (_) {
                        _resumeAfterSeek = _playing;
                        if (_playing) {
                          _ac.stop();
                          setState(() => _playing = false);
                        }
                      },
                onChanged: _n < 2 ? null : _seek,
                onChangeEnd: (_) {
                  if (_resumeAfterSeek) _toggle();
                  _resumeAfterSeek = false;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Text(
                    '${fmtKm(_cumKm.isEmpty ? 0 : _cumKm[_n - 1])} · '
                    '${widget.day.count}',
                    style: ts(10, c: C.grey),
                  ),
                  const Spacer(),
                  for (final sp in const [0.5, 1.0, 2.0, 4.0]) ...[
                    GestureDetector(
                      onTap: () => _setSpeed(sp),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: _speed == sp ? C.blue : C.bgSoft,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                              color: _speed == sp ? C.blue : C.border),
                        ),
                        child: Text(
                          '×${sp == sp.roundToDouble() ? sp.toInt() : sp}',
                          style: ts(10,
                              c: _speed == sp ? Colors.white : C.grey,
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

  static const int _chartBuckets = 240;

  void _prepareCharts() {
    final pts = widget.day.points;
    if (pts.length < 2) {
      _cN = 0;
      _cHr = _cSpd = _cDist = null;
      return;
    }
    final buckets = math.min(_chartBuckets, pts.length);
    final rawHr = Float64List(buckets);
    final rawSpd = Float64List(buckets);
    final rawDist = Float64List(buckets);
    var hrLo = double.infinity, hrHi = -double.infinity;
    var spHi = 0.0;
    final distTotal = _cumKm[_n - 1];
    for (var b = 0; b < buckets; b++) {
      final from = (b * pts.length / buckets).floor();
      final to =
          math.min(pts.length, ((b + 1) * pts.length / buckets).ceil());
      var hrSum = 0, hrN = 0;
      var spMax = 0.0;
      var lastKm = 0.0;
      for (var i = from; i < to; i++) {
        final h = pts[i].hr;
        if (h != null && h > 0) {
          hrSum += h;
          hrN++;
        }
        if (pts[i].speedKmh > spMax) spMax = pts[i].speedKmh;
        lastKm = _cumKm[i];
      }
      final hrAvg = hrN == 0 ? double.nan : hrSum / hrN;
      rawHr[b] = hrAvg;
      rawSpd[b] = spMax;
      rawDist[b] = lastKm;
      if (hrN > 0) {
        if (hrAvg < hrLo) hrLo = hrAvg;
        if (hrAvg > hrHi) hrHi = hrAvg;
      }
      if (spMax > spHi) spHi = spMax;
    }
    _cN = buckets;
    _cHr = _normSeries(rawHr, hrLo, hrHi);
    _cSpd = _normSeries(rawSpd, 0, spHi);
    _cDist = _normSeries(rawDist, 0, distTotal);
  }

  static Float64List _normSeries(Float64List v, double lo, double hi) {
    final out = Float64List(v.length);
    final span = hi - lo;
    for (var i = 0; i < v.length; i++) {
      final x = v[i];
      if (x.isNaN) {
        out[i] = double.nan;
        continue;
      }
      out[i] = span <= 0 ? 0.5 : ((x - lo) / span).clamp(0.0, 1.0);
    }
    return out;
  }

  int get _chartCursor {
    if (_cN == 0 || _n == 0) return 0;
    return (((_index + 0.5) * _cN / _n).floor()).clamp(0, _cN - 1);
  }

  Widget _charts(S s, int idx) {
    final day = widget.day;
    final cur = _chartCursor;
    final rows = <Widget>[];
    if (_series.contains('hr') && day.hasHr) {
      rows.add(_chartRow(s.historyChartHr, _cHr, cur, C.red,
          '${day.minHr ?? 0}–${day.maxHr ?? 0}'));
    }
    if (_series.contains('spd')) {
      rows.add(_chartRow(s.historyChartSpeed, _cSpd, cur, C.blue,
          '${day.maxSpeedKmh.toStringAsFixed(0)} km/h'));
    }
    if (_series.contains('dist')) {
      rows.add(_chartRow(
          s.historyChartDist, _cDist, cur, C.green, fmtKm(day.distanceKm)));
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
                    onTap: () => setState(() => _chartOpen = false),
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
                if (day.hasHr) _seriesChip('hr', s.historyChartHr, C.red),
                _seriesChip('spd', s.historyChartSpeed, C.blue),
                _seriesChip('dist', s.historyChartDist, C.green),
              ],
            ),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _seriesChip(String key, String label, Color color) {
    final on = _series.contains(key);
    return GestureDetector(
      onTap: () => setState(() {
        if (on) {
          _series.remove(key);
        } else {
          _series.add(key);
        }
      }),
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
      String label, Float64List? data, int cur, Color color, String range) {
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
                  n: _cN,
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
