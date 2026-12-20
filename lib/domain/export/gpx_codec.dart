import '../../model/track_log.dart';


class Gpx {
  Gpx._();

  static const Duration segGap = Duration(minutes: 10);

  static String fileName(String fromDay, String toDay) => fromDay == toDay
      ? 'APRSLocus-$fromDay.gpx'
      : 'APRSLocus-${fromDay}_$toDay.gpx';

  static String encode(List<DayTrack> days, {DateTime? now}) {
    final sorted = List<DayTrack>.from(days)
      ..sort((a, b) => a.day.compareTo(b.day));
    final used = sorted.where((d) => d.points.isNotEmpty).toList();
    final b = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
        '<gpx version="1.1" creator="APRSLocus"'
        ' xmlns="http://www.topografix.com/GPX/1/1"'
        ' xmlns:gpxtpx="http://www.garmin.com/xmlschemas/TrackPointExtension/v1"'
        ' xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"'
        ' xsi:schemaLocation="http://www.topografix.com/GPX/1/1'
        ' http://www.topografix.com/GPX/1/1/gpx.xsd">',
      );

    final from = used.isEmpty ? null : used.first.day;
    final to = used.isEmpty ? null : used.last.day;
    b
      ..writeln('  <metadata>')
      ..writeln('    <name>${_esc(_metaName(from, to))}</name>')
      ..writeln('    <time>${_isoUtc(now ?? DateTime.now())}</time>')
      ..writeln('  </metadata>');

    for (final d in used) {
      b
        ..writeln('  <trk>')
        ..writeln('    <name>${_esc(d.day)}</name>');
      for (final seg in segmentsOf(d.points)) {
        b.writeln('    <trkseg>');
        for (final p in seg) {
          b
            ..writeln('      <trkpt lat="${p.lat.toStringAsFixed(6)}"'
                ' lon="${p.lng.toStringAsFixed(6)}">');
          if (p.alt != null) b.writeln('        <ele>${_m1(p.alt!)}</ele>');
          b.writeln('        <time>${_isoUtc(p.time)}</time>');
          if (p.hr != null && p.hr! > 0) {
            b
              ..writeln('        <extensions>')
              ..writeln('          <gpxtpx:TrackPointExtension>')
              ..writeln('            <gpxtpx:hr>${p.hr}</gpxtpx:hr>')
              ..writeln('          </gpxtpx:TrackPointExtension>')
              ..writeln('        </extensions>');
          }
          b.writeln('      </trkpt>');
        }
        b.writeln('    </trkseg>');
      }
      b.writeln('  </trk>');
    }

    b.writeln('</gpx>');
    return b.toString();
  }

  static List<List<TrackLogPoint>> segmentsOf(List<TrackLogPoint> pts) {
    final out = <List<TrackLogPoint>>[];
    if (pts.isEmpty) return out;
    var cur = <TrackLogPoint>[pts.first];
    for (var i = 1; i < pts.length; i++) {
      final gap = pts[i].time.difference(pts[i - 1].time);
      if (gap.isNegative || gap > segGap) {
        out.add(cur);
        cur = <TrackLogPoint>[pts[i]];
      } else {
        cur.add(pts[i]);
      }
    }
    out.add(cur);
    return out;
  }

  static String _metaName(String? from, String? to) {
    if (from == null || to == null) return 'APRSLocus';
    if (from == to) return 'APRSLocus $from';
    return 'APRSLocus $from to $to';
  }

  static String _isoUtc(DateTime t) {
    final u = t.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}'
        'T${two(u.hour)}:${two(u.minute)}:${two(u.second)}Z';
  }

  static String _m1(double v) => v.toStringAsFixed(1);

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
