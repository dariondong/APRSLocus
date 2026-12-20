import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/radio/propagation_forecast.dart';
import '../../../domain/repositories/hf_repository.dart';
import '../../../model/hf_state.dart';
import '../../../utils/coord.dart';
import '../../../utils/map_math.dart';
import '../../presentation/hf_presentation.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'propagation_overlay.dart';
import 'tile_map.dart';

class PropagationSheet extends StatefulWidget {
  const PropagationSheet({
    super.key,
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.mapType,
    this.cacheEnabled = true,
    this.offlineOnly = false,
  });

  final double centerLat;
  final double centerLng;
  final double zoom;
  final MapType mapType;
  final bool cacheEnabled;
  final bool offlineOnly;

  @override
  State<PropagationSheet> createState() => _PropagationSheetState();
}

class _PropagationSheetState extends State<PropagationSheet> {
  static const double _baseLat = 39.9042;
  static const double _baseLng = 116.4074;
  static final (double, double) _gcjBase = Gcj.wgsToGcj(_baseLat, _baseLng);

  late final MapProjection _proj;
  late final bool _gcj;
  late final (double, double) _projBase;
  late double _zoom;
  late Offset _pan;

  HfRepository? _hf;
  DateTime _base = DateTime.now();
  int _hour = 0;
  String _band = PropagationForecast.defaultBand;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _gcj = isGcjMapType(widget.mapType);
    _proj = projectionFor(widget.mapType);
    _projBase = _gcj ? _gcjBase : (_baseLat, _baseLng);
    _zoom = widget.zoom.clamp(3.0, 19.0).toDouble();
    _pan = _panForCenter(widget.centerLat, widget.centerLng, _zoom);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = context.read<HfRepository>();
    if (!identical(repo, _hf)) {
      _hf?.version.removeListener(_onHf);
      _hf = repo;
      repo.version.addListener(_onHf);
      unawaited(repo.load());
    }
  }

  @override
  void dispose() {
    _stopPlay();
    _hf?.version.removeListener(_onHf);
    super.dispose();
  }

  void _onHf() {
    if (!mounted) return;
    setState(() {});
  }

  void _stopPlay() {
    _timer?.cancel();
    _timer = null;
  }

  void _togglePlay() {
    if (_timer != null) {
      _stopPlay();
      setState(() {});
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (!mounted) return;
      setState(() {
        _hour = _hour >= 24 ? 0 : _hour + 1;
      });
    });
    setState(() {});
  }

  DateTime get _at => _base.add(Duration(hours: _hour));

  (double, double) _toTileCoord(double lat, double lng) =>
      _gcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);

  Offset _panForCenter(double lat, double lng, double zoom) {
    final g = _toTileCoord(lat, lng);
    final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, zoom);
    return c - p;
  }

  Offset _toScreen(double lat, double lng, Size size) {
    final g = _toTileCoord(lat, lng);
    final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, _zoom);
    final p = _proj.latLngToPx(g.$1, g.$2, _zoom);
    return Offset(
      p.dx - c.dx + size.width / 2 + _pan.dx,
      p.dy - c.dy + size.height / 2 + _pan.dy,
    );
  }

  (double, double) _screenToLatLng(Offset screen, Size size) {
    final c = _proj.latLngToPx(_projBase.$1, _projBase.$2, _zoom);
    final p = Offset(
      screen.dx + c.dx - size.width / 2 - _pan.dx,
      screen.dy + c.dy - size.height / 2 - _pan.dy,
    );
    final g = _proj.pxToLatLng(p, _zoom);
    if (_gcj) {
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  PropagationBounds _bounds(Size size) => PropagationBounds.fromCorners([
        _screenToLatLng(Offset.zero, size),
        _screenToLatLng(Offset(size.width, 0), size),
        _screenToLatLng(Offset(0, size.height), size),
        _screenToLatLng(Offset(size.width, size.height), size),
      ]);

  void _setView(double zoom, Offset pan) {
    if (zoom == _zoom && pan == _pan) return;
    setState(() {
      _zoom = zoom;
      _pan = pan;
    });
  }

  void _panDelta(Offset delta) {
    if (delta == Offset.zero) return;
    setState(() => _pan += delta);
  }

  void _zoomRequest(double zoom, Offset pan) {
    setState(() {
      _zoom = zoom.clamp(3.0, 19.0).toDouble();
      _pan = pan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final hf = _hf?.now;
    final forecast = PropagationForecast(hf: hf, bandName: _band);
    final screen = MediaQuery.sizeOf(context);
    final at = _at;
    final double mapH = (screen.height * 0.36).clamp(170.0, 300.0);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screen.height * 0.94),
        child: MaterialSurface(
          radius: 20,
          topOnly: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(s, forecast),
              Flexible(
                child: SizedBox(
                  height: mapH,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final mapSize = c.biggest;
                          return TileMapView(
                            centerLat: _projBase.$1,
                            centerLng: _projBase.$2,
                            zoom: _zoom,
                            pan: _pan,
                            onPan: _panDelta,
                            onViewChanged: _setView,
                            onZoomRequest: _zoomRequest,
                            onTap: (_) {},
                            mapType: widget.mapType,
                            cacheEnabled: widget.cacheEnabled,
                            offlineOnly: widget.offlineOnly,
                            overlay: IgnorePointer(
                              child: CustomPaint(
                                size: mapSize,
                                painter: PropagationOverlayPainter(
                                  forecast: forecast,
                                  at: at,
                                  bounds: _bounds(mapSize),
                                  project: (lat, lng) =>
                                      _toScreen(lat, lng, mapSize),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              _controls(s, forecast, at),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(S s, PropagationForecast forecast) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 2),
      child: Row(
        children: [
          Icon(Icons.waves_rounded, size: 16, color: C.blue),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              s.propagationLayer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(14, w: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 6),
          _bandMenu(s, forecast),
          const SizedBox(width: 4),
          Tooltip(
            message: s.hfPowered,
            child: Icon(Icons.info_outline_rounded, size: 13, color: C.grey),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, size: 18, color: C.slate),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
        ],
      ),
    );
  }

  Widget _bandMenu(S s, PropagationForecast forecast) {
    return PopupMenuButton<String>(
      initialValue: _band,
      tooltip: s.hfBand,
      onSelected: (v) => setState(() => _band = v),
      offset: const Offset(0, 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        for (final b in PropagationForecast.bandNames)
          PopupMenuItem(
            value: b,
            height: 36,
            child: Text(forecast.withBand(b).bandLabel, style: ts(12)),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: C.bgSoft,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              forecast.bandLabel,
              style: ts(10.5, c: C.slate, w: FontWeight.w600),
            ),
            const SizedBox(width: 1),
            Icon(Icons.arrow_drop_down_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

  Widget _controls(S s, PropagationForecast forecast, DateTime at) {
    final local = at.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _togglePlay,
                icon: Icon(
                  _timer == null
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  size: 18,
                  color: C.blue,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: C.blue,
                    thumbColor: C.blue,
                    inactiveTrackColor: C.border,
                    overlayColor: C.blue.withValues(alpha: 0.12),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5.5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 11,
                    ),
                  ),
                  child: Slider(
                    value: _hour.toDouble(),
                    min: 0,
                    max: 24,
                    divisions: 24,
                    label: '+${_hour}h',
                    onChanged: (v) {
                      _stopPlay();
                      setState(() => _hour = v.round());
                    },
                  ),
                ),
              ),
              Text(
                '$hh:$mm',
                style: ts(11, c: C.ink, w: FontWeight.w700),
              ),
              if (_hour > 0) ...[
                const SizedBox(width: 2),
                Text(
                  '+${_hour}h',
                  style: ts(9, c: C.grey, w: FontWeight.w600),
                ),
              ],
              const SizedBox(width: 4),
            ],
          ),
          Row(
            children: [
              if (forecast.hasData) ...[
                _qualityPill(s, forecast.dayQuality, Icons.wb_sunny_rounded),
                const SizedBox(width: 4),
                _qualityPill(s, forecast.nightQuality, Icons.nightlight_round),
                const SizedBox(width: 6),
                _graylineLegend(s),
              ] else ...[
                Expanded(
                  child: Text(
                    s.hfNoData,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(9.5, c: C.orange),
                  ),
                ),
                _graylineLegend(s),
                IconButton(
                  onPressed: () {
                    final repo = _hf;
                    if (repo != null) unawaited(repo.load(force: true));
                  },
                  icon: Icon(Icons.refresh_rounded, size: 15, color: C.blue),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            s.hfPowered,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(8, c: C.grey),
          ),
        ],
      ),
    );
  }

  Widget _qualityPill(S s, HfQuality q, IconData icon) {
    final c = hfQualityColor(q);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: c.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: c),
          const SizedBox(width: 2),
          Text(
            hfQualityLabel(q, s),
            style: ts(9.5, c: c, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _graylineLegend(S s) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: C.orange.withValues(alpha: 0.45),
            border: Border.all(color: C.orange.withValues(alpha: 0.8)),
          ),
        ),
        const SizedBox(width: 3),
        Text(
          s.propagationGrayline,
          style: ts(9.5, c: C.orange, w: FontWeight.w600),
        ),
      ],
    );
  }
}
