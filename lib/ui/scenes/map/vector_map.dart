import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;
import '../../theme/theme.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../model/station.dart';
import '../../../model/track_point.dart';
import '../../../utils/map_math.dart';
import '../../widgets/common_widgets.dart';
import '../../presentation/station_presentation.dart';
import 'station_density.dart';
import 'station_heat_controller.dart';
import 'station_marker_index.dart';
import 'vector_map_cache_web.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart'
    as map_cache;

const kVectorStyleLiberty = 'https://tiles.openfreemap.org/styles/liberty';
const kVectorStylePositron = 'https://tiles.openfreemap.org/styles/positron';

bool shouldShowVectorHeatmap({
  required bool heatEnabled,
  required double cameraZoom,
  required double heatZoom,
  required int stationCount,
}) => heatEnabled && cameraZoom <= heatZoom && stationCount >= 10;

String vectorStyleUrlFor(String mapType) {
  if (mapType == 'vector_positron') return kVectorStylePositron;
  return kVectorStyleLiberty;
}

class VectorMapView extends StatefulWidget {
  final List<Station> stations;
  final int stationsVersion;
  final String myCall;
  final bool myHasFix;
  final double? myLat, myLng;
  final double? myCourse;
  final List<TrackPt> myTrack;
  final String? selectedCall;
  final List<TrackPt> selectedTrack;
  final Color? selectedColor;
  final void Function(double lat, double lng)? onTap;
  final void Function(Station s)? onStationTap;
  final int focusSeq;
  final double? focusLat, focusLng;
  final int actionSeq;
  final String action;
  final bool showTracks;

  final bool follow;

  final bool heatEnabled;

  final double heatZoom;

  final int heatLevel;

  final List<StationPoint> Function(GeoRect bounds)? heatQuery;
  final Object? heatDataKey;
  final bool powerSave;

  final bool showStationLabels;
  final String styleUrl;
  const VectorMapView({
    super.key,
    required this.stations,
    this.stationsVersion = 0,
    required this.myCall,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myCourse,
    this.myTrack = const [],
    this.selectedCall,
    this.selectedTrack = const [],
    this.selectedColor,
    this.onTap,
    this.onStationTap,
    this.focusSeq = 0,
    this.focusLat,
    this.focusLng,
    this.actionSeq = 0,
    this.action = '',
    this.showTracks = true,
    this.follow = false,
    this.heatEnabled = true,
    this.heatZoom = 9.0,
    this.heatLevel = 1,
    this.heatQuery,
    this.heatDataKey,
    this.powerSave = false,
    this.showStationLabels = false,
    this.styleUrl = kVectorStyleLiberty,
  });

  @override
  State<VectorMapView> createState() => _VectorMapViewState();
}

class _VectorMapViewState extends State<VectorMapView>
    with SingleTickerProviderStateMixin {
  final MapController _map = MapController();
  late final StationHeatController _heatCtrl;
  double? _lastHeatZoom;
  LatLng? _lastHeatCenter;
  bool _heatCamInit = false;
  Style? _style;
  String? _styleError;
  int _lastFocusSeq = -1;
  int _lastActionSeq = -1;
  bool _initDone = false;
  LatLng? _pendingFocus;
  int _lastMarkersVersion = -1;
  double _lastMarkerZoom = -999;
  String? _lastSelectedCall;
  bool _lastShowStationLabels = false;
  List<Marker>? _markersCache;

  @override
  void didUpdateWidget(covariant VectorMapView old) {
    super.didUpdateWidget(old);
    if (widget.styleUrl != old.styleUrl) {
      _style = null;
      _styleError = null;
      _loadStyle(widget.styleUrl);
    }
    if (widget.focusSeq != old.focusSeq &&
        widget.focusLat != null &&
        widget.focusLng != null) {
      _focusOn(widget.focusLat!, widget.focusLng!);
    }
    if (widget.actionSeq != old.actionSeq) _handleAction();
    if (old.heatEnabled && !widget.heatEnabled) _heatCtrl.cancelPending();
    final myMoved = widget.myLat != old.myLat || widget.myLng != old.myLng;
    if (widget.follow &&
        (myMoved || !old.follow) &&
        _mapReady &&
        widget.myLat != null &&
        widget.myLng != null) {
      _map.move(
        LatLng(widget.myLat!, widget.myLng!),
        _map.camera.zoom,
      );
    }
  }

  void _handleAction() {
    _lastActionSeq = widget.actionSeq;
    if (!_mapReady) return;
    switch (widget.action) {
      case 'zoomIn':
      case 'zoomOut':
        final cur = _map.camera.zoom;
        final nz = (widget.action == 'zoomIn' ? cur + 1 : cur - 1)
            .clamp(3.0, 19.0);
        _map.move(_map.camera.center, nz);
        break;
      case 'myLoc':
        if (widget.myLat != null && widget.myLng != null) {
          _map.move(LatLng(widget.myLat!, widget.myLng!), _map.camera.zoom);
        }
        break;
    }
  }

  void _focusOn(double lat, double lng) {
    _lastFocusSeq = widget.focusSeq;
    _initDone = true;
    if (!_mapReady) {
      _pendingFocus = LatLng(lat, lng);
      return;
    }
    _map.move(LatLng(lat, lng), 14.0);
  }

  bool _mapReady = false;

  List<Polyline> get _trackPolylines {
    if (!widget.showTracks) return const [];
    final result = <Polyline>[];
    if (widget.myTrack.length > 1) {
      result.add(Polyline(
        points: widget.myTrack.map((p) => LatLng(p.lat, p.lng)).toList(),
        color: C.blue.withValues(alpha: 0.85),
        strokeWidth: 3.5,
      ));
    }
    final sel = widget.selectedTrack;
    final selColor = widget.selectedColor;
    if (sel.length > 1 && selColor != null) {
      result.add(Polyline(
        points: sel.map((p) => LatLng(p.lat, p.lng)).toList(),
        color: selColor.withValues(alpha: 0.85),
        strokeWidth: 3.5,
      ));
    }
    return result;
  }

  static final Map<String, Style> _cachedStyle = {};
  static final Set<String> _loading = {};
  static final Map<String, List<void Function(Style?, String?)>> _waiters = {};

  @override
  void initState() {
    super.initState();
    _heatCtrl = StationHeatController(
      vsync: this,
      powerSave: () => widget.powerSave || C.perfMode,
    );
    _loadStyle(widget.styleUrl);
  }

  Future<void> _loadStyle(String url) async {
    final cached = _cachedStyle[url];
    if (cached != null) {
      _style = cached;
      _styleError = null;
      if (mounted) setState(() {});
      return;
    }
    if (_styleError != null && !_loading.contains(url)) {
      return;
    }
    if (_loading.contains(url)) {
      final completer = Completer<void>();
      _waiters.putIfAbsent(url, () => []).add((style, err) {
        _style = style;
        _styleError = err;
        if (mounted) setState(() {});
        completer.complete();
      });
      await completer.future;
      return;
    }
    _loading.add(url);
    try {
      final style = await StyleReader(
        uri: url,
        logger: const vtr.Logger.noop(),
      ).read();
      _cachedStyle[url] = style;
      _style = style;
      _styleError = null;
      _notifyWaiters(url, style, null);
    } catch (e) {
      _styleError = '$e';
      _notifyWaiters(url, null, '$e');
    } finally {
      _loading.remove(url);
    }
    if (mounted) setState(() {});
  }

  void _notifyWaiters(String url, Style? style, String? err) {
    final waiters = _waiters.remove(url);
    if (waiters == null) return;
    for (final w in waiters) {
      w(style, err);
    }
  }

  @override
  void dispose() {
    _heatCtrl.dispose();
    _map.dispose();
    super.dispose();
  }

  List<StationPoint> _fallbackHeatQuery(GeoRect b) {
    final out = <StationPoint>[];
    final wrap = b.west > b.east;
    for (final s in widget.stations) {
      if (!s.lat.isFinite || !s.lng.isFinite) continue;
      if (s.lat == 0 && s.lng == 0) continue;
      if (s.lat < b.south || s.lat > b.north) continue;
      if (wrap
          ? (s.lng < b.west && s.lng > b.east)
          : (s.lng < b.west || s.lng > b.east)) {
        continue;
      }
      out.add(StationPoint(s.lat, s.lng));
    }
    return out;
  }

  void _heatEnsure(MapCamera cam, LatLngBounds bounds) {
    final zoom = cam.zoom;
    final center = cam.center;
    if (_heatCamInit) {
      final moved = _lastHeatZoom != zoom ||
          _lastHeatCenter?.latitude != center.latitude ||
          _lastHeatCenter?.longitude != center.longitude;
      if (moved) _heatCtrl.markViewChanged();
    }
    _heatCamInit = true;
    _lastHeatZoom = zoom;
    _lastHeatCenter = center;
    final westRaw = bounds.longitudeCenter - bounds.longitudeWidth / 2;
    final eastRaw = bounds.longitudeCenter + bounds.longitudeWidth / 2;
    final nw = MapProj.latLngToPx(bounds.north, westRaw, 0);
    final se = MapProj.latLngToPx(bounds.south, eastRaw, 0);
    final cellWorld = StationDensity.cellScreenPx / math.pow(2, zoom);
    final grid = StationDensity.specFor(
      left: nw.dx,
      top: nw.dy,
      right: se.dx,
      bottom: se.dy,
      cell: cellWorld,
    );
    final a = MapProj.pxToLatLng(
      Offset(grid.originX, grid.originY),
      0,
    );
    final b = MapProj.pxToLatLng(
      Offset(grid.originX + grid.worldWidth, grid.originY + grid.worldHeight),
      0,
    );
    double clampLat(double v) => v < -85 ? -85 : (v > 85 ? 85 : v);
    final north = clampLat(a.$1);
    final south = clampLat(b.$1);
    final r = wrapLongitudeRange(a.$2, b.$2);
    final dataKey = Object.hash(
      widget.heatDataKey ?? identityHashCode(widget.stations),
      widget.stationsVersion,
      'vector',
    );
    final req = HeatFrameRequest(
      dataKey: dataKey,
      level: widget.heatLevel,
      zoom: zoom,
      cellWorld: cellWorld,
      left: nw.dx,
      top: nw.dy,
      right: se.dx,
      bottom: se.dy,
      queryBounds: GeoRect(south: south, west: r.west, north: north, east: r.east),
      worldWidth: worldWidthAtZoom(0),
    );
    _heatCtrl.request(
      req,
      query: widget.heatQuery ?? _fallbackHeatQuery,
      project: (lat, lng) => MapProj.latLngToPx(lat, lng, 0),
      ptsTag: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final initLat = _pendingFocus?.latitude ?? widget.myLat ?? 39.9042;
    final initLng = _pendingFocus?.longitude ?? widget.myLng ?? 116.4074;
    final initZoom = _pendingFocus != null ? 14.0 : 11.0;
    return Stack(children: [
      Positioned.fill(
        child: style == null
            ? _loadingOrError()
            : FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: LatLng(initLat, initLng),
                  initialZoom: initZoom,
                  minZoom: 2,
                  maxZoom: 19,
                  backgroundColor: C.mapBg,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (tapPos, latLng) =>
                      widget.onTap?.call(latLng.latitude, latLng.longitude),
                  onMapReady: () {
                    _mapReady = true;
                    if (_pendingFocus != null) {
                      final f = _pendingFocus!;
                      _pendingFocus = null;
                      _map.move(f, 14.0);
                      _lastFocusSeq = widget.focusSeq;
                    } else if (widget.focusSeq != _lastFocusSeq &&
                        widget.focusLat != null &&
                        widget.focusLng != null) {
                      _lastFocusSeq = widget.focusSeq;
                      _map.move(
                          LatLng(widget.focusLat!, widget.focusLng!), 14.0);
                    }
                  },
                ),
                children: [
                  VectorTileLayer(
                    theme: style.theme,
                    sprites: style.sprites,
                    tileProviders: style.providers,
                    cacheFolder: map_cache.getApplicationSupportDirectory,
                  ),
                  if (_trackPolylines.isNotEmpty)
                    PolylineLayer(
                      polylines: _trackPolylines,
                    ),
                  Builder(
                    builder: (ctx) {
                      final cam = MapCamera.of(ctx);
                      final showHeat = shouldShowVectorHeatmap(
                        heatEnabled: widget.heatEnabled,
                        cameraZoom: cam.zoom,
                        heatZoom: widget.heatZoom,
                        stationCount: widget.stations.length,
                      );
                      if (!showHeat) {
                        _heatCtrl.cancelPending();
                        return const SizedBox.shrink();
                      }
                      final bounds = cam.visibleBounds;
                      if (bounds != null) _heatEnsure(cam, bounds);
                      return IgnorePointer(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _heatCtrl,
                            builder: (_, __) {
                              final ctrl = _heatCtrl;
                              if (ctrl.image == null || ctrl.grid == null) {
                                return const SizedBox.shrink();
                              }
                              return CustomPaint(
                                size: Size.infinite,
                                painter: _VectorHeatmapPainter(
                                  image: ctrl.image,
                                  grid: ctrl.grid,
                                  previousImage: ctrl.previousImage,
                                  previousGrid: ctrl.previousGrid,
                                  transition: ctrl.transition.value,
                                  camera: cam,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  MarkerLayer(markers: [_myMarker()]),
                  Builder(
                    builder: (ctx) {
                      final cam = MapCamera.of(ctx);
                      final showHeat = shouldShowVectorHeatmap(
                        heatEnabled: widget.heatEnabled,
                        cameraZoom: cam.zoom,
                        heatZoom: widget.heatZoom,
                        stationCount: widget.stations.length,
                      );
                      if (showHeat) return const SizedBox.shrink();
                      return MarkerLayer(
                        markers: _buildStationMarkers(cam),
                      );
                    },
                  ),
                ],
              ),
      ),
      if (style == null && _styleError != null)
        Positioned(
          left: 0,
          right: 0,
          top: 60,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: C.redBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.red.withValues(alpha: 0.3)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.error_outline_rounded, size: 16, color: C.red),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                      S.of(context).vectorMapLoadFailed('$_styleError'),
                      style: ts(11, c: C.red, w: FontWeight.w600)),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }

  Widget _loadingOrError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(strokeWidth: 2.5),
          SizedBox(height: 10),
          Text(S.of(context).loadingVectorMap,
              style: TextStyle(color: C.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Marker _myMarker() {
    final crs = widget.myCourse;
    final hasCourse = crs != null && crs >= 0;
    return Marker(
      point: LatLng(widget.myLat!, widget.myLng!),
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (hasCourse)
            HeadingCornerIndicator(
              course: crs,
              radius: 14,
              accent: C.blue,
            ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: C.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: softShadow(blur: 8, alpha: 0.3),
            ),
            child: Icon(
              hasCourse ? Icons.navigation_rounded : Icons.my_location_rounded,
              color: Colors.white,
              size: 14,
            ),
          ),
        ],
      ),
    );
  }

  LatLng? _lastMarkerCenter;

  Marker _stationMarker(Station s, {required bool labels}) {
    final selected = s.call == widget.selectedCall;
    return Marker(
      point: LatLng(s.lat, s.lng),
      width: 70,
      height: 52,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => widget.onStationTap?.call(s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Center(
                child: AprsSymbolImage(
                  s.symbol,
                  s.symbolTable,
                  size: selected ? 32 : 24,
                  grayscale: s.effectiveStatus == St.offline,
                ),
              ),
            ),
            if (labels)
              Container(
                margin: const EdgeInsets.only(top: -22),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: s.color.withValues(alpha: 0.4)),
                ),
                child: Text(
                  s.call,
                  style: ts(9,
                      c: s.color,
                      w: FontWeight.w700,
                      h: 1.0),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Marker> _buildStationMarkers(MapCamera cam) {
    final zoom = cam.zoom;
    final center = cam.center;
    final bounds = cam.visibleBounds;
    final latStep = bounds == null
        ? 0.0005
        : math.max(0.0002, (bounds.north - bounds.south) * 0.05);
    final lngStep = bounds == null
        ? 0.0005
        : math.max(0.0002, bounds.longitudeWidth * 0.05);
    final moved = _lastMarkerCenter == null ||
        (center.latitude - _lastMarkerCenter!.latitude).abs() > latStep ||
        (center.longitude - _lastMarkerCenter!.longitude).abs() > lngStep;
    if (widget.stationsVersion == _lastMarkersVersion &&
        (zoom - _lastMarkerZoom).abs() < 0.5 &&
        widget.selectedCall == _lastSelectedCall &&
        widget.showStationLabels == _lastShowStationLabels &&
        !moved &&
        _markersCache != null) {
      return _markersCache!;
    }
    _lastMarkerCenter = center;
    _lastMarkersVersion = widget.stationsVersion;
    _lastMarkerZoom = zoom;
    _lastSelectedCall = widget.selectedCall;
    _lastShowStationLabels = widget.showStationLabels;
    final vis = capVisibleStations(
      widget.stations
          .where((s) =>
              s.call != widget.myCall && s.lat != 0 && s.lng != 0)
          .where((s) => _inViewport(s, bounds)),
      selectedCall: widget.selectedCall,
      limit: 900,
    );
    final labels =
        widget.showStationLabels || vis.length <= 60 || zoom >= 13;
    final result = vis.map((s) => _stationMarker(s, labels: labels)).toList();
    _markersCache = result;
    return result;
  }

  bool _inViewport(Station s, LatLngBounds? b) {
    if (b == null) return true;
    final padLat = (b.north - b.south) * 0.2 + 0.002;
    final padLng = b.longitudeWidth * 0.2 + 0.002;
    if (s.lat < b.south - padLat || s.lat > b.north + padLat) return false;
    final raw = (s.lng - b.longitudeCenter) % 360;
    final dist = raw > 180 ? 360 - raw : raw;
    return dist <= b.longitudeWidth / 2 + padLng;
  }
}

class _VectorHeatmapPainter extends CustomPainter {
  final ui.Image? image;
  final DensityGridSpec? grid;
  final ui.Image? previousImage;
  final DensityGridSpec? previousGrid;
  final double transition;
  final MapCamera camera;

  const _VectorHeatmapPainter({
    required this.image,
    required this.grid,
    required this.previousImage,
    required this.previousGrid,
    required this.transition,
    required this.camera,
  });

  Offset _worldToScreen(double wx, double wy) {
    final ll = MapProj.pxToLatLng(Offset(wx, wy), 0);
    return camera.latLngToScreenOffset(LatLng(ll.$1, ll.$2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    paintDensityLayer(
      canvas,
      image,
      grid,
      previousImage,
      previousGrid,
      transition,
      _worldToScreen,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorHeatmapPainter old) =>
      !identical(old.image, image) ||
      old.grid != grid ||
      !identical(old.previousImage, previousImage) ||
      old.previousGrid != previousGrid ||
      old.transition != transition ||
      old.camera.zoom != camera.zoom ||
      old.camera.center != camera.center;
}
