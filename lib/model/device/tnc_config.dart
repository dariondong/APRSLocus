import '../../domain/radio/tnc_framing.dart';

class TncConfig {
  TncFramingMode framing;

  String toCall;

  int txDelayMs;

  int txTailMs;

  int persistence;

  int slotTimeMs;

  bool fullDuplex;

  int channel;

  int maxFrame;

  String path;

  bool autoAck;

  bool rfBeacon;

  int hardwareCmd;

  int hardwareVal;

  bool autoReconnect;

  String initString;

  int initDelayMs;

  bool pushKissParams;

  int serialBaud;

  String txSerialId;

  TncConfig({
    this.framing = TncFramingMode.kiss,
    this.toCall = 'APALOC',
    this.txDelayMs = 300,
    this.txTailMs = 50,
    this.persistence = 63,
    this.slotTimeMs = 100,
    this.fullDuplex = false,
    this.channel = 0,
    this.maxFrame = 330,
    this.path = 'WIDE1-1,WIDE2-1',
    this.autoAck = true,
    this.rfBeacon = false,
    this.hardwareCmd = -1,
    this.hardwareVal = 0,
    this.autoReconnect = true,
    this.initString = '',
    this.initDelayMs = 300,
    this.pushKissParams = false,
    this.serialBaud = 9600,
    this.txSerialId = '',
  });

  static int msToKiss(int ms) => (ms / 10).round().clamp(0, 255);

  static int kissToMs(int v) => v.clamp(0, 255) * 10;

  Map<String, dynamic> toJson() => {
        'framing': framing.wireName,
        'toCall': toCall,
        'txDelayMs': txDelayMs,
        'txTailMs': txTailMs,
        'persistence': persistence,
        'slotTimeMs': slotTimeMs,
        'fullDuplex': fullDuplex,
        'channel': channel,
        'maxFrame': maxFrame,
        'path': path,
        'autoAck': autoAck,
        'rfBeacon': rfBeacon,
        'hardwareCmd': hardwareCmd,
        'hardwareVal': hardwareVal,
        'autoReconnect': autoReconnect,
        'initString': initString,
        'initDelayMs': initDelayMs,
        'pushKissParams': pushKissParams,
        'serialBaud': serialBaud,
        'txSerialId': txSerialId,
      };

  static TncConfig fromJson(Object? j) {
    final c = TncConfig();
    if (j is! Map) return c;
    int i(String k, int fb) => (j[k] as num?)?.toInt() ?? fb;
    bool b(String k, bool fb) => j[k] is bool ? j[k] as bool : fb;
    String s(String k, String fb) => j[k]?.toString() ?? fb;
    var framing = TncFramingMode.fromWire(j['framing']);
    if (framing == TncFramingMode.uvK10) framing = TncFramingMode.kiss;
    return TncConfig(
      framing: framing,
      toCall: s('toCall', c.toCall),
      txDelayMs: i('txDelayMs', c.txDelayMs),
      txTailMs: i('txTailMs', c.txTailMs),
      persistence: i('persistence', c.persistence).clamp(0, 255),
      slotTimeMs: i('slotTimeMs', c.slotTimeMs),
      fullDuplex: b('fullDuplex', c.fullDuplex),
      channel: i('channel', c.channel).clamp(0, 15),
      maxFrame: i('maxFrame', c.maxFrame).clamp(0, 2048),
      path: s('path', c.path),
      autoAck: b('autoAck', c.autoAck),
      rfBeacon: b('rfBeacon', c.rfBeacon),
      hardwareCmd: i('hardwareCmd', -1),
      hardwareVal: i('hardwareVal', 0).clamp(0, 255),
      autoReconnect: b('autoReconnect', c.autoReconnect),
      initString: s('initString', ''),
      initDelayMs: i('initDelayMs', c.initDelayMs).clamp(0, 5000),
      pushKissParams: b('pushKissParams', c.pushKissParams),
      serialBaud: i('serialBaud', c.serialBaud).clamp(1200, 1000000),
      txSerialId: j['txSerialId']?.toString() ?? c.txSerialId,
    );
  }
}

class TncStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String noPermission = 'no-permission';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}
