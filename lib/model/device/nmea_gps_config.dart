class NmeaGpsStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';

  static const String silent = 'silent';

  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

class NmeaGpsConfig {
  bool strictChecksum;

  bool autoReconnect;

  NmeaGpsConfig({
    this.strictChecksum = true,
    this.autoReconnect = true,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'strictChecksum': strictChecksum,
        'autoReconnect': autoReconnect,
      };

  static NmeaGpsConfig fromJson(Object? j) {
    final c = NmeaGpsConfig();
    if (j is! Map) return c;
    if (j['strictChecksum'] is bool) {
      c.strictChecksum = j['strictChecksum'] as bool;
    }
    if (j['autoReconnect'] is bool) c.autoReconnect = j['autoReconnect'] as bool;
    return c;
  }
}
