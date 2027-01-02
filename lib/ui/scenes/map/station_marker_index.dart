import 'dart:ui' show Offset;

import '../../../model/station.dart';
import '../../../utils/coord.dart';
import '../../../utils/map_math.dart';
import 'map_viewport.dart';

class ProjectedStation {
  final Station station;
  final double wx0;
  final double wy0;
  final int lastHeardMs;
  final bool favorite;
  final double lat;
  final double lng;

  const ProjectedStation(
    this.station,
    this.wx0,
    this.wy0, {
    required this.lastHeardMs,
    required this.favorite,
    required this.lat,
    required this.lng,
  });
}

class PlacedStation {
  final Station station;
  final Offset position;
  final int copy;

  const PlacedStation(this.station, this.position, this.copy);
}

List<Station> capVisibleStations(
  Iterable<Station> inViewport, {
  String? selectedCall,
  int limit = 900,
}) {
  final list = inViewport.toList();
  if (list.length <= limit) return list;
  final ordered = list
    ..sort((a, b) {
      final aSel = selectedCall != null && a.call == selectedCall;
      final bSel = selectedCall != null && b.call == selectedCall;
      if (aSel != bSel) return aSel ? -1 : 1;
      if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
      return b.lastHeard.compareTo(a.lastHeard);
    });
  return ordered.sublist(0, limit);
}

class StationMarkerIndex {
  static const int _gridCells = 256;
  static const int _maxGridScanCells = 256;

  List<Station>? _source;
  MapType? _mapType;
  List<ProjectedStation> _ordered = const [];
  final Map<String, int> _orderedIdxByCall = {};
  final Map<int, List<int>> _cells = {};

  bool get hasData => _source != null;

  static int _cellKey(int gx, int gy) =>
      ((gx & 0x3FFFFFF) << 26) | (gy & 0x3FFFFFF);

  void _rebuildSpatialIndex() {
    _orderedIdxByCall.clear();
    _cells.clear();
    final wrap = _mapType != null && !isBaiduMapType(_mapType!);
    for (var i = 0; i < _ordered.length; i++) {
      final ps = _ordered[i];
      _orderedIdxByCall.putIfAbsent(ps.station.call, () => i);
      if (!ps.wx0.isFinite || !ps.wy0.isFinite) continue;
      final gx = ps.wx0.floor();
      final wx = wrap ? ((gx % _gridCells) + _gridCells) % _gridCells : gx;
      final key = _cellKey(wx, ps.wy0.floor());
      (_cells[key] ??= <int>[]).add(i);
    }
  }

  bool needsSync(List<Station> stations, MapType mapType) {
    if (!identical(stations, _source) || mapType != _mapType) return true;
    for (final ps in _ordered) {
      final s = ps.station;
      if (s.lastHeard.millisecondsSinceEpoch != ps.lastHeardMs ||
          s.favorite != ps.favorite ||
          s.lat != ps.lat ||
          s.lng != ps.lng) {
        return true;
      }
    }
    return false;
  }

  void sync(List<Station> stations, MapType mapType) {
    final isGcj = isGcjMapType(mapType);
    final proj = projectionFor(mapType);
    if (identical(stations, _source) && mapType == _mapType) {
      var movedAny = false;
      var orderChanged = false;
      for (var i = 0; i < _ordered.length; i++) {
        final ps = _ordered[i];
        final s = ps.station;
        final heardMs = s.lastHeard.millisecondsSinceEpoch;
        final moved = s.lat != ps.lat || s.lng != ps.lng;
        final metaChanged = heardMs != ps.lastHeardMs || s.favorite != ps.favorite;
        if (!moved && !metaChanged) continue;
        if (metaChanged) orderChanged = true;
        if (moved) {
          movedAny = true;
          _ordered[i] = _project(s, isGcj, proj);
        } else {
          _ordered[i] = ProjectedStation(
            s,
            ps.wx0,
            ps.wy0,
            lastHeardMs: heardMs,
            favorite: s.favorite,
            lat: s.lat,
            lng: s.lng,
          );
        }
      }
      if (orderChanged) {
        _ordered.sort(_compareProjected);
      }
      if (movedAny || orderChanged) {
        _rebuildSpatialIndex();
      }
      return;
    }
    final reusePrev = mapType == _mapType;
    final prevOrdered = _ordered;
    _source = stations;
    _mapType = mapType;
    final projected = <ProjectedStation>[];
    for (final s in stations) {
      final prevIdx = reusePrev ? _orderedIdxByCall[s.call] : null;
      final prev = prevIdx != null ? prevOrdered[prevIdx] : null;
      if (prev != null && prev.lat == s.lat && prev.lng == s.lng) {
        final heardMs = s.lastHeard.millisecondsSinceEpoch;
        if (identical(prev.station, s) &&
            prev.lastHeardMs == heardMs &&
            prev.favorite == s.favorite) {
          projected.add(prev);
        } else {
          projected.add(
            ProjectedStation(
              s,
              prev.wx0,
              prev.wy0,
              lastHeardMs: heardMs,
              favorite: s.favorite,
              lat: s.lat,
              lng: s.lng,
            ),
          );
        }
      } else {
        projected.add(_project(s, isGcj, proj));
      }
    }
    projected.sort(_compareProjected);
    _ordered = projected;
    _rebuildSpatialIndex();
  }

  static int _compareProjected(ProjectedStation a, ProjectedStation b) {
    if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
    return b.lastHeardMs.compareTo(a.lastHeardMs);
  }

  static ProjectedStation _project(
    Station s,
    bool isGcj,
    MapProjection proj,
  ) {
    final g = isGcj ? Gcj.wgsToGcj(s.lat, s.lng) : (s.lat, s.lng);
    final p = proj.latLngToPx(g.$1, g.$2, 0);
    return ProjectedStation(
      s,
      p.dx,
      p.dy,
      lastHeardMs: s.lastHeard.millisecondsSinceEpoch,
      favorite: s.favorite,
      lat: s.lat,
      lng: s.lng,
    );
  }

  List<PlacedStation> queryViewport(
    MapTransform transform, {
    String? selectedCall,
    int limit = 900,
    double margin = 60.0,
  }) {
    final scale = transform.scale;
    final originX = transform.originX;
    final originY = transform.originY;
    final width = transform.size.width;
    final height = transform.size.height;
    final worldW = transform.wrapWorld ? transform.worldWidthPx : 0.0;
    final out = <PlacedStation>[];
    final selectedCopies = <PlacedStation>[];
    var count = 0;

    final minX = (-margin - originX) / scale;
    final maxX = (width + margin - originX) / scale;
    final minY = (-margin - originY) / scale;
    final maxY = (height + margin - originY) / scale;
    final finiteBounds =
        minX.isFinite && maxX.isFinite && minY.isFinite && maxY.isFinite;
    final gx0 = finiteBounds ? minX.floor() : 0;
    final gx1 = finiteBounds ? maxX.floor() : 0;
    final gy0 = finiteBounds ? minY.floor() : 0;
    final gy1 = finiteBounds ? maxY.floor() : 0;
    final gxEnd =
        worldW > 0 && gx1 - gx0 >= _gridCells ? gx0 + _gridCells - 1 : gx1;
    final xSpan = gxEnd - gx0 + 1;
    final ySpan = gy1 - gy0 + 1;

    if (finiteBounds && xSpan > 0 && ySpan > 0 && xSpan * ySpan <= _maxGridScanCells) {
      final selectedIdx =
          selectedCall == null ? -1 : (_orderedIdxByCall[selectedCall] ?? -1);
      final candidates = <int>[];
      for (var gx = gx0; gx <= gxEnd; gx++) {
        final wx = worldW > 0
            ? ((gx % _gridCells) + _gridCells) % _gridCells
            : gx;
        for (var gy = gy0; gy <= gy1; gy++) {
          final bucket = _cells[_cellKey(wx, gy)];
          if (bucket == null) continue;
          for (final idx in bucket) {
            if (idx != selectedIdx) candidates.add(idx);
          }
        }
      }
      candidates.sort();
      for (final idx in candidates) {
        if (count >= limit) break;
        if (_placeProjected(
          _ordered[idx],
          scale,
          originX,
          originY,
          width,
          height,
          worldW,
          margin,
          out,
        )) {
          count++;
        }
      }
      if (selectedIdx >= 0) {
        _placeProjected(
          _ordered[selectedIdx],
          scale,
          originX,
          originY,
          width,
          height,
          worldW,
          margin,
          selectedCopies,
        );
      }
    } else {
      for (final ps in _ordered) {
        final s = ps.station;
        final isSel = selectedCall != null && s.call == selectedCall;
        if (!isSel && count >= limit) {
          if (selectedCall == null || selectedCopies.isNotEmpty) break;
          continue;
        }
        if (isSel) {
          _placeProjected(
            ps,
            scale,
            originX,
            originY,
            width,
            height,
            worldW,
            margin,
            selectedCopies,
          );
          continue;
        }
        if (_placeProjected(
          ps,
          scale,
          originX,
          originY,
          width,
          height,
          worldW,
          margin,
          out,
        )) {
          count++;
        }
      }
    }

    if (selectedCopies.isNotEmpty) {
      if (count >= limit && out.isNotEmpty) {
        final lastCall = out.last.station.call;
        while (out.isNotEmpty && out.last.station.call == lastCall) {
          out.removeLast();
        }
      }
      out.addAll(selectedCopies);
    }
    return out;
  }

  static bool _placeProjected(
    ProjectedStation ps,
    double scale,
    double originX,
    double originY,
    double width,
    double height,
    double worldW,
    double margin,
    List<PlacedStation> target,
  ) {
    final y = ps.wy0 * scale + originY;
    if (y < -margin || y > height + margin) return false;
    final x0 = ps.wx0 * scale + originX;
    final int k0;
    final int k1;
    if (worldW > 0) {
      final r = worldCopyRange(x0, -margin, width + margin, worldW);
      k0 = r.$1;
      k1 = r.$2;
      if (k0 > k1) return false;
    } else {
      if (x0 < -margin || x0 > width + margin) return false;
      k0 = 0;
      k1 = 0;
    }
    final s = ps.station;
    for (var k = k0; k <= k1; k++) {
      target.add(PlacedStation(s, Offset(x0 + k * worldW, y), k));
    }
    return true;
  }
}
