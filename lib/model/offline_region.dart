import '../utils/map_math.dart';

enum OfflineStatus { pending, running, paused, done, canceled, failed }

extension OfflineStatusX on OfflineStatus {
  String get key => name;

  bool get active => this == OfflineStatus.running || this == OfflineStatus.paused;

  bool get resumable =>
      this == OfflineStatus.pending ||
      this == OfflineStatus.paused ||
      this == OfflineStatus.canceled ||
      this == OfflineStatus.failed;

  static OfflineStatus parse(String s) => OfflineStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => OfflineStatus.pending,
      );
}

class OfflineRegion {
  final String id;
  String name;

  final String mapType;

  final GeoBounds bounds;

  final int minZoom, maxZoom;
  final DateTime createdAt;

  DateTime updatedAt;

  int total;
  int done;
  int bytes;
  int failed;

  String error;

  OfflineStatus status;

  OfflineRegion({
    required this.id,
    required this.name,
    required this.mapType,
    required this.bounds,
    required this.minZoom,
    required this.maxZoom,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.total = 0,
    this.done = 0,
    this.bytes = 0,
    this.failed = 0,
    this.error = '',
    this.status = OfflineStatus.pending,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  MapType get type => mapTypeByName(mapType);

  GeoBounds get tileSpaceBounds {
    if (isBaiduMapType(type)) return bounds.toBd09();
    return isGcjMapType(type) ? bounds.toGcj() : bounds;
  }

  MapProjection get tileProjection => projectionFor(type);

  int get tileCount =>
      countTilesIn(tileSpaceBounds, minZoom, maxZoom, tileProjection);

  double get progress => total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);

  int get sizeBytes =>
      bytes > 0 ? bytes : (total > 0 ? total : tileCount) * kTileBytesEstimate;

  bool get finished => status == OfflineStatus.done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mapType': mapType,
        'bounds': bounds.toJson(),
        'minZoom': minZoom,
        'maxZoom': maxZoom,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'total': total,
        'done': done,
        'bytes': bytes,
        'failed': failed,
        'error': error,
        'status': status.name,
      };

  static OfflineRegion fromJson(Map<String, dynamic> j) {
    final status = OfflineStatusX.parse('${j['status']}');
    return OfflineRegion(
      id: '${j['id']}',
      name: '${j['name']}',
      mapType: '${j['mapType']}',
      bounds: GeoBounds.fromJson((j['bounds'] as Map).cast<String, dynamic>()),
      minZoom: (j['minZoom'] as num).toInt(),
      maxZoom: (j['maxZoom'] as num).toInt(),
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
      updatedAt: DateTime.tryParse('${j['updatedAt']}') ?? DateTime.now(),
      total: (j['total'] as num?)?.toInt() ?? 0,
      done: (j['done'] as num?)?.toInt() ?? 0,
      bytes: (j['bytes'] as num?)?.toInt() ?? 0,
      failed: (j['failed'] as num?)?.toInt() ?? 0,
      error: '${j['error'] ?? ''}',
      status: status == OfflineStatus.running ? OfflineStatus.paused : status,
    );
  }
}
