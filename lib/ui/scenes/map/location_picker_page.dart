import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/station_pages.dart';
import '../../../domain/repositories/location_picker_repository.dart';
import '../../../model/station.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'location_picker_view_model.dart';
import 'tile_map.dart';

class LocationPickerPage extends StatelessWidget {
  final String call;
  final LocationPickerViewModel? viewModel;

  const LocationPickerPage({
    super.key,
    required this.call,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<LocationPickerViewModel>.value(
        value: vm,
        child: const _LocationPickerView(),
      );
    }
    return ChangeNotifierProvider<LocationPickerViewModel>(
      create: (ctx) => LocationPickerViewModel(
        repo: ctx.read<LocationPickerRepository>(),
        call: call,
      ),
      child: const _LocationPickerView(),
    );
  }
}

class _LocationPickerView extends StatefulWidget {
  const _LocationPickerView();

  @override
  State<_LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<_LocationPickerView> {
  static const _baseLat = 39.9042;
  static const _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  double _zoom = 12.0;
  Offset _pan = Offset.zero;
  Size _size = Size.zero;

  MapType _mapTypeOf(LocationPickerState st) {
    var t = mapTypeByName(st.mapType);
    if (t == MapType.vector || t == MapType.vector_positron) {
      t = MapType.gaode_sat;
    }
    return t;
  }

  bool _isGcj(LocationPickerState st) => isGcjMapType(_mapTypeOf(st));

  (double, double) _baseOf(LocationPickerState st) =>
      _isGcj(st) ? _gcjBase : (_baseLat, _baseLng);

  MapProjection _projOf(LocationPickerState st) =>
      projectionFor(_mapTypeOf(st));

  (double, double) _tc(LocationPickerState st, double lat, double lng) =>
      _isGcj(st) ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  Offset _toScreen(LocationPickerState st, double lat, double lng) {
    final t = _tc(st, lat, lng);
    final b = _baseOf(st);
    final proj = _projOf(st);
    final c = proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = proj.latLngToPx(t.$1, t.$2, _zoom);
    return Offset(
      p.dx - c.dx + _size.width / 2 + _pan.dx,
      p.dy - c.dy + _size.height / 2 + _pan.dy,
    );
  }

  (double, double) _screenToLatLng(LocationPickerState st, Offset s) {
    final b = _baseOf(st);
    final proj = _projOf(st);
    final c = proj.latLngToPx(b.$1, b.$2, _zoom);
    final p = Offset(
      s.dx + c.dx - _size.width / 2 - _pan.dx,
      s.dy + c.dy - _size.height / 2 - _pan.dy,
    );
    final g = proj.pxToLatLng(p, _zoom);
    if (_isGcj(st) && st.coordDatum != 'gcj') {
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  Offset _panFor(
    LocationPickerState st,
    double lat,
    double lng,
    double zoom,
  ) {
    final b = _baseOf(st);
    final g = _tc(st, lat, lng);
    final proj = _projOf(st);
    final c = proj.latLngToPx(b.$1, b.$2, zoom);
    final p = proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  @override
  void initState() {
    super.initState();
    final st = context.read<LocationPickerViewModel>().state;
    if (st.hasMyFix) {
      _pan = _panFor(st, st.myLat!, st.myLng!, _zoom);
    }
  }

  void _onMapTap(LocationPickerState st, Offset local) {
    final coords = _screenToLatLng(st, local);
    context.read<LocationPickerViewModel>().pickCoords(coords.$1, coords.$2);
  }

  void _useMyPosition() {
    final vm = context.read<LocationPickerViewModel>();
    if (!vm.pickMyPosition()) {
      _toast(S.of(context).needFixToSendLocation);
      return;
    }
    final st = vm.state;
    setState(() {
      _pan = _panFor(st, st.myLat!, st.myLng!, _zoom);
    });
  }

  void _pickStation(Station station) {
    final vm = context.read<LocationPickerViewModel>();
    vm.pickStation(station);
    final st = vm.state;
    setState(() {
      _pan = _panFor(st, station.lat, station.lng, _zoom);
    });
  }

  Future<void> _openStationPicker() async {
    final s = await showModalBottomSheet<Station>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const StationPickerSheet(),
    );
    if (s != null && mounted) _pickStation(s);
  }

  void _confirm(LocationPickerState st) {
    final picked = st.picked;
    if (picked == null) return;
    Navigator.pop(context, (picked, st.pickedStation));
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<LocationPickerViewModel>().state;
    return Scaffold(
      backgroundColor: C.black,
      body: LayoutBuilder(
        builder: (context, c) {
          _size = Size(c.maxWidth, c.maxHeight);
          return Stack(
            children: [
              _mapLayer(st, _size),
              _topBar(st),
              if (!st.hasPicked) _hintBar(),
              _bottomBar(st),
            ],
          );
        },
      ),
    );
  }

  Widget _mapLayer(LocationPickerState st, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return const Positioned.fill(child: SizedBox.shrink());
    }
    final picked = st.picked;
    final base = _baseOf(st);
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          TileMapView(
            centerLat: base.$1,
            centerLng: base.$2,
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
            onTap: (local) => _onMapTap(st, local),
            mapType: _mapTypeOf(st),
            cacheEnabled: st.tileCacheOn,
            offlineOnly: st.offlineOnly,
          ),
          if (picked != null)
            IgnorePointer(
              child: CustomPaint(
                size: size,
                painter: _PickPainter(
                  picked: picked,
                  toScreen: (lat, lng) => _toScreen(st, lat, lng),
                  color: C.orange,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _topBar(LocationPickerState st) {
    final picked = st.picked;
    final gc = picked == null
        ? ''
        : fmtLatLng(picked.$1, picked.$2, st.coordFmt);
    return Positioned(
      top: 8 + MediaQuery.of(context).padding.top,
      left: 12,
      right: 12,
      child: Row(
        children: [
          _roundBtn(Icons.close_rounded, () => Navigator.pop(context)),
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
                    S.of(context).locationPickTitle,
                    style: ts(14, c: Colors.white, w: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    gc.isEmpty
                        ? S.of(context).locationPickHint
                        : '$gc  ·  ${S.of(context).locationSendTo(st.call)}',
                    style: ts(10, c: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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

  Widget _hintBar() {
    return Positioned(
      bottom: 168 + MediaQuery.of(context).padding.bottom,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: C.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              S.of(context).locationPickHint,
              style: ts(11, c: Colors.white, w: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(LocationPickerState st) {
    final has = st.hasPicked;
    final s = S.of(context);
    return Positioned(
      left: 12,
      right: 12,
      bottom: 10 + MediaQuery.of(context).padding.bottom,
      child: MaterialSurface(
        radius: 18,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.circular(18),
            boxShadow: elev3(),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _pillBtn(
                      icon: Icons.my_location_rounded,
                      label: s.locationMyPos,
                      color: C.cyan,
                      onTap: _useMyPosition,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _pillBtn(
                      icon: Icons.format_list_bulleted_rounded,
                      label: s.locationPickStations,
                      color: C.slate,
                      onTap: _openStationPicker,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: has ? () => _confirm(st) : null,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: has ? C.blue : C.grey,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: has ? elev2() : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send_rounded,
                          size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.locationSendTo(st.call),
                          style: ts(13, c: Colors.white, w: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: C.bgSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: ts(12, c: C.slate, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StationPickerSheet extends StatelessWidget {
  static const int pageSize = 20;
  final StationPickerViewModel? viewModel;

  const StationPickerSheet({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StationPickerViewModel>.value(
        value: vm,
        child: const _StationPickerView(),
      );
    }
    return ChangeNotifierProvider<StationPickerViewModel>(
      create: (ctx) => StationPickerViewModel(
        repo: ctx.read<LocationPickerRepository>(),
        pageSize: pageSize,
      ),
      child: const _StationPickerView(),
    );
  }
}

class _StationPickerView extends StatefulWidget {
  const _StationPickerView();

  @override
  State<_StationPickerView> createState() => _StationPickerViewState();
}

class _StationPickerViewState extends State<_StationPickerView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<StationPickerViewModel>();
    final state = context.watch<StationPickerViewModel>().state;
    final pageItems = state.pageItems;

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.locationPickStations,
                          style: ts(15, w: FontWeight.w800),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: C.grey),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: _search,
                    onChanged: vm.setQuery,
                    style: ts(13),
                    decoration: InputDecoration(
                      hintText: s.locationSearchHint,
                      hintStyle: ts(13, c: C.grey),
                      prefixIcon:
                          Icon(Icons.search_rounded, size: 18, color: C.grey),
                      suffixIcon: !state.hasQuery
                          ? null
                          : GestureDetector(
                              onTap: () {
                                _search.clear();
                                vm.clearQuery();
                              },
                              child: Icon(Icons.cancel_rounded,
                                  size: 18, color: C.grey),
                            ),
                      filled: true,
                      fillColor: C.bgSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
                Divider(height: 1, color: C.border),
                Expanded(
                  child: state.isEmpty
                      ? Center(
                          child: Text(s.locationNoStation,
                              style: ts(12, c: C.grey)))
                      : ListView.builder(
                          itemCount: pageItems.length,
                          itemBuilder: (_, i) {
                            final st = pageItems[i];
                            return ListTile(
                              dense: true,
                              leading: Icon(Icons.radio_rounded,
                                  size: 18, color: C.blue),
                              title: Text(
                                st.alias.isEmpty
                                    ? st.call
                                    : '${st.call}  ·  ${st.alias}',
                                style: ts(13, w: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${st.lat.toStringAsFixed(4)}, '
                                '${st.lng.toStringAsFixed(4)}'
                                '${st.grid.isEmpty ? '' : '  ${st.grid}'}',
                                style: mono(9, c: C.grey),
                              ),
                              onTap: () => Navigator.pop(context, st),
                              trailing: GestureDetector(
                                onTap: () => showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (detailContext) =>
                                      buildStationDetail(detailContext, st),
                                ),
                                child: Icon(Icons.info_outline_rounded,
                                    size: 18, color: C.grey),
                              ),
                            );
                          },
                        ),
                ),
                if (state.hasPagination)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: C.border)),
                    ),
                    child: Row(
                      children: [
                        _pageBtn(
                          icon: Icons.chevron_left_rounded,
                          label: s.locationPrevPage,
                          enabled: state.canPrev,
                          onTap: vm.prevPage,
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              s.locationPageInfo(
                                '${state.page + 1}',
                                '${state.totalPages}',
                              ),
                              style: ts(12, c: C.slate, w: FontWeight.w700),
                            ),
                          ),
                        ),
                        _pageBtn(
                          icon: Icons.chevron_right_rounded,
                          label: s.locationNextPage,
                          enabled: state.canNext,
                          onTap: vm.nextPage,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageBtn({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final col = enabled ? C.blue : C.greyLight;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: enabled ? C.bgSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: enabled ? C.border : C.border.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: col),
            const SizedBox(width: 2),
            Text(label, style: ts(11, c: col, w: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _PickPainter extends CustomPainter {
  final (double, double) picked;
  final Offset Function(double lat, double lng) toScreen;
  final Color color;

  _PickPainter({
    required this.picked,
    required this.toScreen,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = toScreen(picked.$1, picked.$2);
    final ring = Paint()..color = color.withValues(alpha: 0.22);
    canvas.drawCircle(c, 16, ring);
    canvas.drawCircle(c, 10, Paint()..color = Colors.white);
    canvas.drawCircle(c, 7.5, Paint()..color = color);
    canvas.drawCircle(
      c,
      16,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _PickPainter old) =>
      old.picked != picked || old.color != color;
}
