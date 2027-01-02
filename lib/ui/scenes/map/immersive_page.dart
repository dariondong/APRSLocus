import 'dart:math' as math;
import '../../../domain/beacon/beacon_phase.dart';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_picker_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/station.dart';
import '../../../utils/geo.dart';
import '../../../model/aprs_symbol_meta.dart';
import '../../theme/symbol_images.dart';
import '../../theme/theme.dart';
import '../../widgets/guide.dart';
import 'tile_map.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/app_surface.dart';
import 'immersive_map_view_model.dart';

class ImmersiveMapPage extends StatelessWidget {
  final ImmersiveMapViewModel? viewModel;
  const ImmersiveMapPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<ImmersiveMapViewModel>.value(
        value: vm,
        child: const _ImmersiveMapView(),
      );
    }
    return ChangeNotifierProvider<ImmersiveMapViewModel>(
      create: (ctx) => ImmersiveMapViewModel(
        mapSettings: ctx.read<MapSettingsRepository>(),
        location: ctx.read<LocationRepository>(),
        locationPicker: ctx.read<LocationPickerRepository>(),
        beacon: ctx.read<BeaconRepository>(),
        identity: ctx.read<IdentityRepository>(),
        stats: ctx.read<StationStatsRepository>(),
        systemUi: ctx.read<SystemUiRepository>(),
      ),
      child: const _ImmersiveMapView(),
    );
  }
}

class _ImmersiveMapView extends StatefulWidget {
  const _ImmersiveMapView();

  @override
  State<_ImmersiveMapView> createState() => _ImmersiveMapViewState();
}

class _ImmersiveMapViewState extends State<_ImmersiveMapView>
    with SingleTickerProviderStateMixin {
  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  late final ImmersiveMapViewModel _vm;

  double _zoom = 10.0;

  Offset _manualPan = Offset.zero;
  bool _follow = true;

  Size _canvas = Size.zero;

  bool _headingUp = true;

  bool _showNearby = true;
  double _rot = 0;
  late final Ticker _ticker;

  ImmersiveMapState get _st => _vm.state;

  MapType get _mapType {
    for (final m in MapType.values) {
      if (m.name == _st.mapType) return m;
    }
    return MapType.gaode;
  }

  bool get _isGcj => isGcjMapType(_mapType);
  (double, double) get _base => _isGcj ? _gcjBase : (_baseLat, _baseLng);

  @override
  void initState() {
    super.initState();
    _vm = context.read<ImmersiveMapViewModel>();
    _ticker = createTicker(_onTick)..start();
    _vm.unlockLandscape();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _vm.restoreOrientation();
    super.dispose();
  }

  static double _nearest(double target, double ref) {
    var d = (target - ref) % (2 * math.pi);
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    return ref + d;
  }

  void _onTick(Duration _) {
    final st = _st;
    final moving = (st.mySpeed ?? 0) > 0.5;
    final course = st.myCourse;
    double target;
    if (_headingUp && st.myHasFix && course != null && course >= 0 && moving) {
      target = _nearest(-course * math.pi / 180, _rot);
    } else {
      target = _nearest(0, _rot);
    }
    final diff = target - _rot;
    if (diff.abs() < 0.0008) {
      if (_rot != target) setState(() => _rot = target);
      return;
    }
    setState(() => _rot += diff * 0.16);
  }

  (double, double) _tc(double lat, double lng) =>
      _isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  MapProjection get _proj => projectionFor(_mapType);

  Offset _panFor(double lat, double lng, double zoom) {
    final b = _base;
    final g = _tc(lat, lng);
    final c = _proj.latLngToPx(b.$1, b.$2, zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  Offset get _pan {
    final st = _st;
    if (_follow && st.myHasFix && st.myLat != null && st.myLng != null) {
      return _panFor(st.myLat!, st.myLng!, _zoom);
    }
    return _manualPan;
  }

  Offset _toScreen(double lat, double lng) {
    final t = _tc(lat, lng);
    final b = _base;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = _proj.latLngToPx(t.$1, t.$2, _zoom);
    final pan = _pan;
    return Offset(
      p.dx - c.dx + _canvas.width / 2 + pan.dx,
      p.dy - c.dy + _canvas.height / 2 + pan.dy,
    );
  }

  void _recenter() {
    setState(() {
      _follow = true;
      _manualPan = Offset.zero;
    });
  }

  static Offset _rotateDelta(Offset d, double a) {
    final c = math.cos(a), s = math.sin(a);
    return Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  }

  void _zoomBy(double dz) {
    final z = (_zoom + dz).clamp(3.0, 19.0);
    if (z == _zoom) return;
    setState(() {
      if (!_follow) {
        _manualPan = _manualPan * math.pow(2, z - _zoom).toDouble();
      }
      _zoom = z;
    });
  }

  Future<void> _pickMapType() async {
    final vm = _vm;
    final st = vm.state;
    final settings = context.read<MapSettingsRepository?>();
    final choices = [
      for (final type in MapType.builtIn)
        (type, type.label, null, st.mapType == type.name),
      if (settings != null)
        for (final source in settings.customMaps)
          (
            source.mapType,
            source.name,
            source.cacheId,
            st.mapType == source.mapType.name &&
                settings.customMap?.cacheId == source.cacheId,
          ),
    ];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(S.of(ctx).mapType, style: ts(16, w: FontWeight.w800)),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (type, label, id, active) in choices)
                      GestureDetector(
                        onTap: () {
                          if (id == null) {
                            vm.setMapType(type.name);
                          } else {
                            settings?.selectCustomMap(id);
                          }
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active ? C.blue : C.bgSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: active ? C.blue : C.border),
                          ),
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: ts(
                              12,
                              c: active ? Colors.white : C.slate,
                              w: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<ImmersiveMapViewModel>().state;
    return Scaffold(
      backgroundColor: C.black,
      body: LayoutBuilder(
        builder: (context, c) {
          final size = Size(c.maxWidth, c.maxHeight);
          return Stack(children: [
            _mapLayer(size),
            GuideSheetOnce(guideId: 'immersive'),
            _hud(size, st),
          ]);
        },
      ),
    );
  }

  Widget _mapLayer(Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return const Positioned.fill(child: SizedBox.shrink());
    }
    final diag =
        math.sqrt(size.width * size.width + size.height * size.height);
    _canvas = Size(diag, diag);
    final pan = _pan;
    return Positioned.fill(
      child: ClipRect(
        child: Transform.rotate(
          angle: _rot,
          child: OverflowBox(
            minWidth: diag,
            maxWidth: diag,
            minHeight: diag,
            maxHeight: diag,
            child: SizedBox(
              width: diag,
              height: diag,
              child: Stack(fit: StackFit.expand, children: [
                TileMapView(
                  centerLat: _base.$1,
                  centerLng: _base.$2,
                  zoom: _zoom,
                  pan: pan,
                  onPan: (d) => setState(() {
                    if (_follow) {
                      _manualPan = _pan;
                      _follow = false;
                    }
                    _manualPan = _manualPan + _rotateDelta(d, -_rot);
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
                  mapType: _mapType,
                ),
                IgnorePointer(
                  child: CustomPaint(
                    size: _canvas,
                    painter: _ImmersivePainter(
                      me: _meStation(),
                      others: _otherStations(),
                      toScreen: _toScreen,
                      counterRot: _rot,
                      onIconReady: _onIconReady,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _onIconReady() {
    if (!mounted) return;
    setState(() {});
  }

  Station? _meStation() {
    final st = _st;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) return null;
    return Station(
      call: st.myFullCall,
      symbol: st.beaconSymbolNow,
      lat: st.myLat!,
      lng: st.myLng!,
      alt: st.myAlt,
      speed: st.mySpeed,
      course: st.myCourse,
      lastHeard: DateTime.now(),
      status: St.moving,
    );
  }

  List<Station> _otherStations() {
    return _st.otherStations.take(400).toList();
  }

  List<(Station, double)> _nearby(ImmersiveMapState st) {
    final lat = st.myLat;
    final lng = st.myLng;
    if (lat == null || lng == null) return const [];
    final list = <(Station, double)>[];
    for (final s in st.otherStations) {
      list.add((s, haversine(lat, lng, s.lat, s.lng)));
    }
    list.sort((a, b) => a.$2.compareTo(b.$2));
    return list;
  }

  static String _km(double v) =>
      v < 1 ? '${v.toStringAsFixed(1)}km' : '${v.round()}km';


  Widget _hud(Size size, ImmersiveMapState st) {
    final pad = MediaQuery.of(context).padding;
    final s = S.of(context);
    const gap = 10.0;
    return Stack(children: [
      Positioned(
        left: gap + pad.left,
        top: gap + pad.top,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _roundBtn(Icons.arrow_back_rounded, () => Navigator.pop(context),
                tooltip: s.back),
            const SizedBox(height: 8),
            _chip(
              icon: st.myPositionReportable
                  ? Icons.gps_fixed_rounded
                  : Icons.gps_off_rounded,
              color: st.myPositionReportable ? C.green : C.yellow,
              value: st.myPositionReportable
                  ? localizedLocationStatus(context, st.locationStatus)
                  : s.unlocated,
              sub: st.myPositionReportable && st.myLat != null ? st.myGrid : null,
            ),
          ],
        ),
      ),

      Positioned(
        right: gap + pad.right,
        top: gap + pad.top,
        bottom: gap + pad.bottom,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(children: [
                _roundBtn(
                  _headingUp
                      ? Icons.explore_rounded
                      : Icons.navigation_outlined,
                  () => setState(() => _headingUp = !_headingUp),
                  tooltip: _headingUp ? s.headingUp : s.northUp,
                  active: _headingUp,
                ),
                const SizedBox(height: 8),
                _roundBtn(Icons.my_location_rounded, _recenter,
                    tooltip: s.followMe, active: _follow),
                const SizedBox(height: 8),
                _roundBtn(Icons.map_rounded, _pickMapType, tooltip: s.mapType),
                const SizedBox(height: 8),
                _roundBtn(Icons.format_list_bulleted_rounded,
                    () => setState(() => _showNearby = !_showNearby),
                    tooltip: s.nearbyStations, active: _showNearby),
                const SizedBox(height: 8),
                _roundBtn(Icons.add_rounded, () => _zoomBy(1)),
                const SizedBox(height: 8),
                _roundBtn(Icons.remove_rounded, () => _zoomBy(-1)),
              ]),
              const SizedBox(height: 16),
              _speedCard(st, s),
            ],
          ),
        ),
      ),

      if (_showNearby && size.height >= 380) _nearbyPanel(st, s, size, pad, gap),

      Positioned(
        left: gap + pad.left,
        bottom: gap + pad.bottom,
        child: _beaconCard(st, s, _vm.beacon),
      ),
    ]);
  }

  Widget _nearbyPanel(
      ImmersiveMapState st, AppLocalizations s, Size size, EdgeInsets pad, double gap) {
    final all = _nearby(st);
    if (all.isEmpty) return const SizedBox.shrink();
    final maxRows = size.height >= 700
        ? 7
        : size.height >= 520
            ? 5
            : 3;
    final shown = all.take(maxRows).toList();
    return Positioned(
      left: gap + pad.left,
      top: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 116,
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.46),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.near_me_rounded,
                      size: 11, color: Colors.white.withValues(alpha: 0.7)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(s.nearbyStations,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(9,
                            w: FontWeight.w700,
                            c: Colors.white.withValues(alpha: 0.75))),
                  ),
                  Text('${all.length}',
                      style: ts(9, c: Colors.white.withValues(alpha: 0.45))),
                ]),
                const SizedBox(height: 6),
                for (final e in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: e.$1.effectiveStatus == St.offline
                              ? C.slate.withValues(alpha: 0.5)
                              : C.blue.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(e.$1.call,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(10, w: FontWeight.w700, c: Colors.white)),
                      ),
                      Text(_km(e.$2),
                          style: ts(9,
                              c: Colors.white.withValues(alpha: 0.6))),
                    ]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _beaconCard(
      ImmersiveMapState st, AppLocalizations s, BeaconRepository beacon) {
    final on = st.beaconEnabled;
    final col = st.connected ? C.green : C.grey;
    final String? note = switch (st.beaconPhase) {
      BeaconPhase.rfDisabled => s.beaconRfBeaconOff,
      BeaconPhase.needConfirm => s.beaconNeedConfirm,
      BeaconPhase.coarseFix => s.beaconCoarseFix,
      BeaconPhase.coarseForced => s.beaconCoarseForcedNote,
      _ => null,
    };
    return _card(
      children: [
        Row(children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: col, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(st.connected ? s.connected : s.disconnected,
              style: ts(10, w: FontWeight.w700, c: Colors.white)),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic, children: [
          Text(
              note ?? st.nextBeaconIn,
              style: note != null
                  ? ts(13, w: FontWeight.w700, c: Colors.white)
                  : ts(26, w: FontWeight.w900, c: Colors.white, ls: -0.5)),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(s.beaconCountdown,
                style: ts(10, c: Colors.white.withValues(alpha: 0.7))),
          ),
        ]),
        const SizedBox(height: 2),
        Text('${s.beaconsSent} ${st.beaconsSent}${on ? '' : ' · ${s.beaconOff}'}',
            style: ts(9, c: Colors.white.withValues(alpha: 0.6))),
        const SizedBox(height: 8),
        ReportActions(state: beacon, onDark: true),
      ],
    );
  }

  Widget _speedCard(ImmersiveMapState st, AppLocalizations s) {
    final spd = st.mySpeed;
    final alt = st.myAlt;
    final crsRaw = st.myCourse;
    final crs = (crsRaw != null && crsRaw >= 0) ? crsRaw : null;
    return _card(
      alignEnd: true,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic, children: [
          Text(spd == null ? '--' : spd.toStringAsFixed(0),
              style: ts(30, w: FontWeight.w900, c: Colors.white, ls: -1)),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('km/h',
                style: ts(10, w: FontWeight.w700,
                    c: Colors.white.withValues(alpha: 0.75))),
          ),
        ]),
        const SizedBox(height: 3),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          if (crs != null) ...[
            Transform.rotate(
              angle: (_headingUp ? 0.0 : crs) * math.pi / 180,
              child: Icon(Icons.arrow_upward_rounded,
                  size: 13, color: Colors.white.withValues(alpha: 0.9)),
            ),
            const SizedBox(width: 4),
            Text('${crs.toStringAsFixed(0)}°',
                style: ts(11, w: FontWeight.w700, c: Colors.white)),
            const SizedBox(width: 10),
          ],
          Text(alt == null ? '--' : '${alt.toStringAsFixed(0)} m',
              style: ts(11, c: Colors.white.withValues(alpha: 0.8))),
        ]),
        const SizedBox(height: 3),
        Text(
            st.myHasFix && st.myLat != null && st.myLng != null
                ? fmtLatLng(st.myLat!, st.myLng!, st.coordFmt)
                : '--',
            style: ts(9, c: Colors.white.withValues(alpha: 0.55))),
      ],
    );
  }


  Widget _card({required List<Widget> children, bool alignEnd = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      constraints: const BoxConstraints(minWidth: 116),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _chip({
    required IconData icon,
    required Color color,
    required String value,
    String? sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 6),
        Text(value,
            style: ts(10, w: FontWeight.w700, c: Colors.white)),
        if (sub != null) ...[
          const SizedBox(width: 6),
          Text(sub,
              style: ts(10, c: Colors.white.withValues(alpha: 0.6))),
        ],
      ]),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap,
      {String? tooltip, bool active = false}) {
    final btn = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? C.blue.withValues(alpha: 0.92)
              : Colors.black.withValues(alpha: 0.52),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Icon(icon,
            size: 20, color: active ? Colors.white : Colors.white.withValues(alpha: 0.92)),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip, child: btn);
  }
}

class _ImmersivePainter extends CustomPainter {
  final Station? me;
  final List<Station> others;
  final Offset Function(double lat, double lng) toScreen;

  final double counterRot;
  final VoidCallback onIconReady;

  _ImmersivePainter({
    required this.me,
    required this.others,
    required this.toScreen,
    this.counterRot = 0,
    required this.onIconReady,
  });

  static const List<double> _gray = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 0.62, 0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in others) {
      final o = toScreen(s.lat, s.lng);
      if (o.dx < -24 ||
          o.dx > size.width + 24 ||
          o.dy < -24 ||
          o.dy > size.height + 24) {
        continue;
      }
      final offline = s.effectiveStatus == St.offline;
      _plate(canvas, o, offline ? 9.5 : 10.5, dark: offline);
      if (!_symbol(canvas, o, s, offline ? 15 : 17, gray: offline)) {
        canvas.drawCircle(
            o, offline ? 3.0 : 3.6, Paint()..color = const Color(0xFF29B6F6));
      }
    }

    final m = me;
    if (m == null) return;
    final c = toScreen(m.lat, m.lng);

    if (m.track.length > 1) {
      final path = Path();
      var first = true;
      for (final p in m.track) {
        final o = toScreen(p.lat, p.lng);
        if (first) {
          path.moveTo(o.dx, o.dy);
          first = false;
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = C.blue.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(c, 23, Paint()..color = C.blue.withValues(alpha: 0.16));
    _plate(canvas, c, 15.5, accent: C.blue, width: 2);
    if (!_symbol(canvas, c, m, 22)) {
      canvas.drawCircle(c, 5, Paint()..color = C.blue);
    }

    final crs = m.course;
    if (crs != null && crs >= 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(crs * math.pi / 180);
      final tip = Path()
        ..moveTo(0, -24)
        ..lineTo(6, -16)
        ..lineTo(-6, -16)
        ..close();
      canvas.drawPath(tip, Paint()..color = C.blue);
      canvas.drawPath(
        tip,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
  }

  void _plate(Canvas canvas, Offset c, double r,
      {bool dark = false, Color? accent, double width = 1.2}) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = dark
            ? const Color(0xE6FFFFFF)
            : Colors.white.withValues(alpha: 0.90),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = accent ?? const Color(0x66101418)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  bool _symbol(Canvas canvas, Offset c, Station s, double size,
      {bool gray = false}) {
    final table = s.symbolTable.isEmpty ? '/' : s.symbolTable;
    final base = AprsSym.baseSlot(table, s.symbol);
    if (base < 0) return false;
    final atlas = AprsSymbolImages.atlas(onReady: onIconReady);
    if (atlas == null) return false;
    final overlay = AprsSym.overlaySlot(table);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (counterRot != 0) canvas.rotate(-counterRot);
    final dst = Rect.fromCenter(
        center: Offset.zero, width: size, height: size);
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter =
          gray ? const ColorFilter.matrix(_gray) : null;
    AprsSymbolImages.draw(
      canvas,
      atlas,
      base,
      overlay,
      dst,
      paint,
    );
    canvas.restore();
    return true;
  }

  @override
  bool shouldRepaint(covariant _ImmersivePainter old) => true;
}
