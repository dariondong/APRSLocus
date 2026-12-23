import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../model/station.dart';
import '../../../model/aprs_message.dart';
import '../../../model/chat_group.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../../../utils/coord.dart';
import '../map/tile_map.dart';
import '../../widgets/app_surface.dart';
import '../../presentation/station_presentation.dart';
import 'tracker_view_model.dart';

class TrackerPage extends StatelessWidget {
  final ChatGroup group;
  final TrackerViewModel? viewModel;
  const TrackerPage({super.key, required this.group, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<TrackerViewModel>.value(
        value: vm,
        child: _TrackerView(group: group),
      );
    }
    return ChangeNotifierProvider<TrackerViewModel>(
      create: (ctx) => TrackerViewModel(
        messages: ctx.read<MessageRepository>(),
        identity: ctx.read<IdentityRepository>(),
        location: ctx.read<LocationRepository>(),
        detail: ctx.read<StationDetailRepository>(),
        stats: ctx.read<StationStatsRepository>(),
        mapSettings: ctx.read<MapSettingsRepository>(),
        link: ctx.read<LinkSourceRepository>(),
        systemUi: ctx.read<SystemUiRepository>(),
      ),
      child: _TrackerView(group: group),
    );
  }
}

class _TrackerView extends StatefulWidget {
  const _TrackerView({super.key, required this.group});

  final ChatGroup group;

  @override
  State<_TrackerView> createState() => _TrackerViewState();
}

class _Tm {
  final String call;
  final Station? st;
  final bool isMe;
  const _Tm(this.call, this.st, {this.isMe = false});
}

class _TrackerViewState extends State<_TrackerView>
    with SingleTickerProviderStateMixin {
  late final TrackerViewModel _vm;
  double _zoom = 8.0;
  Offset _pan = Offset.zero;
  Size _size = Size.zero;
  Size _mapSize = Size.zero;

  late final AnimationController _panCtrl;
  Offset _panFrom = Offset.zero;
  Offset _panTo = Offset.zero;

  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  MapType get _mapType {
    for (final m in MapType.values) {
      if (m.name == _vm.state.mapType) return m;
    }
    return MapType.gaode;
  }

  bool get _isGcj => isGcjMapType(_mapType);
  (double, double) get _base => _isGcj ? _gcjBase : (_baseLat, _baseLng);

  String? _followCall;
  final FocusNode _sheetFocus = FocusNode();
  final _scroll = SmoothScrollController();

  bool _keepFitAll = false;
  DateTime _lastAutoFit = DateTime.fromMillisecondsSinceEpoch(0);
  bool _didAutoFit = false;

  @override
  void initState() {
    super.initState();
    _vm = context.read<TrackerViewModel>();
    _panCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(() {
        final t = Curves.easeOutCubic.transform(_panCtrl.value);
        setState(() => _pan = Offset.lerp(_panFrom, _panTo, t)!);
      });
    _vm.unlockLandscape();
  }

  @override
  void dispose() {
    _panCtrl.dispose();
    _sheetFocus.dispose();
    _scroll.dispose();
    _vm.restoreOrientation();
    super.dispose();
  }

  (double, double) _tc(double lat, double lng) =>
      _isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  MapProjection get _proj => projectionFor(_mapType);

  Offset _toScreen(double lat, double lng) {
    final t = _tc(lat, lng);
    final b = _base;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = _proj.latLngToPx(t.$1, t.$2, _zoom);
    return Offset(
      p.dx - c.dx + _mapSize.width / 2 + _pan.dx,
      p.dy - c.dy + _mapSize.height / 2 + _pan.dy,
    );
  }

  Offset _panFor(double lat, double lng, double zoom) {
    final b = _base;
    final g = _tc(lat, lng);
    final c = _proj.latLngToPx(b.$1, b.$2, zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  void _smoothCenterOn(double lat, double lng, {bool instant = false}) {
    final target = _panFor(lat, lng, _zoom);
    if (instant || _mapSize.width == 0) {
      _pan = target;
      return;
    }
    _panCtrl.stop();
    _panFrom = _pan;
    _panTo = target;
    _panCtrl.forward(from: 0);
  }

  void _followTick(double lat, double lng) {
    final target = _panFor(lat, lng, _zoom);
    if (_panCtrl.isAnimating) return;
    if ((target - _pan).distance < 1.0) return;
    _panFrom = _pan;
    _panTo = target;
    _panCtrl.forward(from: 0);
  }

  void _zoomBy(double dz) {
    final z = (_zoom + dz).clamp(3.0, 19.0);
    final sf = math.pow(2, z - _zoom).toDouble();
    _panCtrl.stop();
    setState(() {
      _zoom = z;
      _pan = _pan * sf;
    });
  }

  void _fitAll({bool keep = true}) {
    final pts = <(double, double)>[];
    for (final m in _members()) {
      final s = m.st;
      if (s != null) pts.add((s.lat, s.lng));
    }
    if (pts.isEmpty) return;
    double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
    for (final p in pts) {
      if (p.$1 < minLat) minLat = p.$1;
      if (p.$1 > maxLat) maxLat = p.$1;
      if (p.$2 < minLng) minLng = p.$2;
      if (p.$2 > maxLng) maxLng = p.$2;
    }
    final w = _mapSize.width > 100 ? _mapSize.width : 1000;
    final h = _mapSize.height > 100 ? _mapSize.height : 700;
    final cLat = (minLat + maxLat) / 2;
    final cLng = (minLng + maxLng) / 2;
    final spanXpx = math.max(
        (_proj.latLngToPx(cLat, maxLng, 0).dx -
                _proj.latLngToPx(cLat, minLng, 0).dx)
            .abs(),
        1e-3);
    final spanYpx = math.max(
        (_proj.latLngToPx(maxLat, cLng, 0).dy -
                _proj.latLngToPx(minLat, cLng, 0).dy)
            .abs(),
        1e-3);
    final zX = math.log((w - 120) / spanXpx) / math.ln2;
    final zY = math.log((h - 160) / spanYpx) / math.ln2;
    final z = (zX < zY ? zX : zY).clamp(3.0, 16.0);
    _panCtrl.stop();
    final z0 = _zoom;
    setState(() {
      _zoom = z;
      _pan = _pan * math.pow(2, z - z0).toDouble();
      _followCall = null;
      _keepFitAll = keep;
    });
    _lastAutoFit = DateTime.now();
    _panFrom = _pan;
    _panTo = _panFor(cLat, cLng, z);
    _panCtrl.forward(from: 0);
  }

  void _autoKeepFit() {
    if (!_keepFitAll || _panCtrl.isAnimating) return;
    if (DateTime.now().difference(_lastAutoFit).inMilliseconds < 1500) return;
    if (_mapSize.width <= 0 || _mapSize.height <= 0) return;
    final b = _base;
    final c = _proj.latLngToPx(b.$1, b.$2, _zoom);
    final left = c.dx - _mapSize.width / 2 - _pan.dx - 70;
    final right = c.dx + _mapSize.width / 2 - _pan.dx + 70;
    final top = c.dy - _mapSize.height / 2 - _pan.dy - 70;
    final bottom = c.dy + _mapSize.height / 2 - _pan.dy + 70;
    for (final m in _members()) {
      final s = m.st;
      if (s == null) continue;
      final t = _tc(s.lat, s.lng);
      final p = _proj.latLngToPx(t.$1, t.$2, _zoom);
      if (p.dx < left || p.dx > right || p.dy < top || p.dy > bottom) {
        _fitAll(keep: true);
        return;
      }
    }
  }

  void _exitKeepFit() {
    _keepFitAll = false;
  }

  bool get _isTemp => widget.group.id.startsWith('track_');

  List<_Tm> _members() {
    final calls = <String>{
      ...widget.group.confirmedMembers.map((c) => c.toUpperCase()),
      _vm.state.myFullCall.toUpperCase(),
    };
    final out = <_Tm>[];
    for (final u in calls) {
      final isMe = u == _vm.state.myFullCall.toUpperCase();
      Station? st;
      if (isMe) {
        st = _vm.state.myHasFix ? _vm.state.myStation : null;
      } else {
        for (final s in _vm.state.stations) {
          if (s.call.toUpperCase() == u) {
            st = s;
            break;
          }
        }
      }
      out.add(_Tm(u, st, isMe: isMe));
    }
    out.sort((a, b) {
      if (a.isMe != b.isMe) return a.isMe ? -1 : 1;
      final aHas = a.st != null;
      final bHas = b.st != null;
      if (aHas != bHas) return aHas ? -1 : 1;
      if (aHas && bHas) {
        final ao = a.st!.effectiveStatus == St.offline;
        final bo = b.st!.effectiveStatus == St.offline;
        if (ao != bo) return ao ? 1 : -1;
        return b.st!.lastHeard.compareTo(a.st!.lastHeard);
      }
      return a.call.compareTo(b.call);
    });
    return out;
  }

  _Tm? _memberByCall(String call) {
    final u = call.toUpperCase();
    for (final m in _members()) {
      if (m.call.toUpperCase() == u) return m;
    }
    return null;
  }

  _Tm? _hitMember(Offset pos, List<_Tm> members) {
    _Tm? best;
    double bestD = 24 * 24;
    for (final m in members) {
      final s = m.st;
      if (s == null) continue;
      final p = _toScreen(s.lat, s.lng);
      final d = (p - pos).distanceSquared;
      if (d < bestD) {
        bestD = d;
        best = m;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TrackerViewModel>();
    final members = _members();
    final follow = _followCall == null ? null : _memberByCall(_followCall!);
    if (follow?.st != null) {
      _followTick(follow!.st!.lat, follow.st!.lng);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _autoKeepFit();
      });
    }
    return Scaffold(
      backgroundColor: C.mapBg,
      body: LayoutBuilder(
        builder: (context, c) {
          _size = Size(c.maxWidth, c.maxHeight);
          final landscape = c.maxWidth >= c.maxHeight * 1.1;
          return landscape ? _landscape(members) : _portrait(members);
        },
      ),
    );
  }

  Widget _mapBody(List<_Tm> members) {
    return LayoutBuilder(
      builder: (context, c) {
        _mapSize = Size(c.maxWidth, c.maxHeight);
        if (!_didAutoFit && c.maxWidth > 0) {
          _didAutoFit = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _fitAll(keep: false);
          });
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            TileMapView(
              centerLat: _base.$1,
              centerLng: _base.$2,
              zoom: _zoom,
              pan: _pan,
              onPan: (d) {
                _exitKeepFit();
                _panCtrl.stop();
                setState(() => _pan += d);
              },
              onViewChanged: (z, p) {
                _exitKeepFit();
                setState(() {
                  _zoom = z;
                  _pan = p;
                  _followCall = null;
                });
              },
              onZoomRequest: (z, p) {
                _exitKeepFit();
                setState(() {
                  _zoom = z;
                  _pan = p;
                  _followCall = null;
                });
              },
              onTap: (pos) {
                _exitKeepFit();
                final hit = _hitMember(pos, members);
                if (hit != null) {
                  setState(() => _followCall = hit.call);
                  final st = hit.st;
                  if (st != null) _smoothCenterOn(st.lat, st.lng);
                } else {
                  setState(() => _followCall = null);
                }
              },
              mapType: _mapType,
            ),
            IgnorePointer(
              child: CustomPaint(
                size: _mapSize,
                painter: _TrackerOverlayPainter(
                  members: members.where((m) => m.st != null).map((m) => m.st!).toList(),
                  myCall: _vm.state.myFullCall,
                  followCall: _followCall,
                  myHasFix: _vm.state.myHasFix,
                  myLat: _vm.state.myLat,
                  myLng: _vm.state.myLng,
                  toScreen: _toScreen,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _modeBadge() {
    Widget? chip;
    if (_followCall != null) {
      final m = _memberByCall(_followCall!);
      if (m != null) {
        chip = _badgePill(
          icon: Icons.gps_fixed_rounded,
          text: m.isMe
              ? S.of(context).trackModeMe
              : S.of(context).trackModeFollow(m.call),
          color: C.blue,
        );
      }
    } else if (_keepFitAll) {
      chip = _badgePill(
        icon: Icons.zoom_out_map_rounded,
        text: S.of(context).trackModeFitAll,
        color: C.green,
      );
    }
    if (chip == null) return const SizedBox.shrink();
    return IgnorePointer(child: chip);
  }

  Widget _badgePill({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: elev1(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: ts(10, c: Colors.white, w: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _landscape(List<_Tm> members) {
    return SafeArea(
      child: Row(
        children: [
          MaterialSurface(
            radius: 0,
            child: Container(
              width: 272,
              color: C.sheetFill,
              child: Column(
                children: [
                  _header(members, showGroupChat: !_isTemp),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: members.length,
                      itemBuilder: (_, i) => _memberTile(members[i]),
                    ),
                  ),
                  _toolRow(),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _mapBody(members),
                Positioned(left: 10, top: 10, child: _modeBadge()),
                if (_recentGroupMsgs().isNotEmpty)
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: _chatBar(members),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _portrait(List<_Tm> members) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _mapBody(members),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: _header(members, showGroupChat: !_isTemp),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
                child: Row(children: [_modeBadge()]),
              ),
              const Spacer(),
              if (_recentGroupMsgs().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                  child: _chatBar(members, compact: true),
                ),
              if (members.isNotEmpty)
                MaterialSurface(
                  radius: 16,
                  child: Container(
                    height: 116,
                    margin: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                    decoration: BoxDecoration(
                      color: C.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      boxShadow: elev3(),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      itemCount: members.length,
                      itemBuilder: (_, i) =>
                          SizedBox(width: 244, child: _memberTile(members[i])),
                    ),
                  )
                )
              else
                _emptyHint(),
              _toolRow(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(List<_Tm> members, {bool showGroupChat = false}) {
    final withPos = members.where((m) => m.st != null).length;
    final online = members
        .where((m) => m.st != null && m.st!.effectiveStatus != St.offline)
        .length;
    return Material(
      color: Colors.transparent,
      child: MaterialSurface(
        radius: 16,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.circular(16),
            boxShadow: elev1(),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.arrow_back_rounded, size: 20, color: C.ink),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.group.name,
                      style: ts(13, w: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      S
                          .of(context)
                          .trackHeader(members.length, online, withPos),
                      style: ts(9, c: C.grey),
                    ),
                  ],
                ),
              ),
              if (showGroupChat)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: S.of(context).groupChatShort,
                  icon: Icon(Icons.chat_bubble_rounded,
                      size: 18, color: C.orange),
                  onPressed: () => _openChatSheet(null),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: S.of(context).fitAll,
                icon: Icon(
                  Icons.zoom_out_map_rounded,
                  size: 19,
                  color: _keepFitAll ? Colors.white : C.blue,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: _keepFitAll
                      ? C.green
                      : C.blueBg,
                  disabledBackgroundColor: Colors.transparent,
                ),
                onPressed: () {
                  if (_keepFitAll) {
                    _exitKeepFit();
                  } else {
                    _fitAll(keep: true);
                  }
                },
              ),
              const SizedBox(width: 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyHint() => Padding(
    padding: const EdgeInsets.all(20),
    child: Text(
      S.of(context).trackGroupEmpty,
      textAlign: TextAlign.center,
      style: ts(11, c: C.grey, h: 1.5),
    ),
  );

  Widget _memberTile(_Tm m) {
    final s = m.st;
    final sel = _followCall == m.call;
    final hasPos = s != null;
    final offline = !hasPos || s!.effectiveStatus == St.offline;
    final moving = hasPos && s!.effectiveStatus == St.moving;
    final color = offline ? C.grey : s!.color;
    final dist = hasPos && _vm.state.myHasFix
        ? s!.distKm(_vm.state.myLat!, _vm.state.myLng!)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Material(
        color: sel ? C.blueBg : C.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (!hasPos) return;
            _exitKeepFit();
            setState(() {
              _followCall = _followCall == m.call ? null : m.call;
            });
            if (_followCall == m.call) _smoothCenterOn(s!.lat, s.lng);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: sel
                    ? C.blue.withValues(alpha: 0.6)
                    : C.border.withValues(alpha: 0.5),
                width: sel ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: offline ? 0.08 : 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: moving ? color : color.withValues(alpha: 0.4),
                      width: moving ? 2 : 1.5,
                    ),
                  ),
                  child: hasPos
                      ? Icon(
                          moving
                              ? Icons.navigation_rounded
                              : s!.icon,
                          color: color,
                          size: 15,
                        )
                      : Icon(Icons.hourglass_empty_rounded,
                          color: color, size: 15),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              m.isMe
                                  ? '${m.call} · ${S.of(context).meLabel}'
                                  : m.call,
                              style: ts(12,
                                  c: m.isMe
                                      ? C.blue
                                      : (offline ? C.grey : C.ink),
                                  w: FontWeight.w800),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (moving) ...[
                            const SizedBox(width: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: C.blueBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                localizedStatusLabel(context, s!.effectiveStatus),
                                style: ts(9,
                                    c: C.blue, w: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        _memberSub(m),
                        style: ts(9, c: C.grey, h: 1.25),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (dist != null && !m.isMe)
                  Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${dist.toStringAsFixed(1)}km',
                      style: ts(9, c: C.slate, w: FontWeight.w700),
                    ),
                  ),
                if (sel)
                  Icon(Icons.my_location_rounded, size: 15, color: C.blue),
                if (!m.isMe)
                  GestureDetector(
                    onTap: () => _openChatSheet(m.call),
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: C.cyanBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.chat_rounded,
                          size: 13, color: C.cyan),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _memberSub(_Tm m) {
    final s = m.st;
    if (s == null) {
      if (m.isMe) return S.of(context).trackWaitingPos;
      return '${S.of(context).trackWaitingPos} · ${localizedStatusLabel(context, St.offline)}';
    }
    if (m.isMe) {
      final parts = <String>[];
      if (s.speed != null && s.speed! > 0.5 &&
          s.course != null && s.course! >= 0) {
        parts.add('${s.course!.round()}° ${s.speed!.toStringAsFixed(0)}km/h');
      } else if (s.course != null && s.course! >= 0) {
        parts.add('${s.course!.round()}°');
      }
      if (s.alt != null && s.alt! > 0) {
        parts.add('${s.alt!.toStringAsFixed(0)} m');
      }
      if (parts.isNotEmpty) parts.add(s.grid);
      return parts.isEmpty
          ? S.of(context).trackActive
          : parts.join(' · ');
    }
    final parts = <String>[];
    final st = s.effectiveStatus;
    if (st == St.offline) {
      return '${localizedLastSeen(context, s)} · ${S.of(context).offlineShort}';
    }
    if (s.speed != null && s.speed! > 0.5) {
      parts.add('${s.speed!.toStringAsFixed(1)} km/h');
    }
    if (s.course != null && s.course! >= 0) {
      parts.add('${s.course!.round()}°');
    }
    if (s.alt != null && s.alt! > 0) {
      parts.add('${s.alt!.toStringAsFixed(0)} m');
    }
    if (st == St.stopped) parts.add(S.of(context).stoppedShort);
    parts.add(s.grid);
    parts.add(localizedLastSeen(context, s));
    return parts.join(' · ');
  }


  Future<void> _sheetSend(
    TextEditingController ctrl,
    bool isGroup,
    String? target,
    void Function() refresh,
  ) async {
    final text = ctrl.text.trim();
    if (text.isEmpty) return;
    if (!_vm.state.connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).chatNeedConnect),
          backgroundColor: C.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (isGroup) {
      _vm.sendGroupMessage(
        widget.group.groupCall,
        text,
        groupId: widget.group.id,
      );
    } else {
      _vm.sendMessage(target!, text);
    }
    ctrl.clear();
    refresh();
  }

  void _openChatSheet(String? target) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bctx) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(bctx).viewInsets.bottom +
                  sysBottomInset(bctx)),
          child: StatefulBuilder(
            builder: (bctx, setSheet) {
              final isGroup = target == null;
              final title = isGroup
                  ? S.of(bctx).groupChatTitle(widget.group.name)
                  : S.of(bctx).chatWithTitle(target!);
              final hist = _vm.state.messages
                  .where((m) {
                    if (isGroup) return m.groupId == widget.group.id;
                    return m.from == target || m.to == target;
                  })
                  .take(30)
                  .toList();
              return Container(
                decoration: BoxDecoration(
                  color: C.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isGroup ? Icons.group_rounded : Icons.person_rounded,
                          size: 18,
                          color: isGroup ? C.orange : C.cyan,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(title,
                              style: ts(16, w: FontWeight.w800),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.close_rounded, color: C.grey),
                          onPressed: () => Navigator.pop(bctx),
                        ),
                      ],
                    ),
                    if (hist.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 120),
                        child: ListView.builder(
                          shrinkWrap: true,
                          reverse: true,
                          itemCount: hist.length,
                          itemBuilder: (_, i) {
                            final m = hist[i];
                            final mine = m.from == _vm.state.myFullCall;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Align(
                                alignment: mine
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: mine ? C.blueBg : C.bgSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(m.text,
                                      style: ts(12, c: C.ink),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(S.of(bctx).noMessagesHint,
                            style: ts(11, c: C.greyLight)),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            focusNode: _sheetFocus,
                            textInputAction: TextInputAction.send,
                            autofocus: true,
                            style: ts(13),
                            minLines: 1,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: isGroup
                                  ? S.of(bctx).chatToGroupHint
                                  : S.of(bctx).chatToHint(target),
                              hintStyle: ts(12, c: C.grey),
                              isDense: true,
                              filled: true,
                              fillColor: C.bgSoft,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: (_) {
                              _sheetSend(ctrl, isGroup, target, () {
                                setSheet(() {});
                              });
                              _sheetFocus.requestFocus();
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            _sheetSend(ctrl, isGroup, target, () {
                              setSheet(() {});
                            });
                            _sheetFocus.requestFocus();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: C.blue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.send_rounded,
                                size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).then((_) => ctrl.dispose());
  }

  List<AprsMsg> _recentGroupMsgs() {
    final out = <AprsMsg>[];
    for (final m in _vm.state.messages) {
      final isGroupMsg = m.groupId == widget.group.id;
      final fromMember =
          widget.group.confirmedMembers.contains(m.from.toUpperCase());
      final toMember =
          widget.group.confirmedMembers.contains(m.to.toUpperCase());
      if ((isGroupMsg || fromMember || toMember) && !m.sent) {
        out.add(m);
        if (out.length >= 5) break;
      }
    }
    return out;
  }

  Widget _chatBar(List<_Tm> members, {bool compact = false}) {
    final recent = _recentGroupMsgs();
    if (recent.isEmpty) return const SizedBox.shrink();
    final m = recent.first;
    final mine = m.from == _vm.state.myFullCall;
    final fromName = mine ? S.of(context).meLabel : m.from;
    final isGroupMsg = m.groupId == widget.group.id;
    final target = isGroupMsg ? null : m.from;
    return GestureDetector(
        onTap: () => _openChatSheet(target),
        child: MaterialSurface(
          radius: 12,
          child: Container(
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: C.white.withValues(alpha: 1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (isGroupMsg ? C.orange : C.cyan).withValues(alpha: 0.4),
              ),
              boxShadow: elev2(),
            ),
            child: Row(
              children: [
                Icon(
                  isGroupMsg ? Icons.group_rounded : Icons.person_rounded,
                  size: compact ? 14 : 28,
                  color: isGroupMsg ? C.orange : C.cyan,
                ),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!compact) ...[],
                      Text(
                        compact
                            ? '${isGroupMsg ? widget.group.name : fromName}: ${m.text}'
                            : m.text,
                        style: ts(
                          compact ? 10 : 11,
                          c: C.ink,
                          w: compact ? FontWeight.w600 : FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!compact)
                        Text(
                          isGroupMsg ? widget.group.name : fromName,
                          style: ts(9, c: C.slate, w: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (recent.length > 1) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: C.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${recent.length}',
                        style: ts(9, c: Colors.white, w: FontWeight.w800)),
                  ),
                ],
                const SizedBox(width: 4),
                Icon(Icons.reply_rounded,
                    size: compact ? 12 : 14, color: C.blue),
              ],
            ),
          ),
        ),
    );
  }

  Widget _toolRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundIconBtn(
            Icons.my_location_rounded,
            tooltip: S.of(context).locateMe,
            color: C.blue,
            onTap: () {
              if (_vm.state.myHasFix &&
                  _vm.state.myLat != null &&
                  _vm.state.myLng != null) {
                _exitKeepFit();
                setState(() {
                  _followCall = _vm.state.myFullCall;
                  _smoothCenterOn(
                    _vm.state.myLat!,
                    _vm.state.myLng!,
                    instant: true,
                  );
                });
              }
            },
          ),
          const SizedBox(width: 6),
          RoundIconBtn(Icons.add_rounded, onTap: () => _zoomBy(1)),
          const SizedBox(width: 6),
          RoundIconBtn(Icons.remove_rounded, onTap: () => _zoomBy(-1)),
        ],
      ),
    );
  }
}

class _TrackerOverlayPainter extends CustomPainter {
  final List<Station> members;
  final String myCall;
  final String? followCall;
  final bool myHasFix;
  final double? myLat, myLng;
  final Offset Function(double lat, double lng) toScreen;
  _TrackerOverlayPainter({
    required this.members,
    required this.myCall,
    required this.followCall,
    required this.myHasFix,
    required this.myLat,
    required this.myLng,
    required this.toScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in members) {
      if (s.track.length < 2) continue;
      final path = Path();
      bool first = true;
      for (final p in s.track) {
        final o = toScreen(p.lat, p.lng);
        if (first) {
          path.moveTo(o.dx, o.dy);
          first = false;
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      final isMe = s.call.toUpperCase() == myCall.toUpperCase();
      canvas.drawPath(
        path,
        Paint()
          ..color = (isMe ? C.blue : s.color).withValues(alpha: isMe ? 0.4 : 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    for (final s in members) {
      if (s.lat == 0 && s.lng == 0) continue;
      final o = toScreen(s.lat, s.lng);
      if (o.dx < -40 ||
          o.dx > size.width + 40 ||
          o.dy < -40 ||
          o.dy > size.height + 40) {
        continue;
      }
      final isMe = s.call.toUpperCase() == myCall.toUpperCase();
      final offline = s.effectiveStatus == St.offline;
      final sel = followCall == s.call;
      final c = isMe ? C.blue : (offline ? C.grey : s.color);
      if (sel) {
        canvas.drawCircle(o, 17, Paint()..color = c.withValues(alpha: 0.18));
        canvas.drawCircle(
          o,
          17,
          Paint()
            ..color = c.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
      canvas.drawCircle(o, isMe ? 6.5 : 7.5, Paint()..color = c);
      canvas.drawCircle(
        o,
        isMe ? 6.5 : 7.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      if (isMe) {
        canvas.drawCircle(o, 11, Paint()..color = C.blue.withValues(alpha: 0.15));
      }
      final tp = TextPainter(
        text: TextSpan(
          text: s.call,
          style: TextStyle(
            color: offline ? C.grey : C.ink,
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          o.dx - tp.width / 2 - 3,
          o.dy - 21 - tp.height,
          tp.width + 6,
          tp.height + 3,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        bg,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
      tp.paint(canvas, Offset(o.dx - tp.width / 2, o.dy - 21 - tp.height + 1));
    }
  }

  @override
  bool shouldRepaint(covariant _TrackerOverlayPainter old) => true;
}
