library;

import 'dart:ui' show Color;

enum StrategyKind { point, line, circle, rally }

class StrategyItem {
  final String id;

  final StrategyKind kind;

  final String owner;

  final String groupCall;

  final int updatedAt;

  final double lat, lng;

  final int radiusM;

  final List<(double, double)> path;

  final String label;

  final int colorIndex;

  const StrategyItem({
    required this.id,
    required this.kind,
    required this.owner,
    required this.groupCall,
    required this.updatedAt,
    required this.lat,
    required this.lng,
    this.radiusM = 0,
    this.path = const [],
    this.label = '',
    this.colorIndex = -1,
  });

  String get key => '$groupCall|$id';

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.index,
    'owner': owner,
    'groupCall': groupCall,
    'updatedAt': updatedAt,
    'lat': lat,
    'lng': lng,
    if (radiusM > 0) 'radiusM': radiusM,
    if (path.isNotEmpty)
      'path': path.map((p) => [p.$1, p.$2]).toList(),
    if (label.isNotEmpty) 'label': label,
    if (colorIndex >= 0) 'colorIndex': colorIndex,
  };

  factory StrategyItem.fromJson(Map<String, dynamic> j) {
    final rawPath = (j['path'] as List?) ?? const [];
    return StrategyItem(
      id: j['id'] as String,
      kind: StrategyKind.values[j['kind'] as int],
      owner: (j['owner'] as String).toUpperCase(),
      groupCall: (j['groupCall'] as String).toUpperCase(),
      updatedAt: j['updatedAt'] as int,
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
      radiusM: (j['radiusM'] as num?)?.toInt() ?? 0,
      path: rawPath
          .map(
            (p) => (
              ((p as List)[0] as num).toDouble(),
              ((p as List)[1] as num).toDouble(),
            ),
          )
          .toList(),
      label: j['label'] as String? ?? '',
      colorIndex: (j['colorIndex'] as num?)?.toInt() ?? -1,
    );
  }

  Color get color => StrategyProto.colorAt(colorIndex);
}

class StrategyFrame {
  final String op;

  final String id;

  final double lat, lng;
  final int radiusM;
  final List<(double, double)> path;
  final String label;

  final int colorIndex;

  final int partIndex, partTotal;

  const StrategyFrame({
    required this.op,
    this.id = '',
    this.lat = 0,
    this.lng = 0,
    this.radiusM = 0,
    this.path = const [],
    this.label = '',
    this.colorIndex = -1,
    this.partIndex = 1,
    this.partTotal = 1,
  });

  StrategyKind? get kind => switch (op) {
    'P' => StrategyKind.point,
    'L' => StrategyKind.line,
    'C' => StrategyKind.circle,
    'R' => StrategyKind.rally,
    _ => null,
  };
}

class StrategyProto {
  StrategyProto._();
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _idRe = RegExp(r'^[A-Za-z0-9]+$');
  static final RegExp _locLabelBadRe = RegExp(r'[^A-Za-z0-9:\- ]');
  static final RegExp _wsRe = RegExp(r'\s+');
  static final RegExp _labelBreakRe = RegExp(r'[\r\n:]');
  static final RegExp _digitRe = RegExp(r'^\d$');

  static const String version = '1';

  static const int maxFrameLen = 67;

  static const int maxLabelLen = 8;

  static const int maxRadiusM = 50000;

  static const int maxParts = 40;

  static const List<String> ops = ['P', 'L', 'C', 'R', 'D', 'X', 'S', 'Q'];

  static const List<Color> palette = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
  ];

  static Color colorAt(int index) =>
      index >= 0 && index < palette.length ? palette[index] : palette.first;

  static int _normColorIndex(int index) =>
      index >= 0 && index < palette.length ? index : -1;

  static String makeId(String call, int seq) {
    final base = call.toUpperCase().replaceAll(_baseSuffixRe, '');
    final tail = base.length <= 3 ? base : base.substring(base.length - 3);
    return '$tail$seq';
  }

  static bool validId(String id) =>
      id.isNotEmpty &&
      id.length <= 6 &&
      _idRe.hasMatch(id);


  static String _fmtCoord(double v) => v.toStringAsFixed(5);

  static List<String> encode(StrategyItem it) {
    final head = '\$M$version ${_opOf(it.kind)} ${it.id}';
    switch (it.kind) {
      case StrategyKind.point:
      case StrategyKind.rally:
        final p = '${_fmtCoord(it.lat)},${_fmtCoord(it.lng)}';
        final label = _normLabel(it.label);
        final a = label.isEmpty ? '$head $p' : '$head $p $label';
        if (a.length <= maxFrameLen) return [a];
        final b = '$head $p';
        return b.length <= maxFrameLen ? [b] : const [];
      case StrategyKind.circle:
        final ci = _normColorIndex(it.colorIndex);
        final core =
            '${_fmtCoord(it.lat)},${_fmtCoord(it.lng)},${it.radiusM}'
            '${ci >= 0 ? ',$ci' : ''}';
        final label = _normLabel(it.label);
        final a = label.isEmpty ? '$head $core' : '$head $core $label';
        if (a.length <= maxFrameLen) return [a];
        final b = '$head $core';
        return b.length <= maxFrameLen ? [b] : const [];
      case StrategyKind.line:
        return _encodeLine(head, it.path, _normColorIndex(it.colorIndex));
    }
  }

  static String _opOf(StrategyKind k) => switch (k) {
    StrategyKind.point => 'P',
    StrategyKind.line => 'L',
    StrategyKind.circle => 'C',
    StrategyKind.rally => 'R',
  };

  static const int maxStationLabelLen = 12;

  static String encodeLocation(
    String id,
    double lat,
    double lng, {
    String label = '',
  }) {
    final head = '\$M$version Q ${id.toUpperCase()} '
        '${_fmtCoord(lat)},${_fmtCoord(lng)}';
    final clean = _normLocLabel(label);
    final withLabel = clean.isEmpty ? head : '$head $clean';
    return withLabel.length <= maxFrameLen ? withLabel : head;
  }

  static bool validLocation(StrategyFrame f) =>
      _inRange(f.lat, f.lng);

  static String _normLocLabel(String s) {
    var t = s.replaceAll(_locLabelBadRe, ' ').trim();
    t = t.replaceAll(_wsRe, ' ');
    if (t.length > maxStationLabelLen) {
      t = t.substring(0, maxStationLabelLen);
    }
    return t;
  }

  static String _normLabel(String s) {
    var t = s.replaceAll(_labelBreakRe, ' ').trim();
    if (t.runes.length > maxLabelLen) {
      t = String.fromCharCodes(t.runes.take(maxLabelLen));
    }
    return t;
  }

  static List<String> _encodeLine(
    String head,
    List<(double, double)> path,
    int colorIndex,
  ) {
    if (path.isEmpty) return const [];
    final h = colorIndex >= 0 ? '$head $colorIndex' : head;
    if (path.length == 1) {
      final f = '$h ${_fmtCoord(path[0].$1)},${_fmtCoord(path[0].$2)}';
      return f.length <= maxFrameLen ? [f] : const [];
    }
    final coords = path
        .map((p) => '${_fmtCoord(p.$1)},${_fmtCoord(p.$2)}')
        .toList();

    final one = '$h ${coords.join(';')}';
    if (one.length <= maxFrameLen) return [one];

    final budget = maxFrameLen - h.length - 1 - 8;
    final chunks = <List<String>>[];
    var cur = <String>[];
    var curLen = 0;
    for (final c in coords) {
      final add = (cur.isEmpty ? 0 : 1) + c.length;
      if (cur.isNotEmpty && curLen + add > budget) {
        chunks.add(cur);
        cur = <String>[];
        curLen = 0;
      }
      if (cur.isNotEmpty) curLen += 1;
      cur.add(c);
      curLen += c.length;
    }
    if (cur.isNotEmpty) chunks.add(cur);

    if (chunks.length > maxParts) return const [];
    final out = <String>[];
    for (var i = 0; i < chunks.length; i++) {
      final frame =
          '$h ${i + 1}/${chunks.length} ${chunks[i].join(';')}';
      if (frame.length > maxFrameLen) return const [];
      out.add(frame);
    }
    return out;
  }


  static StrategyFrame? parse(String raw) {
    final text = raw.trim();
    if (!text.startsWith('\$M')) return null;
    final parts = text.split(_wsRe);
    if (parts.length < 2) return null;
    final tag = parts[0];
    if (tag.length < 3 || tag.substring(2) != version) return null;
    final op = parts[1].toUpperCase();
    if (!ops.contains(op)) return null;
    final rest = parts.skip(2).toList();

    if (op == 'X' || op == 'S') return StrategyFrame(op: op);

    if (rest.isEmpty) return null;
    final id = rest[0].toUpperCase();
    if (!validId(id)) return null;
    final payload = rest.skip(1).toList();

    switch (op) {
      case 'D':
        return StrategyFrame(op: op, id: id);
      case 'Q':
        if (payload.isEmpty) return null;
        final ll = _parseLatLng(payload[0]);
        if (ll == null || !_inRange(ll.$1, ll.$2)) return null;
        return StrategyFrame(
          op: op,
          id: id,
          lat: ll.$1,
          lng: ll.$2,
          label: _joinLabel(payload, 1),
        );
      case 'P':
      case 'R':
        if (payload.isEmpty) return null;
        final ll = _parseLatLng(payload[0]);
        if (ll == null) return null;
        return StrategyFrame(
          op: op,
          id: id,
          lat: ll.$1,
          lng: ll.$2,
          label: _joinLabel(payload, 1),
        );
      case 'C':
        if (payload.isEmpty) return null;
        final segs = payload[0].split(',');
        if (segs.length < 3) return null;
        final lat = double.tryParse(segs[0]);
        final lng = double.tryParse(segs[1]);
        final r = int.tryParse(segs[2]);
        if (lat == null || lng == null || r == null) return null;
        final ci = segs.length >= 4 ? (int.tryParse(segs[3]) ?? -1) : -1;
        if (!_inRange(lat, lng) || r <= 0 || r > maxRadiusM) return null;
        return StrategyFrame(
          op: op,
          id: id,
          lat: lat,
          lng: lng,
          radiusM: r,
          label: _joinLabel(payload, 1),
          colorIndex: _normColorIndex(ci),
        );
      case 'L':
        if (payload.isEmpty) return null;
        var rest = payload;
        var ci = -1;
        if (_digitRe.hasMatch(rest[0])) {
          ci = int.tryParse(rest[0]) ?? -1;
          rest = rest.skip(1).toList();
          if (rest.isEmpty) return null;
        }
        var idx = 1, total = 1, ptsToken = rest[0];
        final slash = rest[0].split('/');
        if (slash.length == 2) {
          final i = int.tryParse(slash[0]);
          final n = int.tryParse(slash[1]);
          if (i != null && n != null && i >= 1 && n >= 1 && i <= n) {
            idx = i;
            total = n;
            if (rest.length < 2) return null;
            ptsToken = rest[1];
          }
        }
        if (total > maxParts) return null;
        final pts = <(double, double)>[];
        for (final s in ptsToken.split(';')) {
          final ll = _parseLatLng(s);
          if (ll == null) return null;
          pts.add(ll);
        }
        if (pts.isEmpty) return null;
        return StrategyFrame(
          op: op,
          id: id,
          path: pts,
          colorIndex: _normColorIndex(ci),
          partIndex: idx,
          partTotal: total,
        );
      default:
        return null;
    }
  }

  static (double, double)? _parseLatLng(String s) {
    final segs = s.split(',');
    if (segs.length != 2) return null;
    final lat = double.tryParse(segs[0]);
    final lng = double.tryParse(segs[1]);
    if (lat == null || lng == null) return null;
    if (!_inRange(lat, lng)) return null;
    return (lat, lng);
  }

  static bool _inRange(double lat, double lng) =>
      lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;

  static String _joinLabel(List<String> tokens, int from) =>
      from >= tokens.length ? '' : _normLabel(tokens.skip(from).join(' '));
}
