import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../../../domain/repositories/station_stats_repository.dart';
import 'station_density.dart';
import 'station_heat_worker.dart';

typedef StationHeatQuery = List<StationPoint> Function(GeoRect bounds);
typedef StationHeatProject = ui.Offset Function(double lat, double lng);

class HeatFrameRequest {
  final Object dataKey;
  final int level;
  final double zoom;
  final double cellWorld;
  final double left, top, right, bottom;
  final GeoRect queryBounds;
  final double worldWidth;

  const HeatFrameRequest({
    required this.dataKey,
    required this.level,
    required this.zoom,
    required this.cellWorld,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.queryBounds,
    this.worldWidth = 0,
  });
}

class StationHeatController extends ChangeNotifier {
  static const int offloadPointsThreshold = 2000;
  static const int offloadCellsThreshold = 40000;

  StationHeatController({
    required TickerProvider vsync,
    required bool Function() powerSave,
    DateTime Function()? clock,
    Duration coalesceWindow = const Duration(milliseconds: 150),
    Duration powerSaveWindow = const Duration(milliseconds: 1000),
    Duration gestureWindow = const Duration(milliseconds: 140),
    Duration fadeDuration = const Duration(milliseconds: 240),
    Duration panFadeDuration = const Duration(milliseconds: 140),
    Duration firstFadeDuration = const Duration(milliseconds: 200),
  })  : _powerSave = powerSave,
        _now = clock ?? DateTime.now,
        _coalesceWindow = coalesceWindow,
        _powerSaveWindow = powerSaveWindow,
        _gestureWindow = gestureWindow,
        _fadeDuration = fadeDuration,
        _panFadeDuration = panFadeDuration,
        _firstFadeDuration = firstFadeDuration {
    _anim = AnimationController(vsync: vsync, duration: _fadeDuration);
    _anim.addListener(_onAnimTick);
    _anim.addStatusListener(_onAnimStatus);
  }

  final bool Function() _powerSave;
  final DateTime Function() _now;
  final Duration _coalesceWindow;
  final Duration _powerSaveWindow;
  final Duration _gestureWindow;
  final Duration _fadeDuration;
  final Duration _panFadeDuration;
  final Duration _firstFadeDuration;

  late final AnimationController _anim;
  final ValueNotifier<double> _transition = ValueNotifier<double>(1);

  ui.Image? _image;
  DensityGridSpec? _grid;
  ui.Image? _previousImage;
  DensityGridSpec? _previousGrid;

  Object? _builtDataKey;
  int? _builtLevel;
  Object? _builtPtsTag;
  int? _builtZoomBucket;
  double _builtZoom = 0;
  double _builtWorldWidth = 0;

  HeatFrameRequest? _lastReq;
  StationHeatQuery? _lastQuery;
  StationHeatProject? _lastProject;
  Object? _lastTag;

  HeatFrameRequest? _buildReq;
  Object? _buildTag;
  DensityGridSpec? _buildGrid;
  double _buildWorldWidth = 0;

  bool _building = false;
  bool _pending = false;
  bool _dirty = false;
  bool _disposed = false;
  int _generation = 0;

  Timer? _timer;
  DateTime? _lastViewAt;

  final Map<(double, double), ui.Offset> _projMap = {};
  Object? _projDataKey;
  Object? _projTag;
  Float32List? _fieldBuf;
  Float32List? _tmpBuf;
  Uint8List? _rgbaBuf;

  ui.Image? get image => _image;
  DensityGridSpec? get grid => _grid;
  ui.Image? get previousImage => _previousImage;
  DensityGridSpec? get previousGrid => _previousGrid;
  ValueListenable<double> get transition => _transition;

  bool _inGesture() {
    final last = _lastViewAt;
    if (last == null) return false;
    return _now().difference(last) < _gestureWindow;
  }

  bool _matchesBuilt(HeatFrameRequest req, Object ptsTag) {
    if (_image == null || _grid == null) return false;
    if (_builtDataKey != req.dataKey) return false;
    if (_builtLevel != req.level) return false;
    if (_builtPtsTag != ptsTag) return false;
    if (_builtWorldWidth != req.worldWidth) return false;
    if (_builtZoomBucket != (req.zoom * 2).round()) return false;
    if ((_builtZoom - req.zoom).abs() > 0.25) return false;
    return _grid!.covers(req.left, req.top, req.right, req.bottom);
  }

  bool _matchesBuilding(HeatFrameRequest req, Object ptsTag) {
    final b = _buildReq;
    if (b == null || _buildTag == null) return false;
    if (b.dataKey != req.dataKey) return false;
    if (b.level != req.level) return false;
    if (_buildTag != ptsTag) return false;
    if (_buildWorldWidth != req.worldWidth) return false;
    if ((b.zoom * 2).round() != (req.zoom * 2).round()) return false;
    if ((b.zoom - req.zoom).abs() > 0.25) return false;
    final g = _buildGrid;
    return g != null && g.covers(req.left, req.top, req.right, req.bottom);
  }

  void request(
    HeatFrameRequest req, {
    required StationHeatQuery query,
    required StationHeatProject project,
    required Object ptsTag,
  }) {
    if (_disposed) return;
    _lastReq = req;
    _lastQuery = query;
    _lastProject = project;
    _lastTag = ptsTag;
    if (_building) {
      if (!_matchesBuilding(req, ptsTag)) {
        _dirty = true;
        _pending = true;
      }
      return;
    }
    if (_matchesBuilt(req, ptsTag)) {
      _pending = false;
      _dirty = false;
      _timer?.cancel();
      _timer = null;
      return;
    }
    _pending = true;
    _dirty = true;
    if (_timer != null) return;
    if (_inGesture()) {
      _arm(_powerSave() ? _powerSaveWindow : _gestureWindow);
    } else {
      _arm(_powerSave() ? _powerSaveWindow : _coalesceWindow);
    }
  }

  void markViewChanged() {
    if (_disposed) return;
    _lastViewAt = _now();
    if (_building) return;
    final req = _lastReq;
    final tag = _lastTag;
    final stale = req != null && tag != null && !_matchesBuilt(req, tag);
    if (_pending || stale) {
      _pending = true;
      _dirty = true;
      _arm(_powerSave() ? _powerSaveWindow : _gestureWindow);
    }
  }

  void cancelPending() {
    _timer?.cancel();
    _timer = null;
    _pending = false;
    _dirty = false;
  }

  void _arm(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, _onTimer);
  }

  void _onTimer() {
    _timer = null;
    if (_disposed) return;
    if (_inGesture()) {
      final last = _lastViewAt!;
      final rem = _gestureWindow - _now().difference(last);
      _arm(rem > Duration.zero ? rem : const Duration(milliseconds: 1));
      return;
    }
    if (_building) {
      _dirty = true;
      _pending = true;
      return;
    }
    final req = _lastReq;
    final tag = _lastTag;
    if (req == null || tag == null) return;
    if (_matchesBuilt(req, tag)) {
      _pending = false;
      _dirty = false;
      return;
    }
    _pending = false;
    _dirty = false;
    _startBuild(req, _lastQuery!, _lastProject!, tag);
  }

  void _startBuild(
    HeatFrameRequest req,
    StationHeatQuery query,
    StationHeatProject project,
    Object ptsTag,
  ) {
    final spec = StationDensity.specFor(
      left: req.left,
      top: req.top,
      right: req.right,
      bottom: req.bottom,
      cell: req.cellWorld,
    );
    final grid = (_grid != null && _grid == spec) ? _grid! : spec;
    _building = true;
    _buildReq = req;
    _buildTag = ptsTag;
    _buildGrid = grid;
    _buildWorldWidth = req.worldWidth;
    final gen = ++_generation;
    final points = query(req.queryBounds);
    if (_projDataKey != req.dataKey || _projTag != ptsTag) {
      _projMap.clear();
      _projDataKey = req.dataKey;
      _projTag = ptsTag;
    }
    final buf = Float32List(points.length * 2);
    var n = 0;
    for (final p in points) {
      if (!p.lat.isFinite || !p.lng.isFinite) continue;
      if (p.lat == 0 && p.lng == 0) continue;
      final key = (p.lat, p.lng);
      var o = _projMap[key];
      if (o == null) {
        o = project(p.lat, p.lng);
        if (!o.dx.isFinite || !o.dy.isFinite) continue;
        if (_projMap.length > 500000) _projMap.clear();
        _projMap[key] = o;
      }
      buf[n++] = o.dx;
      buf[n++] = o.dy;
    }
    final pts = n == buf.length ? buf : Float32List.sublistView(buf, 0, n);
    final cols = grid.cols;
    final rows = grid.rows;
    final len = cols * rows;
    final blurWidth = StationDensity.blurWidthForLevel(req.level);
    final offload = (pts.length ~/ 2) >= offloadPointsThreshold ||
        len >= offloadCellsThreshold;
    if (offload) {
      unawaited(
        _buildOffloaded(pts, grid, blurWidth, req.worldWidth, gen, req, ptsTag),
      );
      return;
    }
    if (_fieldBuf == null || _fieldBuf!.length != len) {
      _fieldBuf = Float32List(len);
    }
    if (_tmpBuf == null || _tmpBuf!.length != len) {
      _tmpBuf = Float32List(len);
    }
    if (_rgbaBuf == null || _rgbaBuf!.length != len * 4) {
      _rgbaBuf = Uint8List(len * 4);
    }
    final rgba = StationDensity.buildRgba(
      pts,
      grid,
      blurWidth,
      field: _fieldBuf,
      tmp: _tmpBuf,
      rgba: _rgbaBuf,
      worldWidth: req.worldWidth,
    );
    densityImageFromRgba(rgba, cols, rows).then(
      (img) => _onImageDecoded(img, gen, req, ptsTag, grid),
      onError: (Object _, StackTrace __) => _onBuildFailed(gen),
    );
  }

  Future<void> _buildOffloaded(
    Float32List pts,
    DensityGridSpec grid,
    int blurWidth,
    double worldWidth,
    int gen,
    HeatFrameRequest req,
    Object ptsTag,
  ) async {
    try {
      final rgba = await buildDensityRgbaAsync(
        pts,
        grid,
        blurWidth,
        worldWidth: worldWidth,
      );
      if (_disposed || gen != _generation) return;
      final img = await densityImageFromRgba(rgba, grid.cols, grid.rows);
      _onImageDecoded(img, gen, req, ptsTag, grid);
    } catch (_) {
      _onBuildFailed(gen);
    }
  }

  void _onBuildFailed(int gen) {
    if (_disposed || gen != _generation) return;
    _building = false;
    _buildReq = null;
    _buildTag = null;
    _buildGrid = null;
    _buildWorldWidth = 0;
    final lastReq = _lastReq;
    final lastTag = _lastTag;
    if (lastReq != null &&
        lastTag != null &&
        !_matchesBuilt(lastReq, lastTag) &&
        _timer == null) {
      _pending = true;
      _dirty = true;
      _arm(_powerSave() ? _powerSaveWindow : _coalesceWindow);
    }
  }

  void _onImageDecoded(
    ui.Image img,
    int gen,
    HeatFrameRequest req,
    Object ptsTag,
    DensityGridSpec grid,
  ) {
    if (_disposed || gen != _generation) {
      img.dispose();
      return;
    }
    _building = false;
    _buildReq = null;
    _buildTag = null;
    _buildGrid = null;
    _buildWorldWidth = 0;
    final oldImg = _image;
    final oldGrid = _grid;
    final sameKind = _builtDataKey == req.dataKey &&
        _builtLevel == req.level &&
        _builtPtsTag == ptsTag &&
        _builtWorldWidth == req.worldWidth &&
        _builtZoomBucket == (req.zoom * 2).round();
    final hadImage = oldImg != null;
    if (_previousImage != null) {
      _previousImage!.dispose();
      _previousImage = null;
      _previousGrid = null;
    }
    _image = img;
    _grid = grid;
    _builtDataKey = req.dataKey;
    _builtLevel = req.level;
    _builtPtsTag = ptsTag;
    _builtZoomBucket = (req.zoom * 2).round();
    _builtZoom = req.zoom;
    _builtWorldWidth = req.worldWidth;
    if (_powerSave()) {
      if (oldImg != null) oldImg.dispose();
      if (_anim.isAnimating) _anim.stop();
      _transition.value = 1;
    } else {
      if (oldImg != null) {
        _previousImage = oldImg;
        _previousGrid = oldGrid;
      }
      _transition.value = 0;
      _anim.duration = !hadImage
          ? _firstFadeDuration
          : (sameKind ? _panFadeDuration : _fadeDuration);
      _anim.forward(from: 0);
    }
    notifyListeners();
    final lastReq = _lastReq ?? req;
    final lastTag = _lastTag ?? ptsTag;
    if (_dirty || !_matchesBuilt(lastReq, lastTag)) {
      _dirty = false;
      _pending = true;
      if (_timer == null) {
        _arm(
          _inGesture()
              ? (_powerSave() ? _powerSaveWindow : _gestureWindow)
              : (_powerSave() ? _powerSaveWindow : _coalesceWindow),
        );
      }
    }
  }

  void _onAnimTick() {
    _transition.value = Curves.easeOutCubic.transform(_anim.value);
    notifyListeners();
  }

  void _onAnimStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _transition.value = 1;
    _disposePrevious();
    notifyListeners();
  }

  void _disposePrevious() {
    _previousImage?.dispose();
    _previousImage = null;
    _previousGrid = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _timer?.cancel();
    _timer = null;
    _anim.removeListener(_onAnimTick);
    _anim.removeStatusListener(_onAnimStatus);
    _anim.dispose();
    _transition.dispose();
    _image?.dispose();
    _image = null;
    _previousImage?.dispose();
    _previousImage = null;
    _grid = null;
    _previousGrid = null;
    _lastReq = null;
    _lastQuery = null;
    _lastProject = null;
    _lastTag = null;
    _buildReq = null;
    _buildTag = null;
    _buildGrid = null;
    _projMap.clear();
    _projDataKey = null;
    _projTag = null;
    _fieldBuf = null;
    _tmpBuf = null;
    _rgbaBuf = null;
    super.dispose();
  }
}
