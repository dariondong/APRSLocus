import 'dart:convert';

class BoxStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

const String kBoxMaskedValue = '***';

class BoxLineSplitter {
  BoxLineSplitter({this.maxBuffer = 512});

  final int maxBuffer;

  final List<int> _buf = <int>[];

  int overflows = 0;

  List<String> feed(List<int> bytes) {
    final out = <String>[];
    for (final b in bytes) {
      if (b == 0x0A || b == 0x0D) {
        if (_buf.isNotEmpty) {
          out.add(_decode(_buf));
          _buf.clear();
        }
        continue;
      }
      _buf.add(b);
      if (_buf.length > maxBuffer) {
        _buf.clear();
        overflows++;
      }
    }
    return out;
  }

  void reset() => _buf.clear();

  static String _decode(List<int> bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return String.fromCharCodes(bytes);
    }
  }
}

class BoxConfig {
  bool enabled;

  bool autoReconnect;

  bool feedPos;

  bool pushStatus;

  int baud;

  String mode;

  BoxConfig({
    this.enabled = false,
    this.autoReconnect = true,
    this.feedPos = false,
    this.pushStatus = true,
    this.baud = 115200,
    this.mode = 'auto',
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'enabled': enabled,
    'autoReconnect': autoReconnect,
    'feedPos': feedPos,
    'pushStatus': pushStatus,
    'baud': baud,
    'mode': mode,
  };

  static BoxConfig fromJson(Object? j) {
    final c = BoxConfig();
    if (j is! Map) return c;
    if (j['enabled'] is bool) c.enabled = j['enabled'] as bool;
    if (j['autoReconnect'] is bool)
      c.autoReconnect = j['autoReconnect'] as bool;
    if (j['feedPos'] is bool) c.feedPos = j['feedPos'] as bool;
    if (j['pushStatus'] is bool) c.pushStatus = j['pushStatus'] as bool;
    if (j['baud'] is int) c.baud = j['baud'] as int;
    if (j['mode'] is String) c.mode = j['mode'] as String;
    return c;
  }
}

const List<String> kBoxAiPassportCfgKeys = <String>[
  'bright',
  'beep_vol',
  'page_near',
  'page_evt',
];

bool boxCfgLooksAiPassport(Map<String, String> cfg) =>
    kBoxAiPassportCfgKeys.every(cfg.containsKey);

bool boxCardMode(String mode, Map<String, String> cfg) {
  if (mode == 'card') return true;
  if (mode == 'generic') return false;
  return boxCfgLooksAiPassport(cfg);
}

class BoxNearRow {
  final String call;
  final int distM;
  final int brg;
  final int ageSec;
  final String comment;

  const BoxNearRow({
    required this.call,
    required this.distM,
    this.brg = -1,
    this.ageSec = -1,
    this.comment = '',
  });
}
