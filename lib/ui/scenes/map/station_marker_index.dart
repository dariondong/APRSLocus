import 'dart:ui' show Offset;

import '../../../model/station.dart';
import '../../../utils/coord.dart';
import '../../../utils/map_math.dart';
import 'map_viewport.dart';

class ProjectedStation {
  final Station station;
  final double wx0;
  final double wy0;

  const ProjectedStation(this.station, this.wx0, this.wy0);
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
  List<Station>? _source;
  MapType? _mapType;
  List<ProjectedStation> _ordered = const [];

  void sync(List<Station> stations, MapType mapType) {
    if (identical(stations, _source) && mapType == _mapType) return;
    _source = stations;
    _mapType = mapType;
    final sorted = [...stations]
      ..sort((a, b) {
        if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
        return b.lastHeard.compareTo(a.lastHeard);
      });
    final isGcj = isGcjMapType(mapType);
    final proj = projectionFor(mapType);
    _ordered = [
      for (final s in sorted)
        _project(s, isGcj, proj),
    ];
  }

  static ProjectedStation _project(
    Station s,
    bool isGcj,
    MapProjection proj,
  ) {
    final g = isGcj ? Gcj.wgsToGcj(s.lat, s.lng) : (s.lat, s.lng);
    final p = proj.latLngToPx(g.$1, g.$2, 0);
    return ProjectedStation(s, p.dx, p.dy);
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

    for (final ps in _ordered) {
      final s = ps.station;
      final isSel = selectedCall != null && s.call == selectedCall;
      if (!isSel && count >= limit) {
        if (selectedCall == null || selectedCopies.isNotEmpty) break;
        continue;
      }
      final y = ps.wy0 * scale + originY;
      if (y < -margin || y > height + margin) continue;
      final x0 = ps.wx0 * scale + originX;
      final int k0;
      final int k1;
      if (worldW > 0) {
        final r = worldCopyRange(x0, -margin, width + margin, worldW);
        k0 = r.$1;
        k1 = r.$2;
        if (k0 > k1) continue;
      } else {
        if (x0 < -margin || x0 > width + margin) continue;
        k0 = 0;
        k1 = 0;
      }
      if (isSel) {
        for (var k = k0; k <= k1; k++) {
          selectedCopies.add(PlacedStation(s, Offset(x0 + k * worldW, y), k));
        }
        continue;
      }
      for (var k = k0; k <= k1; k++) {
        out.add(PlacedStation(s, Offset(x0 + k * worldW, y), k));
      }
      count++;
    }

    if (selectedCopies.isNotEmpty) {
      if (count >= limit) {
        final lastCall = out.last.station.call;
        while (out.isNotEmpty && out.last.station.call == lastCall) {
          out.removeLast();
        }
      }
      out.addAll(selectedCopies);
    }
    return out;
  }
}
