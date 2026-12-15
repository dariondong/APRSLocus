import 'k10_history.dart';

class K10Config {
  bool enabled;

  bool autoReconnect;
  K10HistoryWindow historyWindow = K10HistoryWindow.off;

  K10Config({this.enabled = false, this.autoReconnect = true});

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'autoReconnect': autoReconnect,
    'historyMinutes': historyWindow.minutes,
  };

  static K10Config fromJson(Object? j) {
    final c = K10Config();
    if (j is! Map) return c;
    if (j['enabled'] is bool) c.enabled = j['enabled'] as bool;
    if (j['autoReconnect'] is bool) {
      c.autoReconnect = j['autoReconnect'] as bool;
    }
    c.historyWindow = K10HistoryWindow.values.firstWhere(
      (window) => window.minutes == j['historyMinutes'],
      orElse: () => K10HistoryWindow.off,
    );
    return c;
  }
}

class K10Status {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}
