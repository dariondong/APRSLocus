enum ConsentScope {
  internet('internet'),

  rf('rf'),

  igate('igate');

  const ConsentScope(this.id);

  final String id;

  static ConsentScope? byId(String id) {
    for (final s in ConsentScope.values) {
      if (s.id == id) return s;
    }
    return null;
  }
}

class ConsentEvent {
  const ConsentEvent({
    required this.scope,
    required this.granted,
    required this.at,
    required this.version,
  });

  final ConsentScope scope;
  final bool granted;
  final DateTime at;

  final String version;

  Map<String, Object?> toJson() => {
        'scope': scope.id,
        'granted': granted,
        'at': at.toIso8601String(),
        'version': version,
      };

  static ConsentEvent? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final scope = ConsentScope.byId('${raw['scope'] ?? ''}');
    final at = DateTime.tryParse('${raw['at'] ?? ''}');
    if (scope == null || at == null) return null;
    return ConsentEvent(
      scope: scope,
      granted: raw['granted'] == true,
      at: at,
      version: '${raw['version'] ?? ''}',
    );
  }

  String get stamp {
    String two(int v) => v < 10 ? '0$v' : '$v';
    return '${at.year}-${two(at.month)}-${two(at.day)} '
        '${two(at.hour)}:${two(at.minute)}';
  }
}
