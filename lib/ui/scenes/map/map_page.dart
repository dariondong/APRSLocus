import 'dart:math' as math;
import '../../../domain/beacon/beacon_phase.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../widgets/guide.dart';
import '../../../model/station.dart';
import '../../../model/track_point.dart';
import '../../../model/chat_group.dart';
import '../../../utils/geo.dart';
import '../../../utils/pos_quality.dart';
import '../settings/settings_pages.dart';
import 'map_links.dart';
import '../../../domain/radio/propagation_forecast.dart';
import '../../../domain/repositories/hf_repository.dart';
import '../../../domain/repositories/propagation_repository.dart';
import 'propagation_config_sheet.dart';
import 'propagation_controller.dart';
import 'propagation_dock.dart';
import 'propagation_legend.dart';
import 'propagation_overlay.dart';
import '../../widgets/common_widgets.dart';
import 'station_detail.dart';
import '../../widgets/station_note.dart';
import 'tile_map.dart';
import 'map_viewport.dart';
import 'station_marker_layer.dart';
import 'vector_map.dart';
import 'station_density.dart';
import 'station_heat_controller.dart';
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
import '../../../model/satellite.dart';
import '../../../domain/satellite/orbit.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_intent_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/power_save_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import 'map_view_model.dart';

class MapPage extends StatelessWidget {
  final MapViewModel? viewModel;
  final String searchQuery;

  final double topInset;

  final double bottomInset;

  final double leftInset;

  final bool isActive;

  final bool frozen;
  const MapPage({
    super.key,
    this.viewModel,
    this.searchQuery = '',
    this.isActive = true,
    this.frozen = false,
    this.topInset = 0,
    this.bottomInset = 0,
    this.leftInset = 0,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final view = _MapPageView(
      searchQuery: searchQuery,
      isActive: isActive,
      frozen: frozen,
      topInset: topInset,
      bottomInset: bottomInset,
      leftInset: leftInset,
    );
    if (vm != null) {
      return ChangeNotifierProvider<MapViewModel>.value(value: vm, child: view);
    }
    return ChangeNotifierProvider<MapViewModel>(
      create: _createMapViewModel,
      child: view,
    );
  }
}

MapViewModel _createMapViewModel(BuildContext ctx) => MapViewModel(
  mapSettings: ctx.read<MapSettingsRepository>(),
  uiSettings: ctx.read<UiSettingsRepository>(),
  location: ctx.read<LocationRepository>(),
  identity: ctx.read<IdentityRepository>(),
  stats: ctx.read<StationStatsRepository>(),
  detail: ctx.read<StationDetailRepository>(),
  beacon: ctx.read<BeaconRepository>(),
  health: ctx.read<HealthRepository>(),
  links: ctx.read<DeviceLinksRepository>(),
  powerSave: ctx.read<PowerSaveRepository>(),
  onAir: ctx.read<OnAirRepository>(),
  groups: ctx.read<TrackGroupRepository>(),
  intent: ctx.read<MapIntentRepository>(),
  ticker: ctx.read<TickerRepository>(),
  satellite: ctx.read<SatelliteCoordinator>(),
);

class _MapPageView extends StatefulWidget {
  final String searchQuery;

  final double topInset;

  final double bottomInset;

  final double leftInset;

  final bool isActive;

  final bool frozen;
  const _MapPageView({
    this.searchQuery = '',
    this.isActive = true,
    this.frozen = false,
    this.topInset = 0,
    this.bottomInset = 0,
    this.leftInset = 0,
  });
  @override
  State<_MapPageView> createState() => _MapPageViewState();
}

class _MapPageViewState extends State<_MapPageView>
    with TickerProviderStateMixin {
  MapViewModel get _vm => context.read<MapViewModel>();

  MapState get _st => _vm.state;

  late final MapViewportController _viewport;
  late final Listenable _heatRepaint;
  bool _lastShowHeatmap = false;
  bool _lastRotated = false;
  double get _zoom => _viewport.value.zoom;
  Offset get _pan => _viewport.value.pan;
  bool _showTracks = true;
  bool _heatEnabled = true;
  StationHeatController? _heatCtrl;

  bool _toolsOpen = false;

  int get _followMode => _st.mapFollowMode;

  bool get _followMe => _followMode > 0;

  late final AnimationController _rotCtrl;
  Tween<double> _rotTween = Tween<double>(begin: 0, end: 0);
  double get _rot => _viewport.value.rot;
  double get _rotCos => _viewport.value.rotCos;
  double get _rotSin => _viewport.value.rotSin;

  double _rotWant = 0;

  double _diag = 0;

  Offset? _dragStart;
  static const double _heatZoom = 9.0;
  Size _lastSize = Size.zero;

  _OverlayInsetClipper _ovClip = _OverlayInsetClipper(
    left: 0,
    top: 0,
    bottom: 0,
  );

  MapType get _currentMapType => MapType.values.firstWhere(
    (t) => t.name == _st.mapType,
    orElse: () => MapType.gaode,
  );

  bool get _isSat => isSatelliteMapType(_currentMapType);

  bool get _isVector =>
      _currentMapType == MapType.vector ||
      _currentMapType == MapType.vector_positron;

  bool get _usePluginMap => _isVector;

  bool get _showHeatmap =>
      _heatEnabled && _zoom <= _heatZoom && _visible.length >= 10;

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
  PropagationController? _propCtrl;
  Listenable? _propRepaint;
  late final AnimationController _propFadeCtrl;
  int _propFadeGen = 0;

  @override
  void initState() {
    super.initState();
    _viewport = MapViewportController(
      MapViewport(zoom: 11.0, pan: Offset.zero),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _rotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(_onRotTick);
    _propFadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      value: 1.0,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _propCtrl?.clearPreviousImage();
        }
      });
    _heatCtrl = StationHeatController(
      vsync: this,
      powerSave: () => _st.powerSave || C.perfMode,
    );
    _heatRepaint = Listenable.merge([_heatCtrl!, _viewport]);
    _viewport.addListener(_onViewportChanged);
  }

  void _onViewportChanged() {
    if (!mounted) return;
    if (!_usePluginMap && _showHeatmap && !_lastSize.isEmpty) {
      _ensureHeat(_lastSize);
    }
    final nextHeat = _showHeatmap;
    final nextRot = _rot != 0;
    if (nextHeat != _lastShowHeatmap || nextRot != _lastRotated) {
      _lastShowHeatmap = nextHeat;
      _lastRotated = nextRot;
      setState(() {});
    }
  }

  void _syncPulse() {
    if (_st.powerSave || C.perfMode) {
      if (_pulse.isAnimating) {
        _pulse.stop();
      }
      return;
    }
    final sel = _selected?.call;
    final now = DateTime.now();
    var moving = 0;
    for (final s in _visible) {
      if (s.effectiveStatusAt(now) == St.moving) {
        moving++;
        if (moving > 12) break;
      }
    }
    final desktop =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    final need = sel != null || (!desktop && moving > 0);
    if (moving > 12) {
      if (_pulse.isAnimating) {
        _pulse.stop();
      }
      return;
    }
    if (need && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!need && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  List<Station>? _frozenStations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_propCtrl == null) {
      _propCtrl = PropagationController(
        repository: context.read<PropagationRepository>(),
        hfRepository: context.read<HfRepository>(),
      );
      _propRepaint = Listenable.merge([_propCtrl!, _viewport, _propFadeCtrl]);
    }
  }

  void _syncPropagationOrigin(Size size) {
    final ctrl = _propCtrl;
    if (ctrl == null || !ctrl.config.anyEnabled) return;
    double lat;
    double lng;
    if (_st.myHasFix && _st.myLat != null && _st.myLng != null) {
      lat = _st.myLat!;
      lng = _st.myLng!;
    } else if (size.width > 0 && size.height > 0) {
      final center = _screenToLatLng(size.center(Offset.zero), size);
      lat = center.$1;
      lng = center.$2;
    } else {
      lat = _baseLat;
      lng = _baseLng;
    }
    ctrl.setOrigin(
      lat,
      lng,
      offlineOnly: _st.offlineOnly,
      gpsAltitudeM: _st.myHasFix ? _st.myAlt : null,
    );
  }

  @override
  void didUpdateWidget(covariant _MapPageView old) {
    super.didUpdateWidget(old);
    if (old.frozen && !widget.frozen) {
      _frozenStations = null;
    }
  }

  @override
  void dispose() {
    _cancelAnim();
    _viewport.removeListener(_onViewportChanged);
    _heatCtrl?.dispose();
    _heatCtrl = null;
    _propCtrl?.dispose();
    _propCtrl = null;
    _viewport.dispose();
    _pulse.dispose();
    _rotCtrl.dispose();
    _propFadeCtrl.dispose();
    _hover.dispose();
    super.dispose();
  }

  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  bool get _isGcjTile => !_usePluginMap && isGcjMapType(_currentMapType);

  bool get _wrapWorld => !isBaiduMapType(_currentMapType);

  double get _worldWidthPx => worldWidthAtZoom(_zoom);

  (double, double) get _projBase =>
      _isGcjTile ? _gcjBase : (_baseLat, _baseLng);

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

  MapTransform _transformFor(Size size) => MapTransform(
    viewport: _viewport.value,
    mapType: _currentMapType,
    size: size,
  );

  Offset _toCanvas(double lat, double lng, Size childSize) =>
      _transformFor(childSize).latLngToCanvas(lat, lng);

  Offset _toScreen(double lat, double lng, Size size) =>
      _transformFor(size).latLngToScreen(lat, lng);

  List<StationPoint> _heatQuery(GeoRect bounds) => _vm.queryStationPoints(
        bounds,
        query: widget.searchQuery,
        typeNameOf: (s) => s.typeName,
        deviceNameOf: (s) => s.deviceName,
      );

  Offset _heatProject(double lat, double lng) {
    if (_isGcjTile) {
      final g = Gcj.wgsToGcj(lat, lng);
      return _proj.latLngToPx(g.$1, g.$2, 0);
    }
    return _proj.latLngToPx(lat, lng, 0);
  }

  GeoRect _heatQueryBounds(DensityGridSpec grid) {
    final nw = _proj.pxToLatLng(
      Offset(grid.originX, grid.originY),
      0,
    );
    final se = _proj.pxToLatLng(
      Offset(grid.originX + grid.worldWidth, grid.originY + grid.worldHeight),
      0,
    );
    var north = nw.$1;
    var west = nw.$2;
    var south = se.$1;
    var east = se.$2;
    final span = east - west;
    if (_isGcjTile) {
      final a = Gcj.gcjToWgs(north, wrapLng(west));
      final b = Gcj.gcjToWgs(south, wrapLng(east));
      north = a.$1;
      west = a.$2;
      south = b.$1;
      east = b.$2;
    }
    double clampLat(double v) => v < -85 ? -85 : (v > 85 ? 85 : v);
    north = clampLat(north);
    south = clampLat(south);
    if (_wrapWorld) {
      final r = wrapLongitudeRange(
        span >= 360 ? -180 : west,
        span >= 360 ? 180 : east,
      );
      west = r.west;
      east = r.east;
    } else {
      west = west.clamp(-180.0, 180.0).toDouble();
      east = east.clamp(-180.0, 180.0).toDouble();
    }
    return GeoRect(south: south, west: west, north: north, east: east);
  }

  void _ensureHeat(Size size) {
    final ctrl = _heatCtrl;
    if (ctrl == null || size.isEmpty) return;
    final zoom = _zoom;
    final cellWorld = StationDensity.cellScreenPx / math.pow(2, zoom);
    final pow2 = math.pow(2, zoom).toDouble();
    final centerPx0 = _proj.latLngToPx(_projBase.$1, _projBase.$2, 0);
    final cosR = _rotCos.abs();
    final sinR = _rotSin.abs();
    final halfW = (size.width / 2) * cosR + (size.height / 2) * sinR;
    final halfH = (size.width / 2) * sinR + (size.height / 2) * cosR;
    final left = centerPx0.dx + (-halfW - _pan.dx) / pow2;
    final right = centerPx0.dx + (halfW - _pan.dx) / pow2;
    final top = centerPx0.dy + (-halfH - _pan.dy) / pow2;
    final bottom = centerPx0.dy + (halfH - _pan.dy) / pow2;
    final grid = StationDensity.specFor(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      cell: cellWorld,
    );
    final dataKey = Object.hash(
      _vm.visibleFilterHash(widget.searchQuery),
      _st.stationsVersion,
      _isGcjTile,
      _currentMapType.name,
    );
    final req = HeatFrameRequest(
      dataKey: dataKey,
      level: _st.heatLevel,
      zoom: zoom,
      cellWorld: cellWorld,
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      queryBounds: _heatQueryBounds(grid),
      worldWidth: _wrapWorld ? worldWidthAtZoom(0) : 0,
    );
    ctrl.request(
      req,
      query: _heatQuery,
      project: _heatProject,
      ptsTag: _currentMapType,
    );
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
    final st = _st;
    final course = st.myCourse;
    final moving = (st.mySpeed ?? 0) > 0.5;
    final bool headingUp =
        _followMode == 2 &&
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
    _heatCtrl?.markViewChanged();
    _viewport.setRotation(r);
  }

  Widget _mapCanvas(Size size, Widget child) {
    if (_rot == 0 || _diag <= 0) return child;
    return ClipRect(
      child: ValueListenableBuilder<MapViewport>(
        valueListenable: _viewport,
        child: OverflowBox(
          minWidth: _diag,
          maxWidth: _diag,
          minHeight: _diag,
          maxHeight: _diag,
          child: SizedBox(width: _diag, height: _diag, child: child),
        ),
        builder: (_, vp, inner) => Transform.rotate(
          angle: vp.rot,
          child: inner,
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
      if (_st.coordDatum == 'gcj') return (g.$1, wrapLng(g.$2));
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  Offset _panFor(double lat, double lng, double zoom) =>
      MapTransform.panFor(lat, lng, zoom, _currentMapType);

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
      _heatCtrl?.markViewChanged();
      final t = Curves.easeOutCubic.transform(ctrl.value);
      final z = _fromZoom + (_toZoom - _fromZoom) * t;
      final wc = Offset.lerp(wc1, wc2, t)!;
      final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, z);
      _viewport.setView(z, c - wc * math.pow(2, z - ref).toDouble());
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
    _heatCtrl?.markViewChanged();
    _viewport.setView(zoom, pan);
  }

  void _panDelta(Offset delta) {
    _cancelAnim();
    _heatCtrl?.markViewChanged();
    _viewport.panBy(delta);
  }

  Offset _panForCenter(double newZoom) {
    final sf = math.pow(2, newZoom - _zoom).toDouble();
    return _pan * sf;
  }

  Set<TypeGroup> get _hiddenTypes => _st.mapHiddenTypes;

  List<Station> get _visible => _vm.visibleStations(
    widget.searchQuery,
    typeNameOf: (s) => s.typeName,
    deviceNameOf: (s) => s.deviceName,
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return const SizedBox.shrink();
    }
    final vm = context.watch<MapViewModel>();
    final st = vm.state;
    _handleViewFocus();
    _handleStrategyJump();
    if (st.pickSeq != _lastPickSeq) {
      _lastPickSeq = st.pickSeq;
      final newPick = st.pickMode;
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
        final st0 = st;
        if (_followMe &&
            st0.myHasFix &&
            st0.myLat != null &&
            st0.myLng != null) {
          final target = _panFor(st0.myLat!, st0.myLng!, _zoom);
          if (target != _pan) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || !_followMe) return;
              final cur = _st;
              if (!cur.myHasFix || cur.myLat == null || cur.myLng == null) {
                return;
              }
              _viewport.setPan(_panFor(cur.myLat!, cur.myLng!, _zoom));
            });
          }
        }
        _syncRot();
        _lastShowHeatmap = _showHeatmap;
        _lastRotated = _rot != 0;
        if (!_usePluginMap && _showHeatmap) {
          _ensureHeat(size);
        } else {
          _heatCtrl?.cancelPending();
        }
        final vis = _visible;
        final showFocusMarker =
            !_usePluginMap &&
            st.mapFocus != null &&
            st.mapFocusSeq != 0 &&
            !vis.any((s) => s.call == st.mapFocus!.call);
        final searched = widget.searchQuery.trim().isNotEmpty;
        final double padBottom = MediaQuery.of(context).padding.bottom;
        final double padRight = MediaQuery.of(context).padding.right;
        final MapToolbarLayout tools = MapToolbar.layout(
          height: size.height,
          topInset: widget.topInset,
          bottomInset: widget.bottomInset,
          padBottom: padBottom,
          beaconOn: _st.connected && _st.myHasFix,
        );
        final double topBase = tools.topBase;
        final bool roomForBottom = tools.roomForBottom;
        final double rightGutter = tools.rightGutter;
        final bool propActive = _propCtrl?.config.anyEnabled ?? false;
        final bool darkBasemap =
            _isSat || _currentMapType == MapType.carto_dark;
        if (propActive) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _propCtrl?.setDarkBasemap(darkBasemap);
            _syncPropagationOrigin(size);
          });
        }
        final double propDockBottom = (roomForBottom
                ? (_st.connected && _st.myHasFix ? 108.0 : 54.0)
                : 14.0) +
            padBottom +
            widget.bottomInset;
        final bool propCompact =
            (size.width - widget.leftInset - padRight) < 600.0;
        final double propHudReserve = propCompact ? 96.0 : 112.0;
        final double railBottom = propActive
            ? math.min(
                tools.roomForBottom
                    ? tools.barsTop - 8
                    : size.height - 14 - padBottom,
                size.height - propDockBottom - propHudReserve,
              )
            : (tools.roomForBottom
                ? tools.barsTop - 8
                : size.height - 14 - padBottom);
        _ovClip = _OverlayInsetClipper(
          left: widget.leftInset,
          top: widget.topInset,
          bottom: tools.clipBottom,
        );
        if (widget.frozen) {
          if (_pulse.isAnimating) {
            _pulse.stop();
          }
        } else {
          _syncPulse();
        }

        return Stack(
          children: [
            GuideSheetOnce(guideId: 'home', enabled: widget.isActive),
            RepaintBoundary(
              child: Listener(
                onPointerDown: (e) => _dragStart = e.position,
                onPointerMove: (e) {
                  final start = _dragStart;
                  if (!_followMe || start == null) return;
                  if ((e.position - start).distance < 6) return;
                  _dragStart = null;
                  setState(() => _vm.setMapFollowMode(0));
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
                          stationsVersion: _st.stationsVersion,
                          myCall: _st.myFullCall,
                          heatEnabled: _heatEnabled,
                          heatZoom: _heatZoom,
                          heatLevel: _st.heatLevel,
                          heatQuery: _heatQuery,
                          heatDataKey: Object.hash(
                            _vm.visibleFilterHash(widget.searchQuery),
                            _st.stationsVersion,
                          ),
                          powerSave: _st.powerSave || C.perfMode,
                          myHasFix: _st.myHasFix,
                          myLat: _st.myLat,
                          myLng: _st.myLng,
                          myCourse: _st.myCourse,
                          myTrack: _st.myTrack,
                          selectedCall: _selected?.call,
                          selectedTrack: _selected?.track ?? const [],
                          selectedColor: _selected?.color,
                          focusSeq: _st.mapFocusSeq,
                          focusLat: _st.mapFocus?.lat,
                          focusLng: _st.mapFocus?.lng,
                          actionSeq: _mapActionSeq,
                          action: _mapAction,
                          showTracks: _showTracks,
                          follow: _followMe,
                          showStationLabels: _st.mapLabelsAlways,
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
                            viewport: _viewport,
                            onPan: _panDelta,
                            onViewChanged: _setView,
                            onZoomRequest: (z, p) => _animateTo(z, p),
                            onTap: _handleMapTap,
                            mapType: _currentMapType,
                            cacheEnabled: _st.tileCacheOn,
                            offlineOnly: _st.offlineOnly,
                            overlay: _markerOverlay(),
                          ),
                        ),
                ),
              ),
            ),
            if (!_usePluginMap && _showTracks && _st.myTrack.length > 1)
              IgnorePointer(
                child: ClipRect(
                  clipper: _ovClip,
                  child: CustomPaint(
                    size: size,
                    painter: _TrackOverlayPainter(
                      points: _st.myTrack,
                      color: C.blue,
                      viewport: _viewport,
                      mapType: _currentMapType,
                    ),
                  ),
                ),
              ),
            if (!_usePluginMap && _st.beaconMarks.isNotEmpty)
              IgnorePointer(
                child: ClipRect(
                  clipper: _ovClip,
                  child: CustomPaint(
                    size: size,
                    painter: _BeaconMarkPainter(
                      points: _st.beaconMarks,
                      color: C.orange,
                      viewport: _viewport,
                      mapType: _currentMapType,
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
                      viewport: _viewport,
                      mapType: _currentMapType,
                    ),
                  ),
                ),
              ),
            if (!_usePluginMap && _st.myHasFix && _st.myAccuracy > 0)
              IgnorePointer(
                child: ClipRect(
                  clipper: _ovClip,
                  child: CustomPaint(
                    size: size,
                    painter: _MyAccuracyPainter(
                      lat: _st.myLat!,
                      lng: _st.myLng!,
                      accuracyM: _st.myAccuracy,
                      viewport: _viewport,
                      mapType: _currentMapType,
                    ),
                  ),
                ),
              ),
            if (_showHeatmap && !_usePluginMap)
              IgnorePointer(
                child: ClipRect(
                  clipper: _ovClip,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: size,
                      painter: _HeatmapPainter(
                        ctrl: _heatCtrl!,
                        viewport: _viewport,
                        mapType: _currentMapType,
                        repaint: _heatRepaint,
                      ),
                    ),
                  ),
                ),
              ),
            if (!_usePluginMap && _st.satelliteMode && _st.satSelected != null)
              IgnorePointer(
                child: ClipRect(
                  clipper: _ovClip,
                  child: CustomPaint(
                    size: size,
                    painter: _SatellitePainter(
                      tle: _st.satSelected!,
                      tick: vm.tick,
                      viewport: _viewport,
                      mapType: _currentMapType,
                    ),
                  ),
                ),
              ),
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
                      if (!st.startChecklistSeen) _startChecklist(st),
                      if (_pickMode) _pickBanner(),
                      if (searched) _searchHint(vis.length),
                      if (_st.myHr != null) _hrChip(),
                      _mapSummaryCard(vis, searched),
                      ...deviceQuickChips(context),
                    ],
                  ),
                ),
              ),
            ),
            if (showFocusMarker)
              Positioned.fill(
                child: IgnorePointer(
                  child: ValueListenableBuilder<MapViewport>(
                    valueListenable: _viewport,
                    builder: (_, _, _) => Stack(
                      children: [_focusMarker(size)],
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: BackdropGroup(
                child: Stack(
                  children: [
                    if (_toolsOpen)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _toolsOpen = false),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    Positioned(
                      right: 14 + padRight,
                      top: topBase,
                      child: _rightToolbar(),
                    ),
                    Positioned(
                      right: 14 + padRight,
                      top: topBase + 54,
                      child: _toolsPanel(
                        math.max(
                          140.0,
                          size.height - (topBase + 54) - 74 - padBottom,
                        ),
                      ),
                    ),
                    if (roomForBottom && _st.connected && _st.myHasFix)
                      Positioned(
                        left: 14 + widget.leftInset,
                        right: 14 + padRight,
                        bottom:
                            62 +
                            MediaQuery.of(context).padding.bottom +
                            widget.bottomInset,
                        child: ValueListenableBuilder<int>(
                          valueListenable: vm.tick,
                          builder: (_, _, _) => _beaconBar(),
                        ),
                      ),
                    if (roomForBottom)
                      Positioned(
                        left: 14 + widget.leftInset,
                        right: 14 + padRight,
                        bottom:
                            14 +
                            MediaQuery.of(context).padding.bottom +
                            widget.bottomInset,
                        child: ListenableBuilder(
                          listenable: Listenable.merge([_hover, _viewport]),
                          builder: (_, _) => _bottomControls(_hover.value),
                        ),
                      ),
                    if (_propCtrl != null)
                      Positioned(
                        left: 14 + widget.leftInset,
                        right: 14 + padRight,
                        bottom: propDockBottom,
                        child: ListenableBuilder(
                          listenable: _propCtrl!,
                          builder: (_, _) {
                            final ctrl = _propCtrl!;
                            if (!ctrl.config.anyEnabled) {
                              return const SizedBox.shrink();
                            }
                            final legendMaxH = math.max(
                              96.0,
                              size.height -
                                  propDockBottom -
                                  topBase -
                                  (propCompact ? 110.0 : 130.0),
                            );
                            final inspected = ctrl.inspectedPoint;
                            final inspectDur = (C.perfMode ||
                                    _st.powerSave ||
                                    MediaQuery.disableAnimationsOf(context))
                                ? Duration.zero
                                : const Duration(milliseconds: 160);
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: PropagationLegend(
                                    controller: ctrl,
                                    compact: propCompact,
                                    maxHeight: legendMaxH,
                                  ),
                                ),
                                AnimatedSize(
                                  duration: inspectDur,
                                  curve: Curves.easeOutCubic,
                                  alignment: Alignment.bottomCenter,
                                  child: AnimatedOpacity(
                                    duration: inspectDur,
                                    curve: Curves.easeOut,
                                    opacity: inspected != null ? 1.0 : 0.0,
                                    child: AnimatedSlide(
                                      duration: inspectDur,
                                      curve: Curves.easeOutCubic,
                                      offset: inspected != null
                                          ? Offset.zero
                                          : const Offset(0, 0.12),
                                      child: inspected != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                              ),
                                              child: PropagationInspectStrip(
                                                readout: inspected,
                                                onClose: ctrl.clearInspection,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                PropagationDock(
                                  controller: ctrl,
                                  onOpenConfig: _openPropagationConfig,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    if (_st.mapCenterCoord)
                      Positioned.fill(
                        child: ValueListenableBuilder<MapViewport>(
                          valueListenable: _viewport,
                          builder: (_, _, _) => _centerCoord(size),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  bool _handleViewFocus() {
    final focus = _st.mapFocus;
    if (focus != null && _st.mapFocusSeq != _lastFocusSeq) {
      _lastFocusSeq = _st.mapFocusSeq;
      _lastFocusedCall = focus.call;
      _didInitView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _cancelAnim();
        _viewport.setView(14.0, _panFor(focus.lat, focus.lng, 14.0));
        setState(() {
          _selected = focus;
          _vm.setMapFollowMode(0);
        });
      });
      return true;
    }
    if (!_didInitView) {
      _didInitView = true;
      if (_st.myHasFix) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _animateTo(13.0, _panFor(_st.myLat!, _st.myLng!, 13.0));
        });
      }
    }
    return false;
  }

  Widget _markerOverlay() {
    final selected = _selected;
    final List<Station> markerStations;
    if (widget.frozen) {
      markerStations = _frozenStations ??= _visible;
    } else {
      _frozenStations = null;
      markerStations = _visible;
    }
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final canvas = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            if (_propCtrl != null) _buildPropagationMapLayer(canvas),
            if (!_showHeatmap)
              RepaintBoundary(
                child: StationMarkerLayer(
                  viewport: _viewport,
                  mapType: _currentMapType,
                  stations: markerStations,
                  selectedCall: selected?.call,
                  showLabelsAlways: _st.mapLabelsAlways,
                  isSatellite: _isSat,
                  frozen: widget.frozen,
                  pulse: _pulse,
                  onTap: (s) => setState(() {
                    _selected = s;
                    _syncPulse();
                  }),
                  onDoubleTap: _openDetail,
                  onLongPress: _showQuickMessage,
                ),
              ),
            if (_st.myHasFix)
              ValueListenableBuilder<MapViewport>(
                valueListenable: _viewport,
                builder: (_, _, _) => _myMarker(canvas),
              ),
            if (!_showHeatmap && selected != null)
              ValueListenableBuilder<MapViewport>(
                valueListenable: _viewport,
                builder: (_, _, _) => _selectedInfoOverlay(canvas, selected),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPropagationMapLayer(Size size) {
    return ListenableBuilder(
      listenable: _propCtrl!,
      builder: (ctx, _) {
        final ctrl = _propCtrl!;
        final cfg = ctrl.config;
        if (!cfg.anyEnabled) return const SizedBox.shrink();
        final gen = ctrl.imageGeneration;
        if (gen != _propFadeGen) {
          _propFadeGen = gen;
          final reduceMotion = C.perfMode ||
              _st.powerSave ||
              MediaQuery.disableAnimationsOf(ctx);
          if (reduceMotion || ctrl.previousImage == null) {
            _propFadeCtrl.value = 1.0;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) ctrl.clearPreviousImage();
            });
          } else {
            _propFadeCtrl.forward(from: 0.0);
          }
        }
        final st = ctrl.state;
        final vhfImage = switch (st) {
          PropagationReady(:final image) => image,
          PropagationLoading(:final previousImage) => previousImage,
          _ => null,
        };
        final vhfBounds = switch (st) {
          PropagationReady(:final renderBounds) => renderBounds,
          PropagationLoading(:final previousBounds) => previousBounds,
          _ => null,
        };
        final vhfContours = switch (st) {
          PropagationReady(:final contours) => contours,
          PropagationLoading(:final previousContours) => previousContours,
          _ => const <Never>[],
        };
        final vhfTheme = switch (st) {
          PropagationReady(:final theme) => theme,
          PropagationLoading(:final previousTheme) =>
            previousTheme ?? ctrl.activeVisualTheme,
          _ => ctrl.activeVisualTheme,
        };
        return IgnorePointer(
          child: ClipRect(
            clipper: _ovClip,
            child: Stack(
              children: [
                if (cfg.hfEnabled)
                  CustomPaint(
                    size: size,
                    painter: HfGraylineOverlayPainter(
                      forecast: PropagationForecast(
                        hf: ctrl.hfNow,
                        bandName: cfg.activeHfBand.forecastBandName,
                        freqMhz: cfg.activeHfBand.defaultFreqMhz,
                        originLat: ctrl.originLat,
                        originLng: ctrl.originLng,
                      ),
                      atUtc: ctrl.selectedTimeUtc,
                      viewport: _viewport,
                      mapType: _currentMapType,
                      theme: vhfTheme,
                      repaint: _propRepaint,
                    ),
                  ),
                if (cfg.vhfEnabled && vhfImage != null && vhfBounds != null)
                  CustomPaint(
                    size: size,
                    painter: VhfPropagationOverlayPainter(
                      image: vhfImage,
                      bounds: vhfBounds,
                      previousImage: ctrl.previousImage,
                      previousBounds: ctrl.previousRenderBounds,
                      fadeAnimation: _propFadeCtrl,
                      contours: vhfContours,
                      theme: vhfTheme,
                      viewport: _viewport,
                      mapType: _currentMapType,
                      originLat: ctrl.originLat,
                      originLng: ctrl.originLng,
                      inspectedLat: ctrl.inspectedPoint?.lat,
                      inspectedLng: ctrl.inspectedPoint?.lng,
                      repaint: _propRepaint,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _selectedInfoOverlay(Size size, Station s) {
    final t = _transformFor(size);
    final p = t.latLngToCanvas(s.lat, s.lng);
    final y = p.dy;
    const margin = 60.0;
    if (y < -margin || y > size.height + margin) return const SizedBox.shrink();
    final x0 = p.dx;
    final worldW = t.wrapWorld ? t.worldWidthPx : 0.0;
    final int k0;
    final int k1;
    if (worldW > 0) {
      final r = worldCopyRange(x0, -margin, size.width + margin, worldW);
      k0 = r.$1;
      k1 = r.$2;
      if (k0 > k1) return const SizedBox.shrink();
    } else {
      if (x0 < -margin || x0 > size.width + margin) {
        return const SizedBox.shrink();
      }
      k0 = 0;
      k1 = 0;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var k = k0; k <= k1; k++)
          _selectedInfoAt(s, Offset(x0 + k * worldW, y), size, k),
      ],
    );
  }

  Widget _selectedInfoAt(Station s, Offset pos, Size size, int copy) {
    final chipLeft =
        (pos.dx - 98).clamp(6.0, math.max(6.0, size.width - 202.0)) -
        (pos.dx - 28);
    final chipTop = pos.dy > size.height - 150 ? -78.0 : 34.0;
    return Positioned(
      key: ValueKey('sel-${s.call}@$copy'),
      left: pos.dx - 28,
      top: pos.dy - 28,
      child: Transform.rotate(
        angle: _rot == 0 ? 0 : -_rot,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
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
    );
  }

  Widget _infoWindow(Station s) {
    final online = s.effectiveStatus != St.offline;
    final myLat = _st.myStationLat;
    final myLng = _st.myStationLng;
    final dist = myLat == null || myLng == null
        ? null
        : '${s.distKm(myLat, myLng).toStringAsFixed(1)} km';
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
                  Text(
                    dist,
                    style: ts(9.5, c: C.slate, w: FontWeight.w600),
                  ),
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
              StationNote(
                comment,
                maxLines: 2,
                style: ts(10, c: C.ink, h: 1.35),
              ),
            ],
            if (statusText.isNotEmpty) ...[
              const SizedBox(height: 3),
              StationNote(
                statusText,
                maxLines: 1,
                style: ts(10, c: C.purple, h: 1.35),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _myMarker(Size canvas) {
    final p = _toCanvas(_st.myLat!, _st.myLng!, canvas);
    final x0 = p.dx;
    final y = p.dy;
    if (y < -80 || y > canvas.height + 80) return const SizedBox.shrink();
    final worldW = _wrapWorld ? _worldWidthPx : 0.0;
    final (k0, k1) = worldW > 0
        ? worldCopyRange(x0, -80, canvas.width + 80, worldW)
        : (0, 0);
    if (worldW <= 0 && (x0 < -80 || x0 > canvas.width + 80)) {
      return const SizedBox.shrink();
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var k = k0; k <= k1; k++)
          _myMarkerAt(Offset(x0 + k * worldW, y), k),
      ],
    );
  }

  Widget _myMarkerAt(Offset pos, int copy) {
    return Positioned(
      key: ValueKey('me@$copy'),
      left: pos.dx - 40,
      top: pos.dy - 40,
      child: GestureDetector(
        onTap: _showMyPanel,
        behavior: HitTestBehavior.opaque,
        child: Transform.rotate(
          angle: _rot == 0 ? 0 : -_rot,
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
                    course: _st.myCourse == null
                        ? null
                        : _st.myCourse! + _rot * 180 / math.pi,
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
                        '${S.of(context).meLabel} · ${_st.myCall}',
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
      ),
    );
  }

  Widget _focusMarker(Size size) {
    final f = _st.mapFocus;
    if (f == null || _st.mapFocusSeq == 0) {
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
                child: const Icon(
                  Icons.place_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
              Positioned(
                top: -18,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 140),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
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
    final vm = _vm;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider<MapViewModel>.value(
        value: vm,
        child: Builder(
          builder: (ctx) {
            final st = ctx.watch<MapViewModel>().state;
            final b = ctx.read<MapViewModel>().beacon;
            return MaterialSurface(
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
                                  localizedLocationStatus(
                                    context,
                                    st.locStatus,
                                  ),
                                  style: ts(
                                    11,
                                    c: st.myPositionReportable
                                        ? C.green
                                        : C.yellow,
                                  ),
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
                          valueListenable: vm.tick,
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
                              KV(
                                'Maidenhead',
                                st.myGrid,
                                icon: Icons.grid_4x4_rounded,
                              ),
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
                                    ? '智能 · ${S.of(context).secondsValue(b.beaconIntervalNow)}'
                                    : S
                                          .of(context)
                                          .secondsValue(b.beaconIntervalNow),
                                icon: Icons.timer_rounded,
                              ),
                              const SizedBox(height: 8),
                              KV(
                                S.of(context).beaconsSentLabel,
                                S.of(context).countTimes(b.beaconsSent),
                                icon: Icons.sync_rounded,
                              ),
                              const SizedBox(height: 8),
                              KV(
                                S.of(context).nextBeaconLabel,
                                b.nextBeaconIn,
                                icon: Icons.access_time_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 14),
                      if (st.useSimLocation || st.myFixCoarse) ...[
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              vm.useGpsLocation();
                            },
                            icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                            label: Text(S.of(context).startGps),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: C.green,
                              side: BorderSide(
                                color: C.green.withValues(alpha: 0.5),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              textStyle: ts(12, w: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                final result = vm.sendBeacon();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      beaconSendMessage(S.of(context), result),
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: Icon(Icons.send_rounded, size: 16),
                              label: Text(S.of(context).manualBeacon),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.green,
                                side: BorderSide(
                                  color: C.green.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                textStyle: ts(12, w: FontWeight.w600),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                vm.finishPick();
                                setState(() => _pickMode = false);
                                vm.startPick();
                              },
                              icon: Icon(
                                Icons.edit_location_alt_rounded,
                                size: 16,
                              ),
                              label: Text(S.of(context).reselectPoint),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.blue,
                                side: BorderSide(
                                  color: C.blue.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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
                              onPressed:
                                  (st.myLat != null &&
                                      st.myLng != null &&
                                      st.myFullCall.isNotEmpty)
                                  ? () {
                                      Navigator.pop(context);
                                      openOnAprsTv(context, st.myFullCall);
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.travel_explore_rounded,
                                size: 16,
                              ),
                              label: Text(S.of(context).viewOnAprsTv),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.blue,
                                side: BorderSide(
                                  color: C.blue.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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
                                  color: C.blue.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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
            );
          },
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
      _vm.setMyPosition(lat, lng);
      _vm.finishPick();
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
                  fmtLat(lat, _st.coordFmt),
                  fmtLng(lng, _st.coordFmt),
                ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _selected = null);
    final ctrl = _propCtrl;
    if (ctrl != null && ctrl.config.vhfEnabled && !_lastSize.isEmpty) {
      final (lat, lng) = _screenToLatLng(
        _canvasToPage(pos, _lastSize),
        _lastSize,
      );
      ctrl.inspectAt(lat, lng);
    }
  }

  void _handleMapLatLng(double lat, double lng) {
    if (_pickMode) {
      _vm.setMyPosition(lat, lng);
      _vm.finishPick();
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
                  fmtLat(lat, _st.coordFmt),
                  fmtLng(lng, _st.coordFmt),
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
      builder: (_) => StationDetail(station: s),
    );
  }

  void _showQuickMessage(Station s) {
    final vm = _vm;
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
                            Text(s.call, style: ts(11, c: C.slate)),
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
                      vm.sendMessage(s.call, text);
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
                            vm.sendMessage(s.call, text);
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

  Widget _startChecklist(MapState st) {
    if (st.startChecklistSeen) return const SizedBox.shrink();
    final callDone = st.myCall.trim().isNotEmpty;
    final linkDone = st.connected;
    final stationDone = st.hasStations;
    if (callDone && linkDone && stationDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _vm.markStartChecklistSeen();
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
                child: Text(
                  s.startTitle,
                  style: ts(11.5, c: C.blue, w: FontWeight.w800),
                ),
              ),
              GestureDetector(
                onTap: () => _vm.markStartChecklistSeen(),
                child: Icon(Icons.close_rounded, size: 14, color: C.grey),
              ),
            ],
          ),
          _startStep(
            callDone,
            s.callsign,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StationSettingsPage()),
            ),
          ),
          _startStep(
            linkDone,
            s.dataSourceTitle,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DeviceSettingsPage()),
            ),
          ),
          _startStep(
            stationDone,
            s.stations,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DeviceSettingsPage()),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _vm.requestTab(4),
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
                style: ts(
                  11,
                  c: done ? C.grey : C.slate,
                  w: done ? FontWeight.w500 : FontWeight.w600,
                ),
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
          _vm.finishPick();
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
    final st = _st;
    final hr = st.myHr ?? 0;
    final fromBle = st.bleHrConnected;
    final tag = fromBle ? 'BLE' : (st.garminOn ? 'Garmin' : '');
    final live = fromBle ? st.bleHrBpm != null : st.garminOn;
    return MapRailItem(
      icon: Icons.favorite_rounded,
      iconColor: C.red,
      borderColor: C.red.withValues(alpha: 0.24),
      label: Row(
        children: [
          Text(
            '$hr',
            style: ts(15, c: C.red, w: FontWeight.w800),
          ),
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

  Widget _mapSummaryCard(List<Station> vis, bool searched) {
    final st = _st;
    final s = S.of(context);
    final onAirRepo = context.watch<OnAirRepository>();
    final onAir = onAirRepo.onAirVisible && _st.onAirShowCard;
    final up = onAirRepo.onAirServerUp;
    final on = onAirRepo.onAirOn && up;
    final accent = on ? C.green : C.grey;
    var onAirStatus = '';
    if (onAir) {
      final same = on
          ? onAirRepo.onAirFriends
                .where(
                  (f) =>
                      f.info.freq == onAirRepo.onAirFreq &&
                      (f.info.mode.isEmpty ? 'FM' : f.info.mode) ==
                          (onAirRepo.onAirMode.isEmpty
                              ? 'FM'
                              : onAirRepo.onAirMode),
                )
                .length
          : 0;
      onAirStatus = !up
          ? s.onAirNeedServer
          : !onAirRepo.onAirOn
          ? s.onAirOff
          : onAirRepo.onAirFreq.isEmpty
          ? s.onAirNoFreq
          : '${onAirRepo.onAirInfo.label} · ${s.onAirSameFreq('$same')}';
    }
    return MaterialSurface(
      radius: kRailRadius,
      blurSigma: C.chipBlur,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(kRailRadius),
          boxShadow: elev1(),
          border: Border.all(color: C.border.withValues(alpha: 0.7)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.cell_tower_rounded, size: 14, color: C.slate),
                const SizedBox(width: 7),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _dot(C.green),
                        const SizedBox(width: 4),
                        Text(
                          s.onlineCount(st.online),
                          style: ts(11.5, c: C.green, w: FontWeight.w600),
                        ),
                        const SizedBox(width: 9),
                        _dot(C.blue),
                        const SizedBox(width: 4),
                        Text(
                          s.movingCount(st.moving),
                          style: ts(11.5, c: C.blue, w: FontWeight.w600),
                        ),
                        const SizedBox(width: 9),
                        _dot(C.slate),
                        const SizedBox(width: 4),
                        Text(
                          s.stationCount(vis.length),
                          style: ts(
                            11.5,
                            c: searched ? C.slate : C.grey,
                            w: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (onAir) ...[
              Container(
                height: 0.5,
                margin: const EdgeInsets.only(top: 7, bottom: 6),
                color: C.border.withValues(alpha: 0.7),
              ),
              ClickCursor(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OnAirPage()),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.podcasts_rounded, size: 14, color: accent),
                      const SizedBox(width: 7),
                      Text(
                        s.onAirTitle,
                        style: ts(
                          10.5,
                          c: on ? C.green : C.grey,
                          w: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          onAirStatus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(
                            11,
                            c: on ? C.ink : C.grey,
                            w: on ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: accent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _mapTypeGroup(String group, Color color, VoidCallback onClose) {
    final settings = context.read<MapSettingsRepository?>();
    final types = [
      for (final type in MapType.builtIn.where((type) => type.group == group))
        (type, localizedMapTypeLabel(context, type.name), null, _currentMapType == type),
      if (group == 'custom' && settings != null)
        for (final source in settings.customMaps)
          (
            source.mapType,
            source.name,
            source.cacheId,
            _currentMapType == source.mapType &&
                settings.customMap?.cacheId == source.cacheId,
          ),
    ];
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
                    : group == 'custom'
                    ? S.of(context).customMapTitle
                    : S.of(context).otherType,
                style: ts(10, c: color, w: FontWeight.w700),
              ),
            ],
          ),
        ),
        for (final (type, label, id, selected) in types)
          GestureDetector(
            onTap: () {
              if (id == null) {
                _vm.setMapType(type.name);
              } else {
                settings?.selectCustomMap(id);
              }
              onClose();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? C.blueBg : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 16,
                    color: selected ? C.blue : C.grey,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(
                        13,
                        c: selected ? C.blue : C.ink,
                        w: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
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

  Widget _stackButton() {
    final s = S.of(context);
    final active = _hiddenTypes.isNotEmpty || _st.mapOnlyOnAir;
    return Tooltip(
      message: s.mapTools,
      child: ClickCursor(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _toolsOpen = !_toolsOpen),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(4, 4),
                  child: Transform.rotate(
                    angle: 0.10,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: C.blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(2, 2),
                  child: Transform.rotate(
                    angle: 0.05,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: C.blue.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _toolsOpen ? C.blue : chipTint(C.white),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: elev2(),
                    border: Border.all(
                      color: _toolsOpen ? C.blue : (active ? C.blue : C.border),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) => RotationTransition(
                      turns: Tween(begin: 0.88, end: 1.0).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: Icon(
                      _toolsOpen ? Icons.close_rounded : Icons.layers_rounded,
                      key: ValueKey<bool>(_toolsOpen),
                      size: 20,
                      color: _toolsOpen
                          ? Colors.white
                          : (active ? C.blue : C.slate),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toolsPanel(double maxHeight) {
    final s = S.of(context);
    final st = _st;
    Widget item(
      IconData icon,
      String label,
      bool selected,
      Color accent,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: ClickCursor(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _toolsOpen = false);
              onTap();
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selected ? accent.withValues(alpha: 0.12) : C.bgSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? accent : C.border.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 17, color: selected ? accent : C.slate),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(
                        11,
                        c: selected ? accent : C.ink,
                        w: selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget row(Widget a, Widget b) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [a, const SizedBox(width: 6), b]),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(anim),
          alignment: Alignment.topRight,
          child: child,
        ),
      ),
      child: !_toolsOpen
          ? const SizedBox.shrink(key: ValueKey('tools-closed'))
          : ConstrainedBox(
              key: const ValueKey('tools-open'),
              constraints: BoxConstraints(maxWidth: 256, maxHeight: maxHeight),
              child: MaterialSurface(
                radius: 18,
                blurSigma: C.chipBlur,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: C.chipFill,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: elev2(),
                    border: Border.all(color: C.border),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.tune_rounded, size: 15, color: C.blue),
                            const SizedBox(width: 6),
                            Text(s.mapTools, style: ts(12, w: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        row(
                          item(
                            Icons.layers_rounded,
                            s.layerFilter,
                            _hiddenTypes.isNotEmpty || st.mapOnlyOnAir,
                            C.blue,
                            () => _showLayerMenu(context),
                          ),
                          item(
                            Icons.map_rounded,
                            s.mapTypeTitle,
                            false,
                            C.blue,
                            () => _showMapTypeMenu(),
                          ),
                        ),
                        row(
                          item(
                            _showTracks
                                ? Icons.route_rounded
                                : Icons.route_outlined,
                            s.track,
                            _showTracks,
                            C.green,
                            () => setState(() => _showTracks = !_showTracks),
                          ),
                          item(
                            Icons.group_rounded,
                            s.trackGroup,
                            false,
                            C.orange,
                            () => showTrackGroupPicker(context),
                          ),
                        ),
                        row(
                          item(
                            _heatEnabled
                                ? Icons.local_fire_department_rounded
                                : Icons.local_fire_department_outlined,
                            s.heatmap,
                            _heatEnabled,
                            C.orange,
                            () => setState(() => _heatEnabled = !_heatEnabled),
                          ),
                          item(
                            st.mapCenterCoord
                                ? Icons.center_focus_strong_rounded
                                : Icons.center_focus_weak_rounded,
                            s.mapCenterCoord,
                            st.mapCenterCoord,
                            C.blue,
                            () => setState(
                              () => _vm.setMapCenterCoord(!st.mapCenterCoord),
                            ),
                          ),
                        ),
                        row(
                          item(
                            Icons.navigation_rounded,
                            s.immersiveMap,
                            false,
                            C.blue,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ImmersiveMapPage(),
                              ),
                            ),
                          ),
                          item(
                            Icons.flag_rounded,
                            s.strategyMap,
                            false,
                            C.green,
                            _openStrategyMap,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _rightToolbar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [_stackButton(), const SizedBox(height: 8), _moveRail()],
    );
  }

  Widget _toolBtn({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
    Color? fg,
  }) {
    final btn = ClickCursor(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 19, color: fg ?? C.slate),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip, child: btn);
  }

  Widget _moveRail() {
    final s = S.of(context);
    return MaterialSurface(
      radius: 18,
      blurSigma: C.chipBlur,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(18),
          boxShadow: elev1(),
          border: Border.all(color: C.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _toolBtn(icon: Icons.add_rounded, onTap: () => _zoomStep(1)),
            _toolBtn(icon: Icons.remove_rounded, onTap: () => _zoomStep(-1)),
            Container(
              width: 20,
              height: 0.5,
              margin: const EdgeInsets.symmetric(vertical: 3),
              color: C.border,
            ),
            _toolBtn(
              icon: Icons.my_location_rounded,
              tooltip: s.locateMe,
              fg: C.blue,
              onTap: _locateMe,
            ),
            _toolBtn(
              icon: _followMode == 1
                  ? Icons.gps_fixed_rounded
                  : (_followMode == 2
                        ? Icons.explore_rounded
                        : Icons.gps_not_fixed_rounded),
              tooltip: _followMode == 0
                  ? s.lockMapCenter
                  : (_followMode == 1 ? s.headingUp : s.unlockMapCenter),
              fg: _followMe ? C.blue : C.slate,
              onTap: _cycleFollowMode,
            ),
          ],
        ),
      ),
    );
  }

  void _zoomStep(double delta) {
    if (_usePluginMap) {
      _pluginAction(delta > 0 ? 'zoomIn' : 'zoomOut');
      return;
    }
    final z = (_zoom + delta).clamp(3.0, 19.0);
    _animateTo(z, _panForCenter(z));
  }

  void _locateMe() {
    _vm.clearMapFocus();
    if (_selected != null) setState(() => _selected = null);
    if (_usePluginMap) {
      _pluginAction('myLoc');
      return;
    }
    if (_st.myHasFix) {
      _animateTo(15.0, _panFor(_st.myLat!, _st.myLng!, 15.0));
    } else {
      _animateTo(11.0, Offset.zero);
    }
  }

  void _cycleFollowMode() {
    final st = _st;
    final next = (_followMode + 1) % 3;
    if (next > 0) {
      _vm.clearMapFocus();
      if (_selected != null) setState(() => _selected = null);
    }
    if (next > 0 && st.myHasFix && st.myLat != null && st.myLng != null) {
      _setView(_zoom, _panFor(st.myLat!, st.myLng!, _zoom));
    }
    setState(() => _vm.setMapFollowMode(next));
  }

  int _mapActionSeq = 0;
  String _mapAction = '';

  void _pluginAction(String action) {
    setState(() {
      _mapAction = action;
      _mapActionSeq++;
    });
  }

  void _openPropagationConfig() {
    final ctrl = _propCtrl;
    if (ctrl == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black26,
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (_) => PropagationConfigSheet(controller: ctrl),
    );
  }

  ({double top, double right}) _mapOverlayAnchor({
    required double topWithinMap,
    required double rightWithinMap,
  }) {
    final box = context.findRenderObject();
    final screen = MediaQuery.of(context).size;
    if (box is RenderBox && box.hasSize) {
      final origin = box.localToGlobal(Offset.zero);
      return (
        top: origin.dy + widget.topInset + topWithinMap,
        right: screen.width - (origin.dx + box.size.width) + rightWithinMap,
      );
    }
    return (top: widget.topInset + topWithinMap, right: rightWithinMap);
  }

  void _showLayerMenu(BuildContext context) {
    final overlay = Overlay.of(context);
    final anchor = _mapOverlayAnchor(topWithinMap: 14, rightWithinMap: 56);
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
            right: anchor.right,
            top: anchor.top,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(ctx).size.height - anchor.top - 20,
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
    final groups = _vm.chatGroups;
    if (groups.isEmpty) {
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
        builder: (_) =>
            StrategyMapPage(groupCall: g.groupCall, groupName: g.name),
      ),
    );
    if (groups.length == 1) {
      open(groups.first);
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
                Text(
                  S.of(ctx).strategyPickGroup,
                  style: ts(16, w: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final g in groups)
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
    final seq = _st.strategyJumpSeq;
    if (seq == _lastStrategyJumpSeq) return;
    _lastStrategyJumpSeq = seq;
    final gc = _st.strategyJumpGroupCall;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openStrategyMapGroup(gc);
    });
  }

  void _openStrategyMapGroup(String groupCall) {
    final groups = _vm.chatGroups;
    if (groups.isEmpty) {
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
    for (final x in groups) {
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
        builder: (_) =>
            StrategyMapPage(groupCall: grp.groupCall, groupName: grp.name),
      ),
    );
  }

  void _showMapTypeMenu() {
    final overlay = Overlay.of(context);
    final anchor = _mapOverlayAnchor(topWithinMap: 58, rightWithinMap: 56);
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
            right: anchor.right,
            top: anchor.top,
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
                          _mapTypeGroup('custom', C.blue, () => entry.remove()),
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
                      _vm.clearMapHiddenTypes();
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
                _vm.setApplyFilterToMap(!_st.applyFilterToMap);
                setMenuState(() {});
                setState(() {});
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt_rounded,
                    size: 16,
                    color: _st.applyFilterToMap ? C.blue : C.greyLight,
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
                            c: _st.applyFilterToMap ? C.ink : C.grey,
                            w: FontWeight.w600,
                          ),
                        ),
                        if (_st.applyFilterToMap && !_st.stationFilter.isEmpty)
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
                      color: _st.applyFilterToMap
                          ? C.blue.withValues(alpha: 0.25)
                          : C.greyBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Align(
                      alignment: _st.applyFilterToMap
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: _st.applyFilterToMap ? C.blue : C.grey,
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
                _vm.setMapOnlyOnAir(!_st.mapOnlyOnAir);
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
                      color: _st.mapOnlyOnAir ? C.green : C.greyLight,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        S.of(context).mapOnlyOnAir,
                        style: ts(
                          12,
                          c: _st.mapOnlyOnAir ? C.ink : C.grey,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 22,
                      decoration: BoxDecoration(
                        color: _st.mapOnlyOnAir
                            ? C.green.withValues(alpha: 0.25)
                            : C.greyBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Align(
                        alignment: _st.mapOnlyOnAir
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: _st.mapOnlyOnAir ? C.green : C.grey,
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
                    _vm.toggleMapHiddenType(t.$1);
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
                              color: !_hiddenTypes.contains(t.$1)
                                  ? t.$4
                                  : C.grey,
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
            Divider(height: 14, color: C.border),
            Text(
              S.of(context).propSectionTitle,
              style: ts(11, w: FontWeight.w600, c: C.slate),
            ),
            const SizedBox(height: 6),
            if (_propCtrl != null)
              ListenableBuilder(
                listenable: _propCtrl!,
                builder: (_, _) {
                  final ctrl = _propCtrl!;
                  final cfg = ctrl.config;
                  Widget buildToggleRow({
                    required String label,
                    required bool enabled,
                    required Color accent,
                    required VoidCallback onToggle,
                    VoidCallback? onSettings,
                  }) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                onToggle();
                                setMenuState(() {});
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Text(
                                label,
                                style: ts(12, w: FontWeight.w600),
                              ),
                            ),
                          ),
                          if (onSettings != null && enabled)
                            GestureDetector(
                              onTap: () {
                                onClose();
                                onSettings();
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.tune_rounded,
                                  size: 16,
                                  color: C.blue,
                                ),
                              ),
                            ),
                          GestureDetector(
                            onTap: () {
                              onToggle();
                              setMenuState(() {});
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 38,
                              height: 22,
                              decoration: BoxDecoration(
                                color: enabled
                                    ? accent.withValues(alpha: 0.25)
                                    : C.greyBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Align(
                                alignment: enabled
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: enabled ? accent : C.grey,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      buildToggleRow(
                        label: S.of(context).propVhfLayer,
                        enabled: cfg.vhfEnabled,
                        accent: C.blue,
                        onToggle: () {
                          final nextOn = !cfg.vhfEnabled;
                          if (nextOn) _syncPropagationOrigin(_lastSize);
                          ctrl.updateConfig(cfg.copyWith(vhfEnabled: nextOn));
                        },
                        onSettings: _openPropagationConfig,
                      ),
                      buildToggleRow(
                        label: S.of(context).propHfLayer,
                        enabled: cfg.hfEnabled,
                        accent: C.orange,
                        onToggle: () {
                          final nextOn = !cfg.hfEnabled;
                          if (nextOn) _syncPropagationOrigin(_lastSize);
                          ctrl.updateConfig(cfg.copyWith(hfEnabled: nextOn));
                        },
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _beaconBar() {
    final vm = _vm;
    final st = vm.state;
    final b = vm.beacon;
    final on = st.beaconEnabled;
    final label = beaconBarText(context, b);
    final c = beaconBarColor(b);
    final detailed = st.beaconBarDetailed;
    const double lead = 26;
    final Widget leadChild = detailed
        ? AprsSymbolImage(
            st.beaconSymbolNow,
            '/',
            size: 19,
            halo: true,
          )
        : Icon(
            on ? Icons.send_rounded : Icons.notifications_off_rounded,
            size: 14,
            color: c,
          );
    return ClickCursor(
      child: GestureDetector(
        onTap: _showMyPanel,
        onLongPress: () => showStationIdentitySheet(context),
        child: MaterialSurface(
          radius: 14,
          blurSigma: C.chipBlur,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 3, 8, 4),
            decoration: BoxDecoration(
              color: C.chipFill,
              borderRadius: BorderRadius.circular(14),
              boxShadow: elev1(),
              border: Border.all(color: C.border.withValues(alpha: 0.7)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: lead,
                      height: lead,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: c.withValues(alpha: on ? 0.14 : 0.08),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: c.withValues(
                                    alpha: on ? 0.24 : 0.12,
                                  ),
                                ),
                              ),
                              child: Center(child: leadChild),
                            ),
                          ),
                          Positioned(
                            right: -1,
                            bottom: -1,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c,
                                border: Border.all(color: C.white, width: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(
                          detailed ? 12.5 : 12,
                          c: C.ink,
                          w: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      onLongPress: () {},
                      child: ReportActions(state: b),
                    ),
                  ],
                ),
                if (detailed)
                  ValueListenableBuilder<int>(
                    valueListenable: vm.tick,
                    builder: (_, _, _) {
                      final counting =
                          b.beaconPhase == BeaconPhase.counting ||
                              b.beaconPhase == BeaconPhase.coarseForced;
                      final interval = b.beaconIntervalNow;
                      final double? progress = counting && interval > 0
                          ? (1 - b.beaconSecondsLeft / interval)
                                .clamp(0.0, 1.0)
                                .toDouble()
                          : null;
                      return Padding(
                        padding: EdgeInsets.only(top: 2, left: lead + 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 10,
                              color: c.withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                _beaconCriteriaLine(vm, st),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ts(
                                  10,
                                  c: C.slate,
                                  h: 1.25,
                                  w: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (progress != null) ...[
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 22,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: SizedBox(
                                    height: 2,
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: ColoredBox(
                                            color: c.withValues(alpha: 0.14),
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: FractionallySizedBox(
                                              widthFactor: progress <= 0.02
                                                  ? 0.02
                                                  : progress,
                                              heightFactor: 1,
                                              child: ColoredBox(color: c),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                if (st.audioLevelVisible)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AudioLevelStrip(level: vm.links.audio.levelNotifier),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _beaconCriteriaLine(MapViewModel vm, MapState st) {
    final s = S.of(context);
    final b = vm.beacon;
    final parts = <String>[];

    if (st.locationMode == 'network') {
      parts.add(s.beaconBarTierNetwork);
    } else if (b.smartBeaconEnabled) {
      final tier = b.activeSmartTier;
      parts.add(
        tier == null
            ? s.beaconBarTierSmart
            : s.beaconBarTierSmartFrom('${tier.minSpeed}'),
      );
    } else {
      parts.add(s.beaconBarTierFixed);
    }

    switch (b.beaconPhase) {
      case BeaconPhase.counting:
      case BeaconPhase.coarseForced:
        parts.add(s.beaconBarTimeLeft('${b.beaconSecondsLeft}s'));
      case BeaconPhase.imminent:
        parts.add(s.beaconBarTimeLeft(s.beaconSoon));
      default:
        if (b.beaconPhase == BeaconPhase.garmin) {
          parts.add(s.beaconGarminSource);
        } else if (b.beaconPhase == BeaconPhase.spp) {
          parts.add(s.beaconSppSource);
        }
    }

    final needDist = b.beaconMinDistNow;
    if (needDist > 0) {
      parts.add(s.beaconBarDistLeft(_fmtDistM(b.beaconDistToGoM)));
    }

    final needTurn = b.beaconMinTurnNow;
    if (needTurn > 0) {
      final gateLeft = b.beaconTurnGateSecLeft;
      if ((st.mySpeed ?? 0) < beaconTurnGateSpeedKmh) {
        parts.add(s.beaconBarTurnLowSpeed('$beaconTurnGateSpeedKmh'));
      } else if (gateLeft > 0) {
        parts.add(s.beaconBarTurnWait('${gateLeft}s'));
      } else {
        parts.add(
          s.beaconBarTurnLeft(b.beaconTurnDeg.toStringAsFixed(0), '$needTurn'),
        );
      }
    }

    return parts.join(' · ');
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: C.chipFill,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: elev1(),
                ),
                child: Text(
                  fmtLatLng(lat, lng, _st.coordFmt),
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
    final myLat = _st.myLat;
    final myLng = _st.myLng;
    final hasFix = _st.myHasFix;
    String coord = S.of(context).mapDefaultCoord(_zoom.round());
    String grid = '';
    String datum = !_isGcjTile || _st.coordDatum != 'gcj'
        ? S.of(context).datumWgs
        : S.of(context).datumGcj;
    if (hoverPos != null && hoverPos.dx > 0 && _lastSize.width > 0) {
      final (lat, lng) = _pageToLatLng(hoverPos, _lastSize);
      coord = fmtLatLng(lat, lng, _st.coordFmt);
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

class _BeaconMarkPainter extends CustomPainter {
  final List<TrackPt> points;
  final Color color;
  final MapViewportController viewport;
  final MapType mapType;

  _BeaconMarkPainter({
    required this.points,
    required this.color,
    required this.viewport,
    required this.mapType,
  }) : super(repaint: viewport);

  @override
  void paint(Canvas canvas, Size size) {
    final t = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    final fill = Paint()..color = color;
    final edge = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const r = 4.0;
    for (final p in points) {
      final o = t.latLngToScreen(p.lat, p.lng);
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
      !identical(old.points, points) ||
      old.color != color ||
      old.viewport != viewport ||
      old.mapType != mapType;
}

class _TrackOverlayPainter extends CustomPainter {
  final List<TrackPt> points;
  final Color color;
  final MapViewportController viewport;
  final MapType mapType;

  _TrackOverlayPainter({
    required this.points,
    required this.color,
    required this.viewport,
    required this.mapType,
  }) : super(repaint: viewport);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final t = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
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
      final pos = t.latLngToScreen(p.lat, p.lng);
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
      final pos = t.latLngToScreen(points[i].lat, points[i].lng);
      canvas.drawCircle(pos, 2.2, dot);
    }
    final start = t.latLngToScreen(points.first.lat, points.first.lng);
    final end = t.latLngToScreen(points.last.lat, points.last.lng);
    canvas.drawCircle(start, 3, Paint()..color = C.greyLight);
    canvas.drawCircle(end, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrackOverlayPainter old) =>
      old.points != points ||
      old.color != color ||
      old.viewport != viewport ||
      old.mapType != mapType;
}

class _MyAccuracyPainter extends CustomPainter {
  final double lat, lng, accuracyM;
  final MapViewportController viewport;
  final MapType mapType;

  _MyAccuracyPainter({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.viewport,
    required this.mapType,
  }) : super(repaint: viewport);

  static final Path _unitDash = () {
    final p = Path();
    const segs = 48;
    const dashRatio = 0.55;
    final rect = Rect.fromCircle(center: Offset.zero, radius: 1);
    for (var i = 0; i < segs; i++) {
      p.arcTo(
        rect,
        i / segs * 2 * math.pi,
        2 * math.pi / segs * dashRatio,
        true,
      );
    }
    return p;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    final c = t.latLngToScreen(lat, lng);
    final p2 = t.latLngToScreen(lat + 0.001, lng);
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
      old.viewport != viewport ||
      old.mapType != mapType;
}

class _SatellitePainter extends CustomPainter {
  final Tle tle;
  final Listenable tick;
  final MapViewportController viewport;
  final MapType mapType;

  _SatellitePainter({
    required this.tle,
    required this.tick,
    required this.viewport,
    required this.mapType,
  }) : super(repaint: Listenable.merge([tick, viewport]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    final utc = DateTime.now().toUtc();

    final path = Path();
    var has = false;
    var prev = Offset.zero;
    for (var m = -45; m <= 45; m++) {
      final p = subPoint(tle, utc.add(Duration(minutes: m)));
      final o = t.latLngToScreen(p.lat, p.lng);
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
    final center = t.latLngToScreen(sub.lat, sub.lng);

    const earthR = 6378.137;
    final radDeg = math.acos(earthR / (earthR + sub.altKm)) * 180 / math.pi;
    final cosLat = math.cos(sub.lat * math.pi / 180).abs().clamp(0.15, 1.0);
    final dLat = radDeg.clamp(-80.0, 80.0);
    final dLng = (radDeg / cosLat).clamp(-60.0, 60.0);
    final vEdge = t.latLngToScreen((sub.lat + dLat).clamp(-89.0, 89.0), sub.lng);
    final hEdge = t.latLngToScreen(sub.lat, sub.lng + dLng);
    final dy = (vEdge - center).distance;
    final dx = (hEdge - center).distance;
    if (dx.isFinite && dy.isFinite && dx > 1 && dy > 1) {
      final rect = Rect.fromCenter(
        center: center,
        width: dx * 2,
        height: dy * 2,
      );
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
      old.tle != tle ||
      old.tick != tick ||
      old.viewport != viewport ||
      old.mapType != mapType;
}

class _HeatmapPainter extends CustomPainter {
  final StationHeatController ctrl;
  final MapViewportController viewport;
  final MapType mapType;

  _HeatmapPainter({
    required this.ctrl,
    required this.viewport,
    required this.mapType,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    paintDensityLayer(
      canvas,
      ctrl.image,
      ctrl.grid,
      ctrl.previousImage,
      ctrl.previousGrid,
      ctrl.transition.value,
      t.world0ToScreen,
    );
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter old) =>
      old.ctrl != ctrl ||
      old.viewport != viewport ||
      old.mapType != mapType;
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
