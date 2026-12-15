import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/guide.dart';
import '../../../model/station.dart';
import '../../../model/track_point.dart';
import '../../../model/chat_group.dart';
import '../../../utils/geo.dart';
import '../../../utils/pos_quality.dart';
import '../settings/settings_pages.dart';
import 'map_links.dart';
import '../../../state.dart';
import '../../widgets/common_widgets.dart';
import 'station_detail.dart';
import '../../widgets/station_note.dart';
import 'tile_map.dart';
import 'vector_map.dart';
import 'immersive_page.dart';
import 'strategy_map_page.dart';
import '../tracker/track_groups_sheet.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import 'map_rail.dart';
import 'map_toolbar.dart';
import '../../widgets/device_quick_chip.dart';
import '../../widgets/app_surface.dart';

import 'onair_page.dart';

import '../../presentation/station_presentation.dart';
import '../../../domain/station/station_filter_matcher.dart';
import '../../../model/onair.dart';
import '../../../model/satellite.dart';
import '../../../domain/satellite/orbit.dart';

class MapPage extends StatefulWidget {
  final AppState state;
  final String searchQuery;

  final double topInset;

  final double bottomInset;

  final double leftInset;

  final bool isActive;

  final bool frozen;
  const MapPage({
    super.key,
    required this.state,
    this.searchQuery = '',
    this.isActive = true,
    this.frozen = false,
    this.topInset = 0,
    this.bottomInset = 0,
    this.leftInset = 0,
  });
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with TickerProviderStateMixin {
  double _zoom = 11.0;
  Offset _pan = Offset.zero;
  bool _showTracks = true;
  bool _heatEnabled = true;

  int get _followMode => widget.state.mapFollowMode;

  bool get _followMe => _followMode > 0;

  late final AnimationController _rotCtrl;
  Tween<double> _rotTween = Tween<double>(begin: 0, end: 0);
  double _rot = 0;
  double _rotCos = 1;
  double _rotSin = 0;

  double _rotWant = 0;

  double _diag = 0;

  Offset? _dragStart;
  static const double _heatZoom = 9.0;
  Size _lastSize = Size.zero;

  _OverlayInsetClipper _ovClip =
      _OverlayInsetClipper(left: 0, top: 0, bottom: 0);

  MapType get _currentMapType => MapType.values.firstWhere(
    (t) => t.name == widget.state.mapType,
    orElse: () => MapType.gaode,
  );

  bool get _isSat => isSatelliteMapType(_currentMapType);

  bool get _isVector =>
      _currentMapType == MapType.vector ||
      _currentMapType == MapType.vector_positron;

  bool get _usePluginMap => _isVector;

  bool get _showHeatmap =>
      _heatEnabled &&
      _zoom <= _heatZoom &&
      _visible.length >= 10;

  Station? _selected;
  final ValueNotifier<Offset?> _hover = ValueNotifier(null);


  late final AnimationController _pulse;
  AnimationController? _viewAnim;
  double _fromZoom = 11.0;
  Offset _fromPan = Offset.zero;
  double _toZoom = 11.0;
  Offset _toPan = Offset.zero;

  bool _didInitView = false;
  String? _lastFocusedCall;
  int _lastFocusSeq = -1;

  int _lastStrategyJumpSeq = 0;
  int _lastPickSeq = -1;
  bool _pickMode = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _rotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(_onRotTick);
  }

  void _syncPulse() {
    if (widget.state.powerSave || C.perfMode) {
      if (_pulse.isAnimating) {
        _pulse.stop();
        _forceMarkerRebuild = true;
      }
      return;
    }
    final sel = _selected?.call;
    var moving = 0;
    for (final s in _visible) {
      if (s.effectiveStatus == St.moving) moving++;
    }
    final desktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    final need = sel != null || (!desktop && moving > 0);
    if (moving > 12) {
      if (_pulse.isAnimating) {
        _pulse.stop();
        _forceMarkerRebuild = true;
      }
      return;
    }
    if (need && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!need && _pulse.isAnimating) {
      _pulse.stop();
      _forceMarkerRebuild = true;
    }
  }

  @override
  void didUpdateWidget(covariant MapPage old) {
    super.didUpdateWidget(old);
    if (old.frozen && !widget.frozen) _forceMarkerRebuild = true;
  }

  @override
  void dispose() {
    _cancelAnim();
    _pulse.dispose();
    _rotCtrl.dispose();
    _hover.dispose();
    super.dispose();
  }

  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  bool get _isGcjTile => !_usePluginMap && isGcjMapType(_currentMapType);

  (double, double) get _projBase =>
      _isGcjTile ? _gcjBase : (_baseLat, _baseLng);

  final Map<String, (double, double)> _gcjCache = {};

  (double, double) _toTileCoord(double lat, double lng) {
    if (!_isGcjTile) return (lat, lng);
    final key = '${lat.toStringAsFixed(6)}|${lng.toStringAsFixed(6)}';
    final v = _gcjCache[key];
    if (v != null) return v;
    if (_gcjCache.length > 3000) _gcjCache.clear();
    final r = Gcj.wgsToGcj(lat, lng);
    _gcjCache[key] = r;
    return r;
  }

  MapProjection get _proj => projectionFor(_currentMapType);

  static double _nearest(double target, double ref) {
    var d = (target - ref) % (2 * math.pi);
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    return ref + d;
  }

  Offset _spin(Offset p, Offset c) {
    final d = p - c;
    return Offset(
      c.dx + d.dx * _rotCos - d.dy * _rotSin,
      c.dy + d.dx * _rotSin + d.dy * _rotCos,
    );
  }

  Offset _toScreen(double lat, double lng, Size size) {
    final g = _toTileCoord(lat, lng);
    final b = _projBase;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, _zoom);
    final raw = Offset(
      p.dx - c.dx + size.width / 2 + _pan.dx,
      p.dy - c.dy + size.height / 2 + _pan.dy,
    );
    return _rot == 0 ? raw : _spin(raw, size.center(Offset.zero));
  }

  Offset _canvasToPage(Offset local, Size size) {
    if (_rot == 0 || _diag <= 0) return local;
    final c = Offset(_diag / 2, _diag / 2);
    return size.center(Offset.zero) + (_spin(local, c) - c);
  }

  (double, double) _pageToLatLng(Offset pagePoint, Size size) {
    if (_rot == 0) return _screenToLatLng(pagePoint, size);
    final c = size.center(Offset.zero);
    final d = pagePoint - c;
    return _screenToLatLng(
      Offset(
        c.dx + d.dx * _rotCos + d.dy * _rotSin,
        c.dy - d.dx * _rotSin + d.dy * _rotCos,
      ),
      size,
    );
  }

  void _syncRot() {
    final st = widget.state;
    final course = st.myCourse;
    final moving = (st.mySpeed ?? 0) > 0.5;
    final bool headingUp = _followMode == 2 &&
        !_isVector &&
        st.myHasFix &&
        course != null &&
        course >= 0 &&
        moving;
    final double want = headingUp ? -course * math.pi / 180 : 0.0;
    if (want == _rotWant) return;
    _rotWant = want;
    _rotTween = Tween<double>(begin: _rot, end: _nearest(want, _rot));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _rotCtrl.forward(from: 0);
    });
  }

  void _onRotTick() {
    final r = _rotTween.evaluate(_rotCtrl);
    if (r == _rot) return;
    setState(() {
      _rot = r;
      _rotCos = math.cos(r);
      _rotSin = math.sin(r);
    });
  }

  Widget _mapCanvas(Size size, Widget child) {
    if (_rot == 0 || _diag <= 0) return child;
    return ClipRect(
      child: Transform.rotate(
        angle: _rot,
        child: OverflowBox(
          minWidth: _diag,
          maxWidth: _diag,
          minHeight: _diag,
          maxHeight: _diag,
          child: SizedBox(width: _diag, height: _diag, child: child),
        ),
      ),
    );
  }

  (double, double) _screenToLatLng(Offset screen, Size size) {
    final b = _projBase;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = Offset(
      screen.dx + c.dx - size.width / 2 - _pan.dx,
      screen.dy + c.dy - size.height / 2 - _pan.dy,
    );
    final g = _proj.pxToLatLng(p, _zoom);
    if (_isGcjTile) {
      if (widget.state.coordDatum == 'gcj') return (g.$1, wrapLng(g.$2));
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  Offset _panFor(double lat, double lng, double zoom) {
    final g = _toTileCoord(lat, lng);
    final b = _projBase;
    final c = _proj.latLngToPx(b.$1, b.$2, zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  String get _scaleText {
    const pxLen = 120.0;
    final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, _zoom);
    final a = _proj.pxToLatLng(c, _zoom);
    final b = _proj.pxToLatLng(Offset(c.dx + pxLen, c.dy), _zoom);
    final km = haversine(a.$1, a.$2, b.$1, b.$2);
    if (km >= 100) return '${km.toStringAsFixed(1)} km';
    if (km >= 1) return '${km.toStringAsFixed(0)} km';
    return '${(km * 1000).toStringAsFixed(0)} m';
  }


  void _cancelAnim() {
    final a = _viewAnim;
    if (a == null) return;
    _viewAnim = null;
    try {
      if (a.isAnimating) a.stop();
      a.dispose();
    } catch (_) {}
  }

  void _animateTo(double zoom, Offset pan) {
    _cancelAnim();
    _fromZoom = _zoom;
    _fromPan = _pan;
    _toZoom = zoom;
    _toPan = pan;
    final ref = _fromZoom;
    final b = _projBase;
    final c1 = _proj.latLngToPx(b.$1, b.$2, _fromZoom);
    final c2 = _proj.latLngToPx(b.$1, b.$2, _toZoom);
    final wc1 = (c1 - _fromPan) * math.pow(2, ref - _fromZoom).toDouble();
    final wc2 = (c2 - _toPan) * math.pow(2, ref - _toZoom).toDouble();

    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    ctrl.addListener(() {
      final t = Curves.easeOutCubic.transform(ctrl.value);
      final z = _fromZoom + (_toZoom - _fromZoom) * t;
      final wc = Offset.lerp(wc1, wc2, t)!;
      final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, z);
      setState(() {
        _zoom = z;
        _pan = c - wc * math.pow(2, z - ref).toDouble();
      });
    });
    ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed && _viewAnim == ctrl) {
        _viewAnim = null;
        try {
          ctrl.dispose();
        } catch (_) {}
      }
    });
    _viewAnim = ctrl;
    ctrl.forward();
  }

  void _setView(double zoom, Offset pan) {
    _cancelAnim();
    setState(() {
      _zoom = zoom;
      _pan = pan;
    });
  }

  void _panDelta(Offset delta) {
    _cancelAnim();
    setState(() => _pan += delta);
  }

  Offset _panForCenter(double newZoom) {
    final sf = math.pow(2, newZoom - _zoom).toDouble();
    return _pan * sf;
  }

  Set<TypeGroup> get _hiddenTypes => widget.state.mapHiddenTypes;

  int _visibleStationsVersion = -1;
  int _visibleFilterHash = 0;
  List<Station> _visibleCache = const [];

  List<Station> get _visible {
    final sv = widget.state.stationsVersion;
    final q = widget.searchQuery.trim().toLowerCase();
    final filterHash = Object.hash(
      q,
      Object.hashAll(_hiddenTypes),
      Object.hashAll(widget.state.receiveCountries),
      widget.state.receiveOthers,
      widget.state.applyFilterToMap,
      widget.state.mapOnlyOnAir,
      widget.state.stationFilter.key,
      widget.state.mapRecentHours,
    );
    if (sv == _visibleStationsVersion && filterHash == _visibleFilterHash) {
      return _visibleCache;
    }
    var list = widget.state.stations;
    list = list.where(widget.state.stationAllowedFor).toList();
    final recentH = widget.state.mapRecentHours;
    if (recentH > 0) {
      final cutoff = DateTime.now().subtract(Duration(hours: recentH));
      final me = widget.state.myFullCall.toUpperCase();
      list = list
          .where((s) =>
              s.favorite ||
              s.manual ||
              s.call.toUpperCase() == me ||
              !s.lastHeard.isBefore(cutoff))
          .toList();
    }
    if (q.isNotEmpty) {
      list = list
          .where(
            (s) =>
                s.call.toLowerCase().contains(q) ||
                s.typeName.contains(q) ||
                s.alias.contains(q) ||
                (s.deviceName ?? '').toLowerCase().contains(q),
          )
          .toList();
    }
    if (_hiddenTypes.isNotEmpty) {
      list = list.where((s) => !_hiddenTypes.contains(s.typeGroup)).toList();
    }
    if (widget.state.mapOnlyOnAir) {
      list = list.where((s) => OnAirInfo.decode(s.comment) != null).toList();
    }
    final st = widget.state;
    if (st.applyFilterToMap && !st.stationFilter.isEmpty) {
      list = list.where(st.stationFilter.matches).toList();
    }
    _visibleStationsVersion = sv;
    _visibleFilterHash = filterHash;
    _visibleCache = list;
    return list;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        _handleViewFocus();
        _handleStrategyJump();
        if (widget.state.pickSeq != _lastPickSeq) {
          _lastPickSeq = widget.state.pickSeq;
          final newPick = widget.state.pickMode;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pickMode != newPick)
              setState(() => _pickMode = newPick);
          });
        }
        return LayoutBuilder(
          builder: (ctx, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            _lastSize = size;
            if (size.width > 0 && size.height > 0) {
              _diag = math.sqrt(
                size.width * size.width + size.height * size.height,
              );
            }
            final st0 = widget.state;
            if (_followMe &&
                st0.myHasFix &&
                st0.myLat != null &&
                st0.myLng != null) {
              _pan = _panFor(st0.myLat!, st0.myLng!, _zoom);
            }
            _syncRot();
            final vis = _visible;
            final searched = widget.searchQuery.trim().isNotEmpty;
            final double padBottom = MediaQuery.of(context).padding.bottom;
            final double padRight = MediaQuery.of(context).padding.right;
            final MapToolbarLayout tools = MapToolbar.layout(
              height: size.height,
              topInset: widget.topInset,
              bottomInset: widget.bottomInset,
              padBottom: padBottom,
              beaconOn: widget.state.connected && widget.state.myHasFix,
            );
            final double topBase = tools.topBase;
            final int toolbarCols = tools.cols;
            final bool roomForBottom = tools.roomForBottom;
            final double rightGutter = tools.rightGutter;
            final double railBottom = tools.roomForBottom
                ? tools.barsTop - 8
                : size.height - 14 - padBottom;
            _ovClip = _OverlayInsetClipper(
              left: widget.leftInset,
              top: widget.topInset,
              bottom: tools.clipBottom,
            );
            if (widget.frozen) {
              if (_pulse.isAnimating) {
                _pulse.stop();
                _forceMarkerRebuild = true;
              }
            } else {
              _syncPulse();
            }

            return Stack(
              children: [
                GuideSheetOnce(
                  guideId: 'home',
                  state: widget.state,
                  enabled: widget.isActive,
                ),
                RepaintBoundary(
                  child: Listener(
                    onPointerDown: (e) => _dragStart = e.position,
                    onPointerMove: (e) {
                      final start = _dragStart;
                      if (!_followMe || start == null) return;
                      if ((e.position - start).distance < 6) return;
                      _dragStart = null;
                      setState(() => widget.state.setMapFollowMode(0));
                    },
                    onPointerUp: (_) => _dragStart = null,
                    onPointerCancel: (_) => _dragStart = null,
                    child: MouseRegion(
                      onHover: (e) => _hover.value = e.localPosition,
                      onExit: (_) => _hover.value = null,
                      child: _isVector
                          ? VectorMapView(
                              stations: _visible,
                              styleUrl: vectorStyleUrlFor(_currentMapType.name),
                              stationsVersion: widget.state.stationsVersion,
                              myCall: widget.state.myFullCall,
        showHeatmap: _showHeatmap,
        heatLevel: widget.state.heatLevel,
                              myHasFix: widget.state.myHasFix,
                              myLat: widget.state.myLat,
                              myLng: widget.state.myLng,
                              myCourse: widget.state.myCourse,
                              myTrack: widget.state.myTrack,
                              selectedCall: _selected?.call,
                              selectedTrack: _selected?.track ?? const [],
                              selectedColor: _selected?.color,
                              focusSeq: widget.state.mapFocusSeq,
                              focusLat: widget.state.mapFocus?.lat,
                              focusLng: widget.state.mapFocus?.lng,
                              actionSeq: _mapActionSeq,
                              action: _mapAction,
                              showTracks: _showTracks,
                              follow: _followMe,
                              showStationLabels: widget.state.mapLabelsAlways,
                              onTap: _handleMapLatLng,
                              onStationTap: (s) {
                                _openDetail(s);
                                _selected = s;
                                _syncPulse();
                              },
                            )
                          : _mapCanvas(
                              size,
                              TileMapView(
                                centerLat: _projBase.$1,
                                centerLng: _projBase.$2,
                                zoom: _zoom,
                                pan: _pan,
                                onPan: _panDelta,
                                onViewChanged: _setView,
                                onZoomRequest: (z, p) => _animateTo(z, p),
                                onTap: _handleMapTap,
                                mapType: _currentMapType,
                                cacheEnabled: widget.state.tileCacheOn,
                                offlineOnly: widget.state.offlineOnly,
                              ),
                            ),
                    ),
                  ),
                ),
                if (!_usePluginMap &&
                    _showTracks &&
                    widget.state.myTrack.length > 1)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: CustomPaint(
                        size: size,
                        painter: _TrackOverlayPainter(
                          points: widget.state.myTrack,
                          color: C.blue,
                          toScreen: (lat, lng) => _toScreen(lat, lng, size),
                          rot: _rot,
                        ),
                      ),
                    ),
                  ),
                if (!_usePluginMap && widget.state.beaconMarks.isNotEmpty)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: CustomPaint(
                        size: size,
                        painter: _BeaconMarkPainter(
                          points: widget.state.beaconMarks,
                          color: C.orange,
                          toScreen: (lat, lng) => _toScreen(lat, lng, size),
                          rot: _rot,
                        ),
                      ),
                    ),
                  ),
                if (!_usePluginMap &&
                    _selected != null &&
                    _selected!.track.length > 1)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: CustomPaint(
                        size: size,
                        painter: _TrackOverlayPainter(
                          points: _selected!.track,
                          color: _selected!.color,
                          toScreen: (lat, lng) => _toScreen(lat, lng, size),
                          rot: _rot,
                        ),
                      ),
                    ),
                  ),
                if (!_usePluginMap &&
                    widget.state.myHasFix &&
                    widget.state.myAccuracy > 0)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: CustomPaint(
                        size: size,
                        painter: _MyAccuracyPainter(
                          lat: widget.state.myLat!,
                          lng: widget.state.myLng!,
                          accuracyM: widget.state.myAccuracy,
                          toScreen: (lat, lng) => _toScreen(lat, lng, size),
                        ),
                      ),
                    ),
                  ),
                if (_showHeatmap)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: CustomPaint(
                        size: size,
                        painter: _HeatmapPainter(
                          stations: _visible,
                          toScreen: (lat, lng) => _toScreen(lat, lng, size),
                          level: widget.state.heatLevel,
                          rot: _rot,
                        ),
                      ),
                    ),
                  ),
                if (!_usePluginMap &&
                    widget.state.satelliteMode &&
                    widget.state.satSelected != null)
                  IgnorePointer(
                    child: ClipRect(
                      clipper: _ovClip,
                      child: ValueListenableBuilder<int>(
                        valueListenable: widget.state.tick,
                        builder: (_, _, _) => CustomPaint(
                          size: size,
                          painter: _SatellitePainter(
                            tle: widget.state.satSelected!,
                            now: DateTime.now(),
                            toScreen: (lat, lng) => _toScreen(lat, lng, size),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (!_usePluginMap && widget.state.myHasFix) _myMarker(size),
                if (!_usePluginMap && !_showHeatmap)
                  ..._stationMarkers(size),
                Positioned(
                  top: topBase,
                  left: 14 + widget.leftInset,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(96.0, railBottom - topBase),
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: MapRail(
                        width: math.max(
                          120.0,
                          math.min(
                            kRailWidth,
                            size.width -
                                (14 + widget.leftInset) -
                                (rightGutter + padRight) -
                                8,
                          ),
                        ),
                        children: [
                          if (!widget.state.isGuideSeen('startChecklist'))
                            _startChecklist(widget.state),
                          if (_pickMode) _pickBanner(),
                          if (searched) _searchHint(vis.length),
                          if (widget.state.myHr != null) _hrChip(),
                          _infoChip(vis, searched),
                          ...deviceQuickChips(context, widget.state),
                          if (widget.state.onAirVisible)
                            OnAirChip(state: widget.state),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!_usePluginMap) _focusMarker(size),
                Positioned.fill(
                  child: BackdropGroup(
                    child: Stack(
                      children: [
                        Positioned(
                          right: 14 + padRight,
                          top: topBase,
                          child: _rightToolbar(toolbarCols),
                        ),
                        if (roomForBottom &&
                            widget.state.connected &&
                            widget.state.myHasFix)
                          Positioned(
                            left: 14 + widget.leftInset,
                            right: 14 + padRight,
                            bottom: 62 + MediaQuery.of(context).padding.bottom + widget.bottomInset,
                            child: ValueListenableBuilder<int>(
                              valueListenable: widget.state.tick,
                              builder: (_, _, _) => _beaconBar(),
                            ),
                          ),
                        if (roomForBottom)
                          Positioned(
                            left: 14 + widget.leftInset,
                            right: 14 + padRight,
                            bottom: 14 + MediaQuery.of(context).padding.bottom + widget.bottomInset,
                            child: ValueListenableBuilder<Offset?>(
                              valueListenable: _hover,
                              builder: (_, hp, _) => _bottomControls(hp),
                            ),
                          ),
                        if (widget.state.mapCenterCoord)
                          Positioned.fill(child: _centerCoord(size)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool _handleViewFocus() {
    final focus = widget.state.mapFocus;
    if (focus != null && widget.state.mapFocusSeq != _lastFocusSeq) {
      _lastFocusSeq = widget.state.mapFocusSeq;
      _lastFocusedCall = focus.call;
      _didInitView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _selected = focus);
        _cancelAnim();
        setState(() {
          _zoom = 14.0;
          _pan = _panFor(focus.lat, focus.lng, 14.0);
          widget.state.setMapFollowMode(0);
        });
      });
      return true;
    }
    if (!_didInitView) {
      _didInitView = true;
      if (widget.state.myHasFix) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _animateTo(
            13.0,
            _panFor(widget.state.myLat!, widget.state.myLng!, 13.0),
          );
        });
      }
    }
    return false;
  }

  List<Widget>? _markerCache;
  DateTime _markerCacheTime = DateTime.fromMillisecondsSinceEpoch(0);
  Size? _markerCacheSize;
  int _markerViewHash = 0;
  String? _markerSelHash;
  List<Station>? _markerVisibleList;
  bool _forceMarkerRebuild = false;
  bool _markerLabelsAlways = false;

  List<Widget> _stationMarkers(Size size) {
    final now = DateTime.now();
    final viewHash =
        (_zoom * 64).round() * 1000003 +
        _pan.dx.round() * 1009 +
        _pan.dy.round() +
        (_rot * 1000).round() * 4000037 +
        (_isSat ? 1 : 0) * 2000003;
    final selHash = _selected?.call ?? '';
    if (widget.frozen &&
        _markerCache != null &&
        viewHash == _markerViewHash &&
        selHash == _markerSelHash) {
      return _markerCache!;
    }
    final vis = _visible;
    final visChanged = !identical(vis, _markerVisibleList);
    final viewChanged =
        viewHash != _markerViewHash || selHash != _markerSelHash;
    final force = _forceMarkerRebuild;
    _forceMarkerRebuild = false;
    final labelsAlways = widget.state.mapLabelsAlways;
    final labelsAlwaysChanged = labelsAlways != _markerLabelsAlways;
    final sizeChanged = _markerCacheSize != size;
    final elapsed = now.difference(_markerCacheTime).inMilliseconds;
    final fresh =
        _markerCache != null &&
        !force &&
        !visChanged &&
        !viewChanged &&
        !labelsAlwaysChanged &&
        (sizeChanged ? elapsed < 150 : true);
    if (fresh) return _markerCache!;
    _markerCacheTime = now;
    _markerCacheSize = size;
    _markerViewHash = viewHash;
    _markerSelHash = selHash;
    _markerVisibleList = vis;
    _markerLabelsAlways = labelsAlways;
    _markerCache = _buildMarkers(size);
    return _markerCache!;
  }

  List<Widget> _buildMarkers(Size size) {
    var stations = _visible;
    const maxMarkers = 900;
    if (stations.length > maxMarkers) {
      final keep = <Station>{if (_selected != null) _selected!};
      for (final s in stations) {
        if (keep.length >= maxMarkers) break;
        if (s.favorite) keep.add(s);
      }
      final rest = [...stations]
        ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
      for (final s in rest) {
        if (keep.length >= maxMarkers) break;
        keep.add(s);
      }
      stations = keep.toList();
    }
    final showLabels = widget.state.mapLabelsAlways ||
        stations.length <= 60 ||
        _zoom >= 13;
    return stations.where((s) {
      final p = _toScreen(s.lat, s.lng, size);
      return p.dx >= -60 && p.dx <= size.width + 60 &&
          p.dy >= -60 && p.dy <= size.height + 60;
    }).map((s) {
      final pos = _toScreen(s.lat, s.lng, size);
      final sel = _selected?.call == s.call;
      final chipLeft = (pos.dx - 98)
              .clamp(6.0, math.max(6.0, size.width - 202.0)) -
          (pos.dx - 28);
      final chipTop = pos.dy > size.height - 150 ? -78.0 : 34.0;
      final pulsing = s.effectiveStatus == St.moving || sel;
      final dx = pos.dx - 28;
      final dy = pos.dy - 28;
      return Positioned(
        key: ValueKey(s.call),
        left: dx,
        top: dy,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _selected = s),
          onDoubleTap: () => _openDetail(s),
          onTap: () => setState(() => _selected = s),
          onLongPress: () => _showQuickMessage(s),
          behavior: HitTestBehavior.translucent,
          child: RepaintBoundary(
            child: SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  if (pulsing)
                    RepaintBoundary(
                        child: _PulseRing(color: s.color, sel: sel, anim: _pulse)),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Center(
                      child: AprsSymbolImage(
                        s.symbol,
                        s.symbolTable,
                        size: sel ? 30 : 24,
                        grayscale: s.effectiveStatus == St.offline,
                        halo: _isSat,
                      ),
                    ),
                  ),
                  if (!sel && showLabels)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 40,
                      child: _callLabel(s),
                    ),
                  if (sel)
                    Positioned(
                      top: chipTop,
                      left: chipLeft,
                      child: GestureDetector(
                        onTap: () => _openDetail(s),
                        child: _infoWindow(s),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _callLabel(Station s) {
    final sat = _isSat;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        constraints: const BoxConstraints(maxWidth: 120),
        decoration: BoxDecoration(
          color: sat
              ? const Color(0xD9101418)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: sat
                ? Colors.white.withValues(alpha: 0.28)
                : s.color.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          s.call,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ts(9, c: sat ? Colors.white : s.color, w: FontWeight.w700, h: 1.0),
        ),
      ),
    );
  }

  Widget _infoWindow(Station s) {
    final online = s.effectiveStatus != St.offline;
    final my = widget.state.myStation;
    final dist = my == null
        ? null
        : '${s.distKm(my.lat, my.lng).toStringAsFixed(1)} km';
    final nums = <String>[
      if (s.speed != null) s.speedStr,
      if (s.alt != null) s.altStr,
      s.grid,
    ];
    final comment = s.comment?.trim() ?? '';
    final statusText = s.statusText?.trim() ?? '';
    return MaterialSurface(
      radius: 12,
      blurSigma: C.chipBlur,
      child: Container(
        width: 196,
        padding: const EdgeInsets.fromLTRB(10, 7, 8, 8),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(12),
          boxShadow: elev2(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.call,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(13, c: s.color, w: FontWeight.w800, ls: 0.3),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 14, color: C.greyLight),
              ],
            ),
            const SizedBox(height: 1),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online ? C.green : C.greyLight,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  localizedStatusLabel(context, s.effectiveStatus),
                  style: ts(9.5, c: C.grey),
                ),
                const Spacer(),
                if (dist != null)
                  Text(dist, style: ts(9.5, c: C.slate, w: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              nums.join('  ·  '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(10.5, c: C.slate, w: FontWeight.w600),
            ),
            if (comment.isNotEmpty) ...[
              const SizedBox(height: 4),
              StationNote(comment,
                  maxLines: 2, style: ts(10, c: C.ink, h: 1.35)),
            ],
            if (statusText.isNotEmpty) ...[
              const SizedBox(height: 3),
              StationNote(statusText,
                  maxLines: 1, style: ts(10, c: C.purple, h: 1.35)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _myMarker(Size size) {
    final pos = _toScreen(widget.state.myLat!, widget.state.myLng!, size);
    return Positioned(
      left: pos.dx - 40,
      top: pos.dy - 40,
      child: GestureDetector(
        onTap: _showMyPanel,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 80,
          height: 80,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) {
              final v = _pulse.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: 1 + v * 1.2,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: C.blue.withValues(alpha: (1 - v) * 0.25),
                      ),
                    ),
                  ),
                  HeadingCornerIndicator(
                    course: widget.state.myCourse == null
                        ? null
                        : widget.state.myCourse! + _rot * 180 / math.pi,
                    accent: C.blue,
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: C.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: C.blue.withValues(alpha: 0.5),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                  Positioned(
                    top: 30,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: C.blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${S.of(context).meLabel} · ${widget.state.myCall}',
                        style: ts(9, c: Colors.white, w: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _focusMarker(Size size) {
    final f = widget.state.mapFocus;
    if (f == null || widget.state.mapFocusSeq == 0) {
      return const SizedBox.shrink();
    }
    if (_visible.any((s) => s.call == f.call)) {
      return const SizedBox.shrink();
    }
    final pos = _toScreen(f.lat, f.lng, size);
    return Positioned(
      left: pos.dx - 20,
      top: pos.dy - 20,
      child: IgnorePointer(
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.orange.withValues(alpha: 0.22),
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: C.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: elev2(),
                ),
                child: const Icon(Icons.place_rounded,
                    size: 12, color: Colors.white),
              ),
              Positioned(
                top: -18,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: C.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    f.call,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(9, c: Colors.white, w: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMyPanel() {
    final st = widget.state;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: C.blueBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.my_location_rounded,
                        color: C.blue,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).myLocationPanel(st.myCall),
                            style: ts(16, w: FontWeight.w800),
                          ),
                          Text(
                            localizedLocationStatus(context, st.locStatus),
                            style: ts(11,
                                c: st.myPositionReportable ? C.green : C.yellow),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: C.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.all(14),
                  child: ValueListenableBuilder<int>(
                    valueListenable: st.tick,
                    builder: (_, _, _) => Column(
                      children: [
                        KV(
                          S.of(context).latitude,
                          st.myLat == null
                              ? '--'
                              : fmtLat(st.myLat!, st.coordFmt),
                          icon: Icons.explore_rounded,
                        ),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).longitude,
                          st.myLng == null
                              ? '--'
                              : fmtLng(st.myLng!, st.coordFmt),
                          icon: Icons.explore_rounded,
                        ),
                        if (st.myAccuracy > 0) ...[
                          const SizedBox(height: 8),
                          KV(
                            S.of(context).posAccuracy,
                            '±${fmtUncertaintyM(st.myAccuracy)}',
                            icon: Icons.my_location_rounded,
                          ),
                        ],
                        const SizedBox(height: 8),
                        KV('Maidenhead', st.myGrid, icon: Icons.grid_4x4_rounded),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).speedLabel,
                          st.mySpeed != null
                              ? '${st.mySpeed!.toStringAsFixed(1)} km/h'
                              : '--',
                          icon: Icons.speed_rounded,
                        ),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).bearing,
                          st.myCourse != null
                              ? '${st.myCourse!.toStringAsFixed(0)}°'
                              : '--',
                          icon: Icons.explore_rounded,
                        ),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).beaconIntervalLabel,
                          st.smartBeaconEnabled
                              ? '智能 · ${S.of(context).secondsValue(st.beaconIntervalNow)}'
                              : S.of(context).secondsValue(st.beaconIntervalNow),
                          icon: Icons.timer_rounded,
                        ),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).beaconsSentLabel,
                          S.of(context).countTimes(st.beaconsSent),
                          icon: Icons.sync_rounded,
                        ),
                        const SizedBox(height: 8),
                        KV(
                          S.of(context).nextBeaconLabel,
                          st.nextBeaconIn,
                          icon: Icons.access_time_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          st.sendBeacon();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(st.myPositionReportable
                                  ? S.of(context).positionBeaconDetail(
                                      st.myGrid,
                                      st.beaconAttachedDetail,
                                    )
                                  : S.of(context).beaconWaitingFix),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: Icon(Icons.send_rounded, size: 16),
                        label: Text(S.of(context).manualBeacon),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.green,
                          side: BorderSide(color: C.green.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          textStyle: ts(12, w: FontWeight.w600),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          st.finishPick();
                          setState(() => _pickMode = false);
                          st.startPick();
                        },
                        icon: Icon(Icons.edit_location_alt_rounded, size: 16),
                        label: Text(S.of(context).reselectPoint),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.blue,
                          side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          textStyle: ts(12, w: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (st.myLat != null &&
                                st.myLng != null &&
                                st.myFullCall.isNotEmpty)
                            ? () {
                                Navigator.pop(context);
                                openOnAprsTv(context, st.myFullCall);
                              }
                            : null,
                        icon: const Icon(Icons.travel_explore_rounded, size: 16),
                        label: Text(S.of(context).viewOnAprsTv),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.blue,
                          side: BorderSide(
                              color: C.blue.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          textStyle: ts(12, w: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (st.myLat != null && st.myLng != null)
                            ? () {
                                Navigator.pop(context);
                                openOnOtherMaps(
                                  context,
                                  label: st.myFullCall,
                                  lat: st.myLat!,
                                  lng: st.myLng!,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.map_rounded, size: 16),
                        label: Text(S.of(context).viewOnOtherMaps),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.blue,
                          side: BorderSide(
                              color: C.blue.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          textStyle: ts(12, w: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleMapTap(Offset pos) {
    if (_pickMode) {
      final (lat, lng) = _screenToLatLng(
        _canvasToPage(pos, _lastSize),
        _lastSize,
      );
      widget.state.setMyPosition(lat, lng);
      widget.state.finishPick();
      setState(() {
        _pickMode = false;
        _selected = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S
                .of(context)
                .pickedCoord(
                  maidenhead(lat, lng),
                  fmtLat(lat, widget.state.coordFmt),
                  fmtLng(lng, widget.state.coordFmt),
                ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _selected = null);
  }

  void _handleMapLatLng(double lat, double lng) {
    if (_pickMode) {
      widget.state.setMyPosition(lat, lng);
      widget.state.finishPick();
      setState(() {
        _pickMode = false;
        _selected = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S
                .of(context)
                .pickedCoord(
                  maidenhead(lat, lng),
                  fmtLat(lat, widget.state.coordFmt),
                  fmtLng(lng, widget.state.coordFmt),
                ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _selected = null);
  }

  void _openDetail(Station s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StationDetail(state: widget.state, station: s),
    );
  }

  void _showQuickMessage(Station s) {
    final st = widget.state;
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: AprsSymbolImage(
                            s.symbol,
                            s.symbolTable,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.of(ctx).sendMessageTo(s.call),
                              style: ts(14, w: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.call,
                              style: ts(11, c: C.slate),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        color: C.slate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    textInputAction: TextInputAction.send,
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: S.of(ctx).sendToCallHint(s.call),
                      filled: true,
                      fillColor: C.surfaceFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (v) {
                      final text = v.trim();
                      if (text.isEmpty) return;
                      st.sendMessage(s.call, text);
                      Navigator.pop(ctx);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            S.of(ctx).cancel,
                            style: ts(13, c: C.slate, w: FontWeight.w600),
                          ),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: C.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            final text = ctrl.text.trim();
                            if (text.isEmpty) return;
                            st.sendMessage(s.call, text);
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            S.of(ctx).send,
                            style: ts(13, c: Colors.white, w: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _startChecklist(AppState st) {
    if (st.isGuideSeen('startChecklist')) return const SizedBox.shrink();
    final callDone = st.myCall.trim().isNotEmpty;
    final linkDone = st.connected;
    final stationDone = st.stations.isNotEmpty;
    if (callDone && linkDone && stationDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) st.markGuideSeen('startChecklist');
      });
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rocket_launch_rounded, size: 15, color: C.blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(s.startTitle,
                    style: ts(11.5, c: C.blue, w: FontWeight.w800)),
              ),
              GestureDetector(
                onTap: () => st.markGuideSeen('startChecklist'),
                child: Icon(Icons.close_rounded, size: 14, color: C.grey),
              ),
            ],
          ),
          _startStep(
            callDone,
            s.callsign,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StationSettingsPage(state: st),
              ),
            ),
          ),
          _startStep(
            linkDone,
            s.dataSourceTitle,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DeviceSettingsPage(state: st),
              ),
            ),
          ),
          _startStep(
            stationDone,
            s.stations,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DeviceSettingsPage(state: st),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => st.requestTab(4),
              style: TextButton.styleFrom(
                foregroundColor: C.blue,
                minimumSize: const Size(0, 26),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: ts(10.5, w: FontWeight.w700),
              ),
              child: Text(s.settings),
            ),
          ),
        ],
      ),
    );
  }

  Widget _startStep(bool done, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: done ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 14,
              color: done ? C.green : C.grey,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: ts(11, c: done ? C.grey : C.slate,
                    w: done ? FontWeight.w500 : FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!done)
              Icon(Icons.chevron_right_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

  Widget _pickBanner() {
    final s = S.of(context);
    return MapRailItem(
      icon: Icons.gps_fixed_rounded,
      iconColor: C.white,
      fill: C.orange,
      borderColor: C.orange,
      label: Text(
        s.mapPickDesc,
        style: ts(11.5, c: C.white, w: FontWeight.w700),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          widget.state.finishPick();
          setState(() => _pickMode = false);
        },
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(Icons.close_rounded, color: C.white, size: 17),
        ),
      ),
    );
  }

  Widget _searchHint(int found) {
    return MapRailItem(
      icon: Icons.search_rounded,
      iconColor: C.blue,
      label: Text(
        S.of(context).foundStations(found, widget.searchQuery.trim()),
        style: ts(12, w: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _hrChip() {
    final st = widget.state;
    final hr = st.myHr ?? 0;
    final fromBle = st.bleHr.connected;
    final tag = fromBle ? 'BLE' : (st.garminOn ? 'Garmin' : '');
    final live = fromBle ? st.bleHr.bpm != null : st.garminOn;
    return MapRailItem(
      icon: Icons.favorite_rounded,
      iconColor: C.red,
      borderColor: C.red.withValues(alpha: 0.24),
      label: Row(
        children: [
          Text('$hr', style: ts(15, c: C.red, w: FontWeight.w800)),
          const SizedBox(width: 3),
          Text('bpm', style: ts(10, c: C.grey)),
          const Spacer(),
          if (tag.isNotEmpty)
            Text(
              tag,
              style: ts(9.5, c: live ? C.red : C.greyLight, w: FontWeight.w700),
            ),
        ],
      ),
    );
  }

  Widget _infoChip(List<Station> vis, bool searched) {
    return MapRailItem(
      icon: Icons.cell_tower_rounded,
      iconColor: C.slate,
      label: Wrap(
        spacing: 10,
        runSpacing: 2,
        children: [
          _countGroup(
            C.green,
            S.of(context).onlineCount(widget.state.online),
            C.green,
          ),
          _countGroup(
            C.blue,
            S.of(context).movingCount(widget.state.moving),
            C.blue,
          ),
          _countGroup(
            C.slate,
            S.of(context).stationCount(vis.length),
            searched ? C.slate : C.grey,
            w: null,
          ),
        ],
      ),
    );
  }

  Widget _countGroup(Color dot, String text, Color fg, {FontWeight? w}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(dot),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(12, c: fg, w: w),
          ),
        ),
      ],
    );
  }

  Widget _mapTypeGroup(String group, Color color, VoidCallback onClose) {
    final types = MapType.values.where((t) => t.group == group).toList();
    if (types.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                group == '高德'
                    ? S.of(context).amapGroup
                    : group == '地形'
                        ? S.of(context).terrainGroup
                        : group == '天地图'
                            ? S.of(context).tiandituGroup
                            : S.of(context).otherType,
                style: ts(10, c: color, w: FontWeight.w700),
              ),
            ],
          ),
        ),
        for (final t in types)
          GestureDetector(
            onTap: () {
              widget.state.setMapType(t.name);
              onClose();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: _currentMapType == t ? C.blueBg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _currentMapType == t
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 16,
                    color: _currentMapType == t ? C.blue : C.grey,
                  ),
                  SizedBox(width: 10),
                  Text(
                    localizedMapTypeLabel(context, t.name),
                    style: ts(
                      13,
                      c: _currentMapType == t ? C.blue : C.ink,
                      w: _currentMapType == t
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 2),
      ],
    );
  }

  Widget _toolBtn({
    required IconData icon,
    required VoidCallback onTap,
    Color? bg,
    Color? fg,
    Color? border,
    String? tooltip,
  }) {
    final btn = ClickCursor(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: MaterialSurface(
          radius: 12,
          blurSigma: C.chipBlur,
          child: Container(
            width: MapToolbar.btn,
            height: MapToolbar.btn,
            decoration: BoxDecoration(
              color: bg ?? chipTint(C.white),
              borderRadius: BorderRadius.circular(12),
              boxShadow: elev1(),
              border: Border.all(color: border ?? C.border),
            ),
            child: Icon(icon, size: 19, color: fg ?? C.slate),
          ),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip, child: btn);
  }

  Widget _rightToolbar(int cols) {
    final btns = <Widget>[
      _toolBtn(
        icon: Icons.layers_rounded,
        onTap: () => _showLayerMenu(context),
        bg: chipTint(
            _hiddenTypes.isNotEmpty || widget.state.mapOnlyOnAir
                ? C.blueBg
                : C.white),
        fg: _hiddenTypes.isNotEmpty || widget.state.mapOnlyOnAir
            ? C.blue
            : C.slate,
        border: _hiddenTypes.isNotEmpty || widget.state.mapOnlyOnAir
            ? C.blue
            : C.border,
      ),
      _toolBtn(
        icon: Icons.map_rounded,
        onTap: () => _showMapTypeMenu(),
        bg: chipTint(C.white),
        fg: C.slate,
        border: C.border,
      ),
      _toolBtn(
        icon: _showTracks ? Icons.route_rounded : Icons.route_outlined,
        tooltip: S.of(context).track,
        bg: chipTint(_showTracks ? C.greenBg : C.white),
        fg: _showTracks ? C.green : C.slate,
        border: _showTracks ? C.green : C.border,
        onTap: () => setState(() => _showTracks = !_showTracks),
      ),
      _toolBtn(
        icon: Icons.group_rounded,
        onTap: () => showTrackGroupPicker(context, widget.state),
        bg: C.orangeBg,
        fg: C.orange,
        border: C.orange.withValues(alpha: 0.4),
      ),
      _toolBtn(
        icon: _heatEnabled
            ? Icons.local_fire_department_rounded
            : Icons.local_fire_department_outlined,
        tooltip: S.of(context).heatmap,
        bg: chipTint(_heatEnabled ? C.orangeBg : C.white),
        fg: _heatEnabled ? C.orange : C.slate,
        border: _heatEnabled ? C.orange : C.border,
        onTap: () => setState(() => _heatEnabled = !_heatEnabled),
      ),
      _toolBtn(
        icon: widget.state.mapCenterCoord
            ? Icons.center_focus_strong_rounded
            : Icons.center_focus_weak_rounded,
        onTap: () => setState(
          () => widget.state.setMapCenterCoord(!widget.state.mapCenterCoord),
        ),
        bg: chipTint(widget.state.mapCenterCoord ? C.blueBg : C.white),
        fg: widget.state.mapCenterCoord ? C.blue : C.slate,
        border: widget.state.mapCenterCoord ? C.blue : C.border,
      ),
      _toolBtn(
        icon: Icons.navigation_rounded,
        tooltip: S.of(context).immersiveMapTip,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ImmersiveMapPage(state: widget.state),
          ),
        ),
      ),
      _toolBtn(
        icon: Icons.flag_rounded,
        onTap: _openStrategyMap,
        bg: C.green.withValues(alpha: 0.14),
        fg: C.green,
        border: C.green.withValues(alpha: 0.4),
      ),
      ..._zoomBtns(),
    ];
    if (cols <= 1) {
      return Column(mainAxisSize: MainAxisSize.min, children: _spaced(btns));
    }
    final per = (btns.length + cols - 1) ~/ cols;
    final columns = <Widget>[];
    for (var i = 0; i < btns.length; i += per) {
      final end = math.min(i + per, btns.length);
      columns.add(Column(
        mainAxisSize: MainAxisSize.min,
        children: _spaced(btns.sublist(i, end)),
      ));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < columns.length; i++) ...[
          if (i > 0) const SizedBox(width: MapToolbar.gap),
          columns[i],
        ],
      ],
    );
  }

  static List<Widget> _spaced(List<Widget> btns) => [
        for (var i = 0; i < btns.length; i++) ...[
          if (i > 0) const SizedBox(height: MapToolbar.gap),
          btns[i],
        ],
      ];

  List<Widget> _zoomBtns() {
    return [
      _toolBtn(
        icon: Icons.add_rounded,
        onTap: () {
          if (_usePluginMap) {
            _pluginAction('zoomIn');
            return;
          }
          final z = (_zoom + 1).clamp(3.0, 19.0);
          _animateTo(z, _panForCenter(z));
        },
      ),
      _toolBtn(
        icon: Icons.remove_rounded,
        onTap: () {
          if (_usePluginMap) {
            _pluginAction('zoomOut');
            return;
          }
          final z = (_zoom - 1).clamp(3.0, 19.0);
          _animateTo(z, _panForCenter(z));
        },
      ),
      _toolBtn(
        icon: Icons.my_location_rounded,
        tooltip: S.of(context).locateMe,
        fg: C.blue,
        onTap: () {
          if (_usePluginMap) {
            _pluginAction('myLoc');
            return;
          }
          if (widget.state.myHasFix) {
            _animateTo(
              15.0,
              _panFor(widget.state.myLat!, widget.state.myLng!, 15.0),
            );
          } else {
            _animateTo(11.0, Offset.zero);
          }
        },
      ),
      _toolBtn(
        icon: _followMode == 1
            ? Icons.gps_fixed_rounded
            : (_followMode == 2
                  ? Icons.explore_rounded
                  : Icons.gps_not_fixed_rounded),
        tooltip: _followMode == 0
            ? S.of(context).lockMapCenter
            : (_followMode == 1
                  ? S.of(context).headingUp
                  : S.of(context).unlockMapCenter),
        fg: _followMe ? C.blue : C.slate,
        bg: chipTint(_followMe ? C.blueBg : C.white),
        border: _followMe ? C.blue : C.border,
        onTap: () {
          final st = widget.state;
          final next = (_followMode + 1) % 3;
          if (next > 0 &&
              st.myHasFix &&
              st.myLat != null &&
              st.myLng != null) {
            _setView(_zoom, _panFor(st.myLat!, st.myLng!, _zoom));
          }
          setState(() => st.setMapFollowMode(next));
        },
      ),
    ];
  }

  int _mapActionSeq = 0;
  String _mapAction = '';

  void _pluginAction(String action) {
    setState(() {
      _mapAction = action;
      _mapActionSeq++;
    });
  }

  void _showLayerMenu(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => entry.remove(),
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black26),
            ),
          ),
          Positioned(
            right: 56,
            top: 14 + widget.topInset,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height -
                    (14 + widget.topInset) -
                    20,
              ),
              child: SingleChildScrollView(
                child: Material(
                  color: Colors.transparent,
                  child: StatefulBuilder(
                    builder: (ctx, setMenuState) =>
                        _layerPanelContent(setMenuState, () {
                          entry.remove();
                        }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    overlay.insert(entry);
  }

  void _openStrategyMap() {
    final st = widget.state;
    if (st.chatGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).strategyNeedGroup),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    void open(ChatGroup g) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StrategyMapPage(
          state: st,
          groupCall: g.groupCall,
          groupName: g.name,
        ),
      ),
    );
    if (st.chatGroups.length == 1) {
      open(st.chatGroups.first);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(ctx).strategyPickGroup,
                    style: ts(16, w: FontWeight.w800)),
                const SizedBox(height: 10),
                for (final g in st.chatGroups)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.groups_rounded),
                    title: Text(g.name, style: ts(14, w: FontWeight.w700)),
                    subtitle: Text(g.groupCall, style: ts(11, c: C.slate)),
                    onTap: () {
                      Navigator.pop(ctx);
                      open(g);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleStrategyJump() {
    final seq = widget.state.strategyJumpSeq;
    if (seq == _lastStrategyJumpSeq) return;
    _lastStrategyJumpSeq = seq;
    final gc = widget.state.strategyJumpGroupCall;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openStrategyMapGroup(gc);
    });
  }

  void _openStrategyMapGroup(String groupCall) {
    final st = widget.state;
    if (st.chatGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).strategyNeedGroup),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    ChatGroup? g;
    final gc = groupCall.toUpperCase();
    for (final x in st.chatGroups) {
      if (x.groupCall.toUpperCase() == gc) {
        g = x;
        break;
      }
    }
    if (g == null) {
      _openStrategyMap();
      return;
    }
    final grp = g;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StrategyMapPage(
          state: st,
          groupCall: grp.groupCall,
          groupName: grp.name,
        ),
      ),
    );
  }

  void _showMapTypeMenu() {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => entry.remove(),
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black26),
            ),
          ),
          Positioned(
            right: 56,
            top: 58 + widget.topInset,
            child: Material(
              color: Colors.transparent,
              child: MaterialSurface(
                radius: 16,
                child: Container(
                  width: 210,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: C.sheetFill,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: elev3(),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.68,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _mapTypeGroup('高德', C.blue, () => entry.remove()),
                          _mapTypeGroup('地形', C.green, () => entry.remove()),
                          _mapTypeGroup('天地图', C.cyan, () => entry.remove()),
                          _mapTypeGroup('其他', C.slate, () => entry.remove()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    overlay.insert(entry);
  }

  Widget _layerPanelContent(StateSetter setMenuState, VoidCallback onClose) {
    final types = <(TypeGroup, String, IconData, Color)>[
      (
        TypeGroup.mobile,
        S.of(context).mobile,
        Icons.directions_car_rounded,
        C.blue,
      ),
      (TypeGroup.fixed, S.of(context).fixed, Icons.home_rounded, C.purple),
      (
        TypeGroup.infra,
        S.of(context).infrastructure,
        Icons.cell_tower_rounded,
        C.green,
      ),
      (TypeGroup.wx, S.of(context).weather, Icons.cloud_rounded, C.cyan),
      (TypeGroup.fmo, 'FMO', Icons.radio_rounded, C.orange),
      (TypeGroup.other, S.of(context).otherType, Icons.apps_rounded, C.slate),
    ];
    return MaterialSurface(
      radius: 16,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: BorderRadius.circular(16),
          boxShadow: elev3(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.layers_rounded, size: 15, color: C.blue),
                SizedBox(width: 6),
                Text(
                  S.of(context).layerFilter,
                  style: ts(12, w: FontWeight.w700),
                ),
                Spacer(),
                if (_hiddenTypes.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      widget.state.clearMapHiddenTypes();
                      setMenuState(() {});
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: C.blueBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        S.of(context).showAll,
                        style: ts(10, c: C.blue, w: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                widget.state
                    .setApplyFilterToMap(!widget.state.applyFilterToMap);
                setMenuState(() {});
                setState(() {});
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt_rounded,
                    size: 16,
                    color: widget.state.applyFilterToMap ? C.blue : C.greyLight,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).applyStationFilter,
                          style: ts(
                            12,
                            c: widget.state.applyFilterToMap ? C.ink : C.grey,
                            w: FontWeight.w600,
                          ),
                        ),
                        if (widget.state.applyFilterToMap &&
                            !widget.state.stationFilter.isEmpty)
                          Text(
                            S.of(context).stationFilterOn,
                            style: ts(9, c: C.blue),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 22,
                    decoration: BoxDecoration(
                      color: widget.state.applyFilterToMap
                          ? C.blue.withValues(alpha: 0.25)
                          : C.greyBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Align(
                      alignment: widget.state.applyFilterToMap
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: widget.state.applyFilterToMap ? C.blue : C.grey,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 14, color: C.border),
            GestureDetector(
              onTap: () {
                widget.state.setMapOnlyOnAir(!widget.state.mapOnlyOnAir);
                setMenuState(() {});
                setState(() {});
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Icon(
                      Icons.podcasts_rounded,
                      size: 16,
                      color:
                          widget.state.mapOnlyOnAir ? C.green : C.greyLight,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        S.of(context).mapOnlyOnAir,
                        style: ts(
                          12,
                          c: widget.state.mapOnlyOnAir ? C.ink : C.grey,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 22,
                      decoration: BoxDecoration(
                        color: widget.state.mapOnlyOnAir
                            ? C.green.withValues(alpha: 0.25)
                            : C.greyBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Align(
                        alignment: widget.state.mapOnlyOnAir
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: widget.state.mapOnlyOnAir
                                ? C.green
                                : C.grey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 14, color: C.border),
            for (final t in types)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: GestureDetector(
                  onTap: () {
                    widget.state.toggleMapHiddenType(t.$1);
                    setMenuState(() {});
                    setState(() {});
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Icon(
                        t.$3,
                        size: 16,
                        color: _hiddenTypes.contains(t.$1) ? C.greyLight : t.$4,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t.$2,
                          style: ts(
                            12,
                            c: _hiddenTypes.contains(t.$1) ? C.grey : C.ink,
                            w: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 22,
                        decoration: BoxDecoration(
                          color: !_hiddenTypes.contains(t.$1)
                              ? t.$4.withValues(alpha: 0.25)
                              : C.greyBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Align(
                          alignment: !_hiddenTypes.contains(t.$1)
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: !_hiddenTypes.contains(t.$1) ? t.$4 : C.grey,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }



  Widget _beaconBar() {
    final st = widget.state;
    final on = st.beaconEnabled;
    final label = beaconBarText(context, st);
    final c = beaconBarColor(st);
    return ClickCursor(
      child: GestureDetector(
        onTap: _showMyPanel,
        onLongPress: () => showStationIdentitySheet(context, st),
        child: MaterialSurface(
          radius: 12,
          blurSigma: C.chipBlur,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: C.chipFill,
              borderRadius: BorderRadius.circular(12),
              boxShadow: elev2(),
              border: Border.all(color: c.withValues(alpha: 0.25)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (st.beaconBarDetailed)
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.withValues(alpha: 0.22)),
                        ),
                        child: AprsSymbolImage(
                          st.beaconSymbolNow,
                          '/',
                          size: 18,
                          halo: true,
                        ),
                      ),
                    Icon(
                      on ? Icons.send_rounded : Icons.notifications_off_rounded,
                      size: st.beaconBarDetailed ? 16 : 14,
                      color: c,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        label,
                        style: ts(st.beaconBarDetailed ? 12.5 : 11,
                            c: C.ink, w: FontWeight.w600),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      onLongPress: () {},
                      child: ReportActions(state: st),
                    ),
                  ],
                ),
                if (st.beaconBarDetailed)
                  ValueListenableBuilder<int>(
                    valueListenable: st.tick,
                    builder: (_, _, _) => Padding(
                      padding: const EdgeInsets.only(top: 5, left: 2),
                      child: Text(
                        _beaconCriteriaLine(st),
                        style: ts(10.5, c: C.slate, h: 1.3, w: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                if (showAudioLevel(st))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: AudioLevelStrip(level: st.audio.levelNotifier),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _beaconCriteriaLine(AppState st) {
    final s = S.of(context);
    final parts = <String>[];

    if (st.locationMode == 'network') {
      parts.add(s.beaconBarTierNetwork);
    } else if (st.smartBeaconEnabled) {
      final tier = st.activeSmartTier;
      parts.add(tier == null
          ? s.beaconBarTierSmart
          : s.beaconBarTierSmartFrom('${tier.minSpeed}'));
    } else {
      parts.add(s.beaconBarTierFixed);
    }

    switch (st.beaconPhase) {
      case BeaconPhase.counting:
      case BeaconPhase.coarseForced:
        parts.add(s.beaconBarTimeLeft('${st.beaconSecondsLeft}s'));
      case BeaconPhase.imminent:
        parts.add(s.beaconBarTimeLeft(s.beaconSoon));
      default:
        if (st.beaconPhase == BeaconPhase.garmin) {
          parts.add(s.beaconGarminSource);
        } else if (st.beaconPhase == BeaconPhase.spp) {
          parts.add(s.beaconSppSource);
        }
    }

    final needDist = st.beaconMinDistNow;
    if (needDist > 0) {
      parts.add(s.beaconBarDistLeft(_fmtDistM(st.beaconDistToGoM)));
    }

    final needTurn = st.beaconMinTurnNow;
    if (needTurn > 0) {
      final gateLeft = st.beaconTurnGateSecLeft;
      if ((st.mySpeed ?? 0) < AppState.turnGateSpeedKmh) {
        parts.add(s.beaconBarTurnLowSpeed('${AppState.turnGateSpeedKmh}'));
      } else if (gateLeft > 0) {
        parts.add(s.beaconBarTurnWait('${gateLeft}s'));
      } else {
        parts.add(s.beaconBarTurnLeft(
          st.beaconTurnDeg.toStringAsFixed(0),
          '$needTurn',
        ));
      }
    }

    return parts.join('  ·  ');
  }

  static String _fmtDistM(double m) {
    if (m < 1000) return '${m.round()} m';
    return '${(m / 1000).toStringAsFixed(m >= 10000 ? 0 : 1)} km';
  }

  Widget _centerCoord(Size size) {
    final (lat, lng) = _screenToLatLng(size.center(Offset.zero), size);
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: C.white.withValues(alpha: 0.14),
              border: Border.all(
                color: C.white.withValues(alpha: 0.85),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: C.black.withValues(alpha: 0.28),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.blue,
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, 27),
            child: MaterialSurface(
              radius: 9,
              blurSigma: C.chipBlur,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: C.chipFill,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: elev1(),
                ),
                child: Text(
                  fmtLatLng(lat, lng, widget.state.coordFmt),
                  style: mono(10, c: C.ink, w: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomControls(Offset? hoverPos) {
    final myLat = widget.state.myLat;
    final myLng = widget.state.myLng;
    final hasFix = widget.state.myHasFix;
    String coord = S.of(context).mapDefaultCoord(_zoom.round());
    String grid = '';
    String datum = !_isGcjTile || widget.state.coordDatum != 'gcj'
        ? S.of(context).datumWgs
        : S.of(context).datumGcj;
    if (hoverPos != null && hoverPos.dx > 0 && _lastSize.width > 0) {
      final (lat, lng) = _pageToLatLng(hoverPos, _lastSize);
      coord = fmtLatLng(lat, lng, widget.state.coordFmt);
      grid = maidenhead(lat, lng);
    } else if (hasFix &&
        myLat != null &&
        myLng != null &&
        _lastSize.width > 0) {
      final (cLat, cLng) = _screenToLatLng(
        Offset(_lastSize.width / 2, _lastSize.height / 2),
        _lastSize,
      );
      final dist = haversine(cLat, cLng, myLat, myLng);
      coord = S.of(context).distKm(dist.toStringAsFixed(1));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: MaterialSurface(
        radius: 12,
        blurSigma: C.chipBlur,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: C.chipFill,
            borderRadius: BorderRadius.circular(12),
            boxShadow: elev1(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.straighten_rounded, size: 13, color: C.slate),
              SizedBox(width: 5),
              Text(
                _scaleText,
                style: ts(10, c: C.slate, w: FontWeight.w600),
              ),
              SizedBox(width: 8),
              Container(width: 1, height: 12, color: C.border),
              SizedBox(width: 8),
              Text(
                coord,
                style: ts(11, c: C.slate, w: FontWeight.w500),
              ),
              if (grid.isNotEmpty) ...[
                SizedBox(width: 8),
                Container(width: 1, height: 12, color: C.border),
                SizedBox(width: 8),
                Text(
                  grid,
                  style: mono(10, c: C.blue, w: FontWeight.w600),
                ),
              ],
              SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: C.blueBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  datum,
                  style: ts(9, c: C.blue, w: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: c,
      boxShadow: [BoxShadow(color: c.withValues(alpha: 0.5), blurRadius: 4)],
    ),
  );
}

class _PulseRing extends StatelessWidget {
  final Color color;
  final bool sel;
  final Animation<double> anim;
  const _PulseRing({
    required this.color,
    required this.sel,
    required this.anim,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, _) {
        final a = anim.value;
        if (a <= 0) return const SizedBox.shrink();
        return Transform.scale(
          scale: 1 + a * 0.9,
          child: Container(
            width: sel ? 32 : 24,
            height: sel ? 32 : 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: (1 - a) * 0.5),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BeaconMarkPainter extends CustomPainter {
  final List<TrackPt> points;
  final Color color;
  final Offset Function(double lat, double lng) toScreen;

  final double rot;

  const _BeaconMarkPainter({
    required this.points,
    required this.color,
    required this.toScreen,
    this.rot = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final edge = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const r = 4.0;
    for (final p in points) {
      final o = toScreen(p.lat, p.lng);
      if (o.dx < -20 || o.dx > size.width + 20) continue;
      if (o.dy < -20 || o.dy > size.height + 20) continue;
      final path = Path()
        ..moveTo(o.dx, o.dy - r)
        ..lineTo(o.dx + r, o.dy)
        ..lineTo(o.dx, o.dy + r)
        ..lineTo(o.dx - r, o.dy)
        ..close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, edge);
    }
  }

  @override
  bool shouldRepaint(covariant _BeaconMarkPainter old) =>
      !identical(old.points, points) || old.color != color || old.rot != rot;
}

class _TrackOverlayPainter extends CustomPainter {
  final List<TrackPt> points;
  final Color color;
  final Offset Function(double lat, double lng) toScreen;

  final double rot;

  _TrackOverlayPainter({
    required this.points,
    required this.color,
    required this.toScreen,
    this.rot = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final outline = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    bool first = true;
    for (final p in points) {
      final pos = toScreen(p.lat, p.lng);
      if (first) {
        path.moveTo(pos.dx, pos.dy);
        first = false;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
    }
    canvas.drawPath(path, outline);
    canvas.drawPath(path, line);

    final dot = Paint()..color = color.withValues(alpha: 0.5);
    for (int i = 0; i < points.length; i += 5) {
      final pos = toScreen(points[i].lat, points[i].lng);
      canvas.drawCircle(pos, 2.2, dot);
    }
    final start = toScreen(points.first.lat, points.first.lng);
    final end = toScreen(points.last.lat, points.last.lng);
    canvas.drawCircle(start, 3, Paint()..color = C.greyLight);
    canvas.drawCircle(end, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrackOverlayPainter old) =>
      old.points != points || old.color != color || old.rot != rot;
}

class _MyAccuracyPainter extends CustomPainter {
  final double lat, lng, accuracyM;
  final Offset Function(double lat, double lng) toScreen;

  _MyAccuracyPainter({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.toScreen,
  });

  static final Path _unitDash = () {
    final p = Path();
    const segs = 48;
    const dashRatio = 0.55;
    final rect = Rect.fromCircle(center: Offset.zero, radius: 1);
    for (var i = 0; i < segs; i++) {
      p.arcTo(rect, i / segs * 2 * math.pi, 2 * math.pi / segs * dashRatio, true);
    }
    return p;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final c = toScreen(lat, lng);
    final p2 = toScreen(lat + 0.001, lng);
    final pxPerM = (p2 - c).distance.clamp(0.01, 1e6) / 111.32;
    final r = accuracyM * pxPerM;
    if (r < 4 || r > size.longestSide * 1.5) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = C.blue.withValues(alpha: 0.6);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(r);
    paint.strokeWidth = 1.2 / r;
    canvas.drawPath(_unitDash, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MyAccuracyPainter old) =>
      old.lat != lat ||
      old.lng != lng ||
      old.accuracyM != accuracyM ||
      old.toScreen != toScreen;
}

class _SatellitePainter extends CustomPainter {
  final Tle tle;
  final DateTime now;
  final Offset Function(double lat, double lng) toScreen;

  const _SatellitePainter({
    required this.tle,
    required this.now,
    required this.toScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final utc = now.toUtc();

    final path = Path();
    var has = false;
    var prev = Offset.zero;
    for (var m = -45; m <= 45; m++) {
      final p = subPoint(tle, utc.add(Duration(minutes: m)));
      final o = toScreen(p.lat, p.lng);
      if (!has) {
        path.moveTo(o.dx, o.dy);
        has = true;
      } else if ((o.dx - prev.dx).abs() > size.width / 2) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
      prev = o;
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = C.cyan.withValues(alpha: 0.75),
    );

    final sub = subPoint(tle, utc);
    final center = toScreen(sub.lat, sub.lng);

    const earthR = 6378.137;
    final radDeg = math.acos(earthR / (earthR + sub.altKm)) * 180 / math.pi;
    final cosLat = math.cos(sub.lat * math.pi / 180).abs().clamp(0.15, 1.0);
    final dLat = radDeg.clamp(-80.0, 80.0);
    final dLng = (radDeg / cosLat).clamp(-60.0, 60.0);
    final vEdge = toScreen((sub.lat + dLat).clamp(-89.0, 89.0), sub.lng);
    final hEdge = toScreen(sub.lat, sub.lng + dLng);
    final dy = (vEdge - center).distance;
    final dx = (hEdge - center).distance;
    if (dx.isFinite && dy.isFinite && dx > 1 && dy > 1) {
      final rect =
          Rect.fromCenter(center: center, width: dx * 2, height: dy * 2);
      canvas.drawOval(rect, Paint()..color = C.cyan.withValues(alpha: 0.06));
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = C.cyan.withValues(alpha: 0.55),
      );
    }

    canvas.drawCircle(center, 4, Paint()..color = C.cyan);
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = C.cyan,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: tle.name.split(' ').first,
        style: TextStyle(
          fontSize: 10,
          color: C.cyan,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center + const Offset(10, -7));
  }

  @override
  bool shouldRepaint(covariant _SatellitePainter old) =>
      old.now != now || old.tle != tle;
}

class _HeatmapPainter extends CustomPainter {
  final List<Station> stations;
  final Offset Function(double lat, double lng) toScreen;
  _HeatmapPainter({
    required this.stations,
    required this.toScreen,
    this.level = 1,
    this.rot = 0,
  });

  final double rot;

  final int level;
  double get _levelScale => level == 0 ? 0.7 : (level >= 2 ? 1.5 : 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    if (stations.isEmpty || size.isEmpty) return;
    final cell = 28.0 * _levelScale;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    final grid = List<int>.filled(cols * rows, 0);
    for (final s in stations) {
      final p = toScreen(s.lat, s.lng);
      if (p.dx < 0 || p.dx > size.width || p.dy < 0 || p.dy > size.height) {
        continue;
      }
      final cx = (p.dx / cell).floor().clamp(0, cols - 1);
      final cy = (p.dy / cell).floor().clamp(0, rows - 1);
      grid[cy * cols + cx]++;
    }
    var maxC = 0;
    for (final v in grid) {
      if (v > maxC) maxC = v;
    }
    if (maxC <= 0) return;

    for (var cy = 0; cy < rows; cy++) {
      for (var cx = 0; cx < cols; cx++) {
        final c = grid[cy * cols + cx];
        if (c == 0) continue;
        final t = c / maxC;
        final center = Offset(cx * cell + cell / 2, cy * cell + cell / 2);
        final color = _heatColor(t);
        final alpha = 0.16 + t * 0.5;
        final r = cell * 0.9 + t * 6;
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..shader = ui.Gradient.radial(
              center,
              r,
              [
                color.withValues(alpha: alpha),
                color.withValues(alpha: alpha * 0.55),
                color.withValues(alpha: 0),
              ],
              [0.0, 0.5, 1.0],
            ),
        );
      }
    }
  }

  Color _heatColor(double t) {
    const stops = [
      Color(0xFF2563EB),
      Color(0xFF06B6D4),
      Color(0xFFFACC15),
      Color(0xFFEF4444),
    ];
    final x = t.clamp(0.0, 1.0) * (stops.length - 1);
    final i = x.floor().clamp(0, stops.length - 2);
    return Color.lerp(stops[i], stops[i + 1], x - i)!;
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter old) =>
      old.stations != stations || old.rot != rot;
}

class _OverlayInsetClipper extends CustomClipper<Rect> {
  final double left;

  final double top;

  final double bottom;

  _OverlayInsetClipper({
    required this.left,
    required this.top,
    required this.bottom,
  });

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
        left.clamp(0.0, size.width),
        top.clamp(0.0, size.height),
        size.width,
        (size.height - bottom).clamp(0.0, size.height),
      );

  @override
  bool shouldReclip(covariant _OverlayInsetClipper old) =>
      old.left != left || old.top != top || old.bottom != bottom;
}
