import '../../domain/radio/afsk_codec.dart';
import '../../domain/radio/audio/audio_base.dart';
import '../../domain/radio/icom/icom_lan_settings.dart';

class AudioStatus {
  AudioStatus._();

  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String closed = 'closed';
  static const String error = 'error';
  static const String unsupported = 'unsupported';
  static const String noPermission = 'no-permission';
}

enum AudioSource {
  device('device', '系统声卡（麦克风/喇叭）'),
  icomLan('ic705', 'IC-705 Wi-Fi（局域网直连）');

  const AudioSource(this.wireName, this.label);

  final String wireName;
  final String label;

  static AudioSource fromWire(String? value) => values.firstWhere(
        (s) => s.wireName == value,
        orElse: () => AudioSource.device,
      );
}

class AudioConfig {
  AfskParams afsk;

  String path;

  String toCall;

  int maxFrame;

  bool txEnabled;

  bool rfBeacon;

  bool autoAck;

  bool autoReconnect;

  int csmaWaitMs;

  int outDeviceId;

  int inDeviceId;

  AudioSource source;

  AudioBackend backend;

  bool inputLoopback;

  IcomLanConfig icomLan;

  AudioConfig({
    this.afsk = const AfskParams(),
    this.path = 'WIDE1-1,WIDE2-1',
    this.toCall = 'APALOC',
    this.maxFrame = 330,
    this.txEnabled = true,
    this.rfBeacon = false,
    this.autoAck = true,
    this.autoReconnect = true,
    this.csmaWaitMs = 3000,
    this.outDeviceId = kAudioDeviceDefault,
    this.inDeviceId = kAudioDeviceDefault,
    this.source = AudioSource.device,
    this.backend = AudioBackend.auto,
    this.inputLoopback = false,
    this.icomLan = const IcomLanConfig(host: '', username: '', password: ''),
  });

  Map<String, dynamic> toJson() => {
        'afsk': afsk.toJson(),
        'path': path,
        'toCall': toCall,
        'maxFrame': maxFrame,
        'txEnabled': txEnabled,
        'rfBeacon': rfBeacon,
        'autoAck': autoAck,
        'autoReconnect': autoReconnect,
        'csmaWaitMs': csmaWaitMs,
        'outDeviceId': outDeviceId,
        'inDeviceId': inDeviceId,
        'source': source.wireName,
        'backend': backend.wireName,
        'inputLoopback': inputLoopback,
        'icomLan': icomLan.toJson(),
      };

  static AudioConfig fromJson(Object? j) {
    if (j is! Map) return AudioConfig();
    int i(Object? v, int d) => v is num ? v.toInt() : d;
    bool b(Object? v, bool d) => v is bool ? v : d;
    return AudioConfig(
      afsk: AfskParams.fromJson(j['afsk']),
      path: j['path']?.toString() ?? 'WIDE1-1,WIDE2-1',
      toCall: j['toCall']?.toString() ?? 'APALOC',
      maxFrame: i(j['maxFrame'], 330).clamp(16, 512),
      txEnabled: b(j['txEnabled'], true),
      rfBeacon: b(j['rfBeacon'], false),
      autoAck: b(j['autoAck'], true),
      autoReconnect: b(j['autoReconnect'], true),
      csmaWaitMs: i(j['csmaWaitMs'], 3000).clamp(0, 10000),
      outDeviceId: i(j['outDeviceId'], kAudioDeviceDefault),
      inDeviceId: i(j['inDeviceId'], kAudioDeviceDefault),
      source: AudioSource.fromWire(j['source']?.toString()),
      backend: AudioBackend.fromWire(j['backend']),
      inputLoopback: b(j['inputLoopback'], false),
      icomLan: IcomLanConfig.fromJson(j['icomLan']),
    );
  }
}
