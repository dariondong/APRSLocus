import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_picker_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/strategy_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../../utils/map_math.dart';
import '../../widgets/app_surface.dart';
import '../../../model/station.dart';
import '../../../model/strategy_map.dart';
import 'station_detail.dart';

import '../../theme/theme.dart';
import 'tile_map.dart';
import '../../widgets/common_widgets.dart';
import '../../../domain/messaging/strategy_codec.dart';
import '../../presentation/strategy_presentation.dart';
import 'strategy_map_view_model.dart';

class StrategyMapPage extends StatelessWidget {
  final StrategyMapViewModel? viewModel;
  final String groupCall;
  final String groupName;

  const StrategyMapPage({
    super.key,
    this.viewModel,
    required this.groupCall,
    required this.groupName,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StrategyMapViewModel>.value(
        value: vm,
        child: _StrategyMapView(groupName: groupName),
      );
    }
    return ChangeNotifierProvider<StrategyMapViewModel>(
      create: (ctx) => StrategyMapViewModel(
        strategy: ctx.read<StrategyRepository>(),
        map: ctx.read<LocationPickerRepository>(),
        identity: ctx.read<IdentityRepository>(),
        location: ctx.read<LocationRepository>(),
        stationDetail: ctx.read<StationDetailRepository>(),
        groups: ctx.read<TrackGroupRepository>(),
        intent: ctx.read<UiIntentRepository>(),
        groupCall: groupCall,
      ),
      child: _StrategyMapView(groupName: groupName),
    );
  }
}

class _StrategyMapView extends StatefulWidget {
  final String groupName;
  const _StrategyMapView({required this.groupName});

  @override
  State<_StrategyMapView> createState() => _StrategyMapViewState();
}

enum _Tool { pan, point, line, circle, rally }

class _StrategyMapViewState extends State<_StrategyMapView>
    with SingleTickerProviderStateMixin {
  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  late final StrategyMapViewModel _vm;
  StrategyMapState get _st => _vm.state;

  double _zoom = 12.0;
  Offset _pan = Offset.zero;
  Size _size = Size.zero;

  _Tool _tool = _Tool.pan;
  final List<(double, double)> _draft = [];
  StrategyItem? _selected;

  List<Station> _teammatesNow() => _st.teammates;

  (double, double, double?)? _selfNow() {
    final st = _st;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) return null;
    return (st.myLat!, st.myLng!, st.myCourse);
  }

  late final AnimationController _anim;
  double _fromZoom = 12, _toZoom = 12;
  Offset _fromPan = Offset.zero, _toPan = Offset.zero;

  MapType get _mapType {
    var t = mapTypeByName(_st.mapType);
    if (t == MapType.vector || t == MapType.vector_positron) {
      t = MapType.gaode_sat;
    }
    return t;
  }

  bool get _isGcj => isGcjMapType(_mapType);
  (double, double) get _base => _isGcj ? _gcjBase : (_baseLat, _baseLng);
  MapProjection get _proj => projectionFor(_mapType);

  (double, double) _tc(double lat, double lng) =>
      _isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  Offset _toScreen(double lat, double lng) {
    final t = _tc(lat, lng);
    final b = _base;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = _proj.latLngToPx(t.$1, t.$2, _zoom);
    return Offset(
      p.dx - c.dx + _size.width / 2 + _pan.dx,
      p.dy - c.dy + _size.height / 2 + _pan.dy,
    );
  }

  (double, double) _screenToLatLng(Offset s) {
    final b = _base;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = Offset(
      s.dx + c.dx - _size.width / 2 - _pan.dx,
      s.dy + c.dy - _size.height / 2 - _pan.dy,
    );
    final g = _proj.pxToLatLng(p, _zoom);
    if (_isGcj && _st.coordDatum != 'gcj') {
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  Offset _panFor(double lat, double lng, double zoom) {
    final b = _base;
    final g = _tc(lat, lng);
    final c = _proj.latLngToPx(b.$1, b.$2, zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  @override
  void initState() {
    super.initState();
    _vm = context.read<StrategyMapViewModel>();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(_onAnim);
    _fromZoom = _toZoom = _zoom;
    final st = _vm.state;
    if (st.myHasFix && st.myLat != null && st.myLng != null) {
      _pan = _panFor(st.myLat!, st.myLng!, _zoom);
    } else {
      _pan = Offset.zero;
    }
    _vm.requestSnapshot();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _onAnim() {
    setState(() {
      _zoom = _fromZoom + (_toZoom - _fromZoom) * _anim.value;
      _pan = Offset.lerp(_fromPan, _toPan, _anim.value)!;
    });
  }

  void _navigateTo(double lat, double lng, {double? zoom}) {
    final z = zoom ?? math.max(_zoom, 14.0);
    _fromZoom = _zoom;
    _fromPan = _pan;
    _toZoom = z;
    _toPan = _panFor(lat, lng, z);
    _anim.forward(from: 0);
  }

  void _openInTrackMap(StrategyItem it) {
    _vm.focusOnMap(
      Station(
        call: it.label.isEmpty ? it.id : it.label,
        symbol: _navSymbol(it.kind),
        lat: it.lat,
        lng: it.lng,
        lastHeard: DateTime.now(),
        status: St.moving,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _navigateExternal(StrategyItem it) async {
    final (gLat, gLng) = Gcj.wgsToGcj(it.lat, it.lng);
    final name = Uri.encodeComponent(
      it.label.isEmpty ? _kindName(context, it.kind) : it.label,
    );

    Future<bool> tryLaunch(Uri uri,
        {LaunchMode mode = LaunchMode.externalApplication}) async {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: mode);
          return true;
        }
        await launchUrl(uri, mode: mode);
        return true;
      } catch (_) {
        return false;
      }
    }

    if (await tryLaunch(Uri.parse(
      'androidamap://navi?sourceApplication=aprslocus'
      '&lat=${gLat.toStringAsFixed(6)}'
      '&lon=${gLng.toStringAsFixed(6)}'
      '&poiname=$name&style=2&dev=0',
    ))) {
      return;
    }
    if (await tryLaunch(Uri.parse(
      'amapuri://route/plan/?dname=$name'
      '&dlat=${gLat.toStringAsFixed(6)}'
      '&dlon=${gLng.toStringAsFixed(6)}&dev=0&t=0',
    ))) {
      return;
    }
    if (await tryLaunch(Uri.parse(
      'geo:${it.lat},${it.lng}?q=${it.lat},${it.lng}($name)',
    ))) {
      return;
    }
    if (await tryLaunch(Uri.parse(
      'https://www.openstreetmap.org/?mlat=${it.lat}&mlon=${it.lng}'
      '#map=16/${it.lat}/${it.lng}',
    ))) {
      return;
    }
    if (mounted) _toast(S.of(context).navigationUnavailable);
  }


  void _onMapTap(Offset local) {
    final (lat, lng) = _screenToLatLng(local);
    switch (_tool) {
      case _Tool.pan:
        final who = _hitTeammate(local);
        if (who != null) {
          _openStation(who);
          return;
        }
        final hit = _hitTest(local);
        setState(() => _selected = hit);
        if (hit != null) {
          _navigateTo(hit.lat, hit.lng, zoom: _zoom);
          _showItemSheet(hit);
        }
        return;
      case _Tool.point:
        _addPoint(lat, lng, StrategyKind.point);
        return;
      case _Tool.rally:
        _addPoint(lat, lng, StrategyKind.rally);
        return;
      case _Tool.circle:
        _askCircle(lat, lng);
        return;
      case _Tool.line:
        setState(() => _draft.add((lat, lng)));
        return;
    }
  }

  StrategyItem? _hitTest(Offset local) {
    StrategyItem? best;
    var bestD = 26.0;
    for (final it in _st.items) {
      final pts = it.kind == StrategyKind.line && it.path.isNotEmpty
          ? it.path
          : [(it.lat, it.lng)];
      for (final p in pts) {
        final d = (_toScreen(p.$1, p.$2) - local).distance;
        if (d < bestD) {
          bestD = d;
          best = it;
        }
      }
    }
    return best;
  }

  Station? _hitTeammate(Offset local) {
    final me = _selfNow();
    if (me != null) {
      if ((_toScreen(me.$1, me.$2) - local).distance <= 26) {
        return _vm.myStation;
      }
    }
    Station? best;
    var bestD = 26.0;
    for (final s in _teammatesNow()) {
      final d = (_toScreen(s.lat, s.lng) - local).distance;
      if (d < bestD) {
        bestD = d;
        best = s;
      }
    }
    return best;
  }

  void _openStation(Station s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StationDetail(station: s),
    );
  }

  void _addPoint(double lat, double lng, StrategyKind kind) {
    _promptLabel(
      title: kind == StrategyKind.rally
          ? S.of(context).strategyAddRally
          : S.of(context).strategyAddPoint,
      initial: '',
      onOk: (label, _) {
        final ok = _vm.putStrategy(
          kind,
          lat: lat,
          lng: lng,
          label: label,
        );
        _toast(ok
            ? S.of(context).strategyShared
            : S.of(context).strategySendFailed);
      },
    );
  }

  void _askCircle(double lat, double lng) {
    final ctrl = TextEditingController(text: '800');
    final nameCtrl = TextEditingController();
    var ci = -1;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(S.of(ctx).strategyAddCircle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: S.of(ctx).strategyRadius,
                  hintText: S.of(ctx).strategyRadiusHint,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: S.of(ctx).strategyLabel,
                  hintText: S.of(ctx).strategyLabelHint,
                ),
              ),
              const SizedBox(height: 10),
              Text(S.of(ctx).strategyColor, style: ts(12, w: FontWeight.w600)),
              const SizedBox(height: 6),
              _pickColor(ci, (v) => setDialogState(() => ci = v)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel),
            ),
            FilledButton(
              onPressed: () {
                final r = int.tryParse(ctrl.text.trim()) ?? 800;
                Navigator.pop(ctx);
                final ok = _vm.putStrategy(
                  StrategyKind.circle,
                  lat: lat,
                  lng: lng,
                  radiusM: r.clamp(20, StrategyProto.maxRadiusM),
                  label: nameCtrl.text.trim(),
                  colorIndex: ci,
                );
                _toast(ok
                    ? S.of(context).strategyShared
                    : S.of(context).strategySendFailed);
              },
              child: Text(S.of(ctx).ok),
            ),
          ],
        ),
      ),
    );
  }

  void _promptLabel({
    required String title,
    required String initial,
    required void Function(String label, int colorIndex) onOk,
    bool showColor = false,
    int initialColor = -1,
  }) {
    final ctrl = TextEditingController(text: initial);
    var ci = initialColor;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                maxLength: StrategyProto.maxLabelLen,
                decoration: InputDecoration(hintText: S.of(ctx).strategyLabelHint),
              ),
              if (showColor) ...[
                const SizedBox(height: 4),
                Text(S.of(ctx).strategyColor, style: ts(12, w: FontWeight.w600)),
                const SizedBox(height: 6),
                _pickColor(ci, (v) => setDialogState(() => ci = v)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel),
            ),
            FilledButton(
              onPressed: () {
                final v = ctrl.text.trim();
                Navigator.pop(ctx);
                onOk(v, ci);
              },
              child: Text(S.of(ctx).ok),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickColor(int value, ValueChanged<int> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (var i = -1; i < strategyPalette.length; i++)
          GestureDetector(
            onTap: () => onPick(i),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: i < 0 ? C.greyLight : strategyColorAt(i),
                shape: BoxShape.circle,
                border: Border.all(
                  color: value == i ? C.black : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: i < 0
                  ? Icon(Icons.auto_awesome_rounded, size: 14, color: Colors.white)
                  : (value == i
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : null),
            ),
          ),
      ],
    );
  }

  void _finishLine() {
    if (_draft.length < 2) {
      _toast(S.of(context).strategyNeedTwoPoints);
      return;
    }
    _promptLabel(
      title: S.of(context).strategyAddLine,
      initial: '',
      showColor: true,
      onOk: (label, colorIndex) {
        final ok = _vm.putStrategy(
          StrategyKind.line,
          lat: _draft.first.$1,
          lng: _draft.first.$2,
          path: List.of(_draft),
          label: label,
          colorIndex: colorIndex,
        );
        if (ok) {
          setState(() {
            _draft.clear();
            _tool = _Tool.pan;
          });
          _toast(S.of(context).strategyShared);
        } else {
          _toast(S.of(context).strategySendFailed);
        }
      },
    );
  }

  void _showItemSheet(StrategyItem it) {
    final vm = _vm;
    final myCall = vm.state.myCall;
    final coordFmt = vm.state.coordFmt;
    final mine = it.owner == myCall.toUpperCase();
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
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_iconOf(it.kind), color: _itemColorOf(it), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            it.label.isEmpty
                                ? _kindName(ctx, it.kind)
                                : it.label,
                            style: ts(16, w: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${S.of(ctx).strategyItemOf(it.owner)} · '
                            '${fmtLatLng(it.lat, it.lng, coordFmt)}',
                            style: ts(11, c: C.slate),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _actionBtn(
                        ctx,
                        Icons.navigation_rounded,
                        S.of(ctx).strategyNavigate,
                        C.blue,
                        () {
                          Navigator.pop(ctx);
                          _navigateExternal(it);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _actionBtn(
                        ctx,
                        Icons.map_rounded,
                        S.of(ctx).openInMap,
                        C.green,
                        () {
                          Navigator.pop(ctx);
                          _openInTrackMap(it);
                        },
                      ),
                    ),
                  ],
                ),
                if (mine) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _actionBtn(
                          ctx,
                          Icons.edit_rounded,
                          S.of(ctx).strategyEditInfo,
                          C.orange,
                          () {
                            Navigator.pop(ctx);
                            _editItem(it);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _actionBtn(
                          ctx,
                          Icons.delete_rounded,
                          S.of(ctx).strategyDeleteItem,
                          C.red,
                          () {
                            Navigator.pop(ctx);
                            vm.deleteStrategy(it.id);
                            setState(() => _selected = null);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editItem(StrategyItem it) {
    final vm = _vm;
    final nameCtrl = TextEditingController(text: it.label);
    final rCtrl = TextEditingController(
      text: it.kind == StrategyKind.circle ? '${it.radiusM}' : '',
    );
    final isLine = it.kind == StrategyKind.line;
    final isCircle = it.kind == StrategyKind.circle;
    var ci = it.colorIndex;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(S.of(ctx).strategyEditInfo),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                maxLength: StrategyProto.maxLabelLen,
                decoration: InputDecoration(
                  labelText: S.of(ctx).strategyLabel,
                  hintText: S.of(ctx).strategyLabelHint,
                ),
              ),
              if (isCircle)
                TextField(
                  controller: rCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: S.of(ctx).strategyRadius,
                    hintText: S.of(ctx).strategyRadiusHint,
                  ),
                ),
              if (isLine || isCircle) ...[
                const SizedBox(height: 8),
                Text(S.of(ctx).strategyColor, style: ts(12, w: FontWeight.w600)),
                const SizedBox(height: 6),
                _pickColor(ci, (v) => setDialogState(() => ci = v)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel),
            ),
            FilledButton(
              onPressed: () {
                final r = int.tryParse(rCtrl.text.trim()) ?? it.radiusM;
                Navigator.pop(ctx);
                final ok = vm.putStrategy(
                  it.kind,
                  lat: it.lat,
                  lng: it.lng,
                  id: it.id,
                  radiusM: isCircle
                      ? r.clamp(20, StrategyProto.maxRadiusM)
                      : 0,
                  path: it.path,
                  label: nameCtrl.text.trim(),
                  colorIndex: ci,
                );
                _toast(ok
                    ? S.of(context).strategyShared
                    : S.of(context).strategySendFailed);
              },
              child: Text(S.of(ctx).ok),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmClear() {
    final vm = _vm;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(S.of(ctx).strategyClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(ctx).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () {
              Navigator.pop(ctx);
              vm.clearStrategy();
              setState(() => _selected = null);
            },
            child: Text(S.of(ctx).strategyClearAll),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  String _navSymbol(StrategyKind k) => switch (k) {
    StrategyKind.point => '>',
    StrategyKind.rally => 'f',
    StrategyKind.circle => 'A',
    StrategyKind.line => '>',
  };

  IconData _iconOf(StrategyKind k) => switch (k) {
    StrategyKind.point => Icons.place_rounded,
    StrategyKind.line => Icons.timeline_rounded,
    StrategyKind.circle => Icons.circle_outlined,
    StrategyKind.rally => Icons.flag_rounded,
  };

  Color _colorOf(StrategyKind k) => switch (k) {
    StrategyKind.point => C.blue,
    StrategyKind.line => C.orange,
    StrategyKind.circle => C.red,
    StrategyKind.rally => C.green,
  };

  Color _itemColorOf(StrategyItem it) =>
      it.colorIndex < 0 ? _colorOf(it.kind) : it.color;

  String _kindName(BuildContext ctx, StrategyKind k) => switch (k) {
    StrategyKind.point => S.of(ctx).strategyAddPoint,
    StrategyKind.line => S.of(ctx).strategyAddLine,
    StrategyKind.circle => S.of(ctx).strategyAddCircle,
    StrategyKind.rally => S.of(ctx).strategyAddRally,
  };

  Widget _actionBtn(
    BuildContext ctx,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 5),
            Text(label,
                style: ts(11, c: color, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final st = context.watch<StrategyMapViewModel>().state;
    return Scaffold(
      backgroundColor: C.black,
      body: LayoutBuilder(
        builder: (context, c) {
          final size = Size(c.maxWidth, c.maxHeight);
          _size = size;
          return Stack(
            children: [
              _mapLayer(size, st),
              _topBar(st),
              _locateBtn(),
              _hintBar(st),
              _toolbar(),
            ],
          );
        },
      ),
    );
  }

  Widget _mapLayer(Size size, StrategyMapState st) {
    if (size.width <= 0 || size.height <= 0) {
      return const Positioned.fill(child: SizedBox.shrink());
    }
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          TileMapView(
            centerLat: _base.$1,
            centerLng: _base.$2,
            zoom: _zoom,
            pan: _pan,
            onPan: (d) => setState(() {
              _anim.stop();
              _pan += d;
            }),
            onViewChanged: (z, p) => setState(() {
              _anim.stop();
              _zoom = z;
              _pan = p;
            }),
            onZoomRequest: (z, p) => setState(() {
              _anim.stop();
              _zoom = z;
              _pan = p;
            }),
            onTap: _onMapTap,
            mapType: _mapType,
            cacheEnabled: st.tileCacheOn,
            offlineOnly: st.offlineOnly,
          ),
          IgnorePointer(
            child: CustomPaint(
              size: size,
              painter: _StrategyPainter(
                items: st.items,
                draft: _draft,
                selected: _selected,
                teammates: _teammatesNow(),
                self: _selfNow(),
                selfCall: st.myCall,
                selfLabel: S.of(context).meLabel,
                sat: isSatelliteMapType(_mapType),
                toScreen: _toScreen,
                pixelsPerDegree: _pixelsPerDegree(),
                colors: _StrategyColors(
                  point: C.blue,
                  line: C.orange,
                  circle: C.red,
                  rally: C.green,
                  label: C.white,
                  labelBg: C.black.withValues(alpha: 0.62),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _pixelsPerDegree() {
    final a = _toScreen(0, 0);
    final b = _toScreen(1, 0);
    final d = (b - a).distance;
    return d <= 0 ? 1 : d;
  }

  Widget _topBar(StrategyMapState st) {
    return Positioned(
      top: 8 + MediaQuery.of(context).padding.top,
      left: 12,
      right: 12,
      child: Row(
        children: [
          _roundBtn(Icons.arrow_back_rounded, () => Navigator.pop(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: C.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).strategyMap,
                    style: ts(14, c: Colors.white, w: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.groupName,
                    style: ts(10, c: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          _roundBtn(Icons.sync_rounded, () => _vm.requestSnapshot()),
          const SizedBox(width: 8),
          _roundBtn(
            Icons.replay_rounded,
            _onRetry,
            color: st.ackPending > 0 ? C.orange : Colors.white,
          ),
          const SizedBox(width: 8),
          _roundBtn(
            Icons.delete_sweep_rounded,
            _confirmClear,
            color: C.red,
          ),
        ],
      ),
    );
  }

  void _onRetry() {
    final pending = _vm.state.ackPending;
    final n = pending == 0
        ? _vm.retryStrategy(all: true)
        : _vm.retryStrategy();
    if (n == 0) {
      _toast(S.of(context).strategyRetryNone);
    } else {
      _toast(pending == 0
          ? S.of(context).strategyRetryAll
          : S.of(context).strategyRetry);
    }
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: C.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(icon, size: 20, color: color ?? Colors.white),
      ),
    );
  }

  Widget _locateBtn() {
    final hasFix = _selfNow() != null;
    return Positioned(
      right: 12,
      top: 8 + MediaQuery.of(context).padding.top + 48,
      child: GestureDetector(
        onTap: _locateMe,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: C.black.withValues(alpha: 0.72),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Icon(
            Icons.my_location_rounded,
            size: 22,
            color: hasFix ? C.cyan : Colors.white70,
          ),
        ),
      ),
    );
  }

  void _locateMe() {
    final st = _st;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) {
      _toast(S.of(context).noFixYet);
      return;
    }
    _navigateTo(st.myLat!, st.myLng!);
  }

  Widget _hintBar(StrategyMapState st) {
    String hint;
    switch (_tool) {
      case _Tool.line:
        hint = '${S.of(context).strategyLineHint}（${_draft.length}）';
        break;
      case _Tool.circle:
        hint = S.of(context).strategyAddCircle;
        break;
      case _Tool.rally:
        hint = S.of(context).strategyAddRally;
        break;
      case _Tool.point:
        hint = S.of(context).strategyAddPoint;
        break;
      case _Tool.pan:
        hint = st.items.isEmpty
            ? S.of(context).strategyEmpty
            : S.of(context).strategyMapHint;
        break;
    }
    final pending = st.ackPending;
    if (pending > 0) {
      hint = '${S.of(context).strategyAckPending(pending)}\n$hint';
    }
    if (!st.myHasFix) {
      hint = '$hint\n${S.of(context).noFixYet}';
    }
    return Positioned(
      left: 12,
      right: 12,
      bottom: 92 + MediaQuery.of(context).padding.bottom,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: C.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            hint,
            style: ts(11, c: Colors.white, w: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _toolbar() {
    Widget t(_Tool tool, IconData icon, String label, Color color,
        {VoidCallback? onTap}) {
      final on = _tool == tool;
      return Expanded(
        child: GestureDetector(
          onTap: onTap ??
              () => setState(() {
                    _tool = tool;
                    if (tool != _Tool.line) _draft.clear();
                  }),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: on ? color : C.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? color : C.border),
              boxShadow: elev1(),
            ),
            child: Column(
              children: [
                Icon(icon, size: 20, color: on ? Colors.white : color),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: ts(10,
                      c: on ? Colors.white : C.slate, w: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Positioned(
      left: 8,
      right: 8,
      bottom: 10 + MediaQuery.of(context).padding.bottom,
      child: MaterialSurface(
        radius: 18,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.circular(18),
            boxShadow: elev3(),
          ),
          child: Row(
            children: [
              t(_Tool.point, Icons.place_rounded,
                  S.of(context).strategyAddPoint, C.blue),
              t(_Tool.line, Icons.timeline_rounded,
                  _tool == _Tool.line
                      ? S.of(context).done
                      : S.of(context).strategyAddLine,
                  C.orange,
                  onTap: () {
                    if (_tool == _Tool.line) {
                      _finishLine();
                    } else {
                      setState(() => _tool = _Tool.line);
                    }
                  }),
              t(_Tool.circle, Icons.circle_outlined,
                  S.of(context).strategyAddCircle, C.red),
              t(_Tool.rally, Icons.flag_rounded,
                  S.of(context).strategyAddRally, C.green),
              t(_Tool.pan, Icons.pan_tool_alt_rounded,
                  S.of(context).strategyPan, C.slate),
            ],
          ),
        ),
      ),
    );
  }
}

class _StrategyColors {
  final Color point, line, circle, rally, label, labelBg;
  const _StrategyColors({
    required this.point,
    required this.line,
    required this.circle,
    required this.rally,
    required this.label,
    required this.labelBg,
  });
}

class _StrategyPainter extends CustomPainter {
  final List<StrategyItem> items;
  final List<(double, double)> draft;
  final StrategyItem? selected;
  final Offset Function(double lat, double lng) toScreen;
  final double pixelsPerDegree;
  final _StrategyColors colors;

  final List<Station> teammates;

  final (double, double, double?)? self;

  final String selfCall;

  final String selfLabel;

  final bool sat;

  _StrategyPainter({
    required this.items,
    required this.draft,
    required this.selected,
    required this.toScreen,
    required this.pixelsPerDegree,
    required this.colors,
    this.teammates = const [],
    this.self,
    this.selfCall = '',
    this.selfLabel = '我',
    this.sat = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in teammates) {
      _paintTeammate(canvas, s);
    }
    for (final it in items) {
      _paintItem(canvas, it, it.key == selected?.key);
    }
    _paintDraft(canvas);
    _paintSelf(canvas);
  }

  void _paintSelf(Canvas canvas) {
    final me = self;
    if (me == null) return;
    final c = toScreen(me.$1, me.$2);
    final course = me.$3;
    canvas.drawCircle(
        c, 15, Paint()..color = C.blue.withValues(alpha: 0.2));
    canvas.drawCircle(c, 10, Paint()..color = Colors.white);
    canvas.drawCircle(c, 7.5, Paint()..color = C.blue);
    if (course != null) {
      _bearingBadge(canvas, c, course);
    }
    _chip(canvas, '$selfLabel · $selfCall', c + const Offset(0, 12));
  }

  void _paintTeammate(Canvas canvas, Station s) {
    final c = toScreen(s.lat, s.lng);
    canvas.drawCircle(c, 10, Paint()..color = Colors.white);
    canvas.drawCircle(c, 7.5, Paint()..color = C.cyan);
    _chip(canvas, s.call, c + const Offset(0, 12));
    final course = s.course;
    if (course != null) {
      _bearingBadge(canvas, c, course);
    }
  }

  void _bearingBadge(Canvas canvas, Offset c, double courseDeg) {
    final rad = courseDeg * math.pi / 180.0;
    final dir = Offset(math.sin(rad), -math.cos(rad));
    const r = 15.0;
    final tip = c + dir * r;
    final base = c + dir * (r - 7);
    final perp = Offset(-dir.dy, dir.dx);
    final p1 = base + perp * 4.5;
    final p2 = base - perp * 4.5;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(path, Paint()..color = C.orange);
    _chip(canvas, '${courseDeg.round()}°', tip + dir * 10);
  }

  void _chip(Canvas canvas, String text, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          color: sat ? Colors.white : Colors.black,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: tp.width + 8,
        height: tp.height + 3,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = sat
            ? const Color(0xD9101418)
            : Colors.white.withValues(alpha: 0.85),
    );
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintDraft(Canvas canvas) {
    if (draft.isEmpty) return;
    final paint = Paint()
      ..color = colors.line.withValues(alpha: 0.9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (draft.length > 1) {
      final path = Path();
      final p0 = toScreen(draft.first.$1, draft.first.$2);
      path.moveTo(p0.dx, p0.dy);
      for (final p in draft.skip(1)) {
        final s = toScreen(p.$1, p.$2);
        path.lineTo(s.dx, s.dy);
      }
      canvas.drawPath(path, paint);
    }
    for (final p in draft) {
      canvas.drawCircle(toScreen(p.$1, p.$2), 4,
          Paint()..color = colors.line);
    }
  }

  Color _itemColor(StrategyItem it, Color fallback) =>
      it.colorIndex < 0 ? fallback : it.color;

  void _paintItem(Canvas canvas, StrategyItem it, bool isSel) {
    switch (it.kind) {
      case StrategyKind.line:
        if (it.path.length < 2) return;
        final paint = Paint()
          ..color = _itemColor(it, colors.line)
          ..strokeWidth = isSel ? 5 : 3.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final path = Path();
        final p0 = toScreen(it.path.first.$1, it.path.first.$2);
        path.moveTo(p0.dx, p0.dy);
        for (final p in it.path.skip(1)) {
          final s = toScreen(p.$1, p.$2);
          path.lineTo(s.dx, s.dy);
        }
        canvas.drawPath(path, paint);
        _label(canvas, it, toScreen(it.path.first.$1, it.path.first.$2));
        return;
      case StrategyKind.circle:
        final c = toScreen(it.lat, it.lng);
        final rPx = it.radiusM / 111320.0 * pixelsPerDegree;
        final cc = _itemColor(it, colors.circle);
        final fill = Paint()
          ..color = cc.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill;
        final stroke = Paint()
          ..color = cc
          ..strokeWidth = isSel ? 3.5 : 2
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(c, rPx, fill);
        canvas.drawCircle(c, rPx, stroke);
        canvas.drawCircle(c, 4, Paint()..color = cc);
        _label(canvas, it, c);
        return;
      case StrategyKind.point:
        _pin(canvas, toScreen(it.lat, it.lng), colors.point, isSel,
            Icons.place_rounded, it);
        return;
      case StrategyKind.rally:
        _pin(canvas, toScreen(it.lat, it.lng), colors.rally, isSel,
            Icons.flag_rounded, it);
        return;
    }
  }

  void _pin(Canvas canvas, Offset c, Color color, bool isSel, IconData icon,
      StrategyItem it) {
    if (isSel) {
      canvas.drawCircle(c, 18,
          Paint()..color = color.withValues(alpha: 0.25));
    }
    canvas.drawCircle(c, 11, Paint()..color = Colors.white);
    canvas.drawCircle(c, 9, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 11,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    _label(canvas, it, c);
  }

  void _label(Canvas canvas, StrategyItem it, Offset anchor) {
    final text = it.label.isEmpty ? it.owner : '${it.label} · ${it.owner}';
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          color: colors.label,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(anchor.dx - tp.width / 2 - 5, anchor.dy - 34,
          tp.width + 10, tp.height + 4),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = colors.labelBg);
    tp.paint(canvas, Offset(anchor.dx - tp.width / 2, anchor.dy - 32));
  }

  @override
  bool shouldRepaint(covariant _StrategyPainter old) =>
      old.items != items ||
      old.draft != draft ||
      old.selected != selected ||
      old.teammates != teammates ||
      old.self != self ||
      old.pixelsPerDegree != pixelsPerDegree ||
      old.sat != sat;
}
