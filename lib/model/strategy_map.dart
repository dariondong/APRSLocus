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
