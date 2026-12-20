class StationFilter {
  final String status;
  final String type;
  final String app;
  final String dev;
  final String model;
  final bool favoriteOnly;

  const StationFilter({
    this.status = 'all',
    this.type = 'all',
    this.app = 'all',
    this.dev = 'all',
    this.model = 'all',
    this.favoriteOnly = false,
  });

  bool get isEmpty =>
      status == 'all' &&
      type == 'all' &&
      app == 'all' &&
      dev == 'all' &&
      model == 'all' &&
      !favoriteOnly;

  String get key =>
      '$status|$type|$app|$dev|$model|fav${favoriteOnly ? 1 : 0}';

  Map<String, dynamic> toJson() => {
        'status': status,
        'type': type,
        'app': app,
        'dev': dev,
        'model': model,
        'favoriteOnly': favoriteOnly,
      };

  static const List<String> statusValues = [
    'all',
    'online',
    'moving',
    'stopped',
    'iss',
  ];
  static const List<String> typeValues = [
    'all',
    'mobile',
    'fixed',
    'infra',
    'wx',
  ];
  static const List<String> appValues = ['all', 'aprslocus'];

  static StationFilter fromJson(Object? raw) {
    if (raw is! Map) return const StationFilter();
    String pick(String k, List<String> allowed) {
      final v = raw[k];
      return v is String && allowed.contains(v) ? v : 'all';
    }

    final fav = raw['favoriteOnly'];
    final dev = raw['dev'];
    final model = raw['model'];
    return StationFilter(
      status: pick('status', statusValues),
      type: pick('type', typeValues),
      app: pick('app', appValues),
      dev: dev is String ? dev : 'all',
      model: model is String ? model : 'all',
      favoriteOnly: fav is bool ? fav : false,
    );
  }

  StationFilter copyWith({
    String? status,
    String? type,
    String? app,
    String? dev,
    String? model,
    bool? favoriteOnly,
  }) =>
      StationFilter(
        status: status ?? this.status,
        type: type ?? this.type,
        app: app ?? this.app,
        dev: dev ?? this.dev,
        model: model ?? this.model,
        favoriteOnly: favoriteOnly ?? this.favoriteOnly,
      );
}
