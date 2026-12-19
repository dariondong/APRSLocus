import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/audio_device_port.dart';
import 'package:aprslocus/domain/radio/link/ports/audio_link_control_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/audio_link_service.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';

class _Device implements AudioDevicePort {
  @override
  bool connected = false;
  @override
  bool isIcomLan = false;
  @override
  String icomModelId = 'IC-705';
  @override
  String icomHost = '192.168.1.2';
  @override
  int icomControlPort = 50001;
  @override
  String backendName = 'PCM';
  @override
  int sampleRate = 22050;
  @override
  String lastError = 'busy';
  @override
  bool autoReconnect = true;
  @override
  bool rfBeacon = false;

  bool connectResult = true;
  int loadCalls = 0;

  @override
  Future<bool> connect() async {
    connected = connectResult;
    return connectResult;
  }

  @override
  Future<void> disconnect({bool manual = true}) async => connected = false;

  @override
  Future<void> load() async => loadCalls++;
}

class _Controller implements AudioLinkControlPort {
  @override
  bool userDisconnected = false;
  @override
  bool disposed = false;
  @override
  bool usingAudio = true;
  @override
  bool multiSource = false;
  @override
  bool beaconEnabled = false;
  @override
  int reconnectAttempt = 0;

  final up = <String, bool>{};
  final ended = <String>[];
  ConnPhase? lastPhase;
  int flushCalls = 0;
  int reconnectCalls = 0;
  int reconnectIfNeededCalls = 0;

  @override
  bool isSourceEnabled(String src) => src == DeviceSources.audio;

  @override
  void setLinkUp(String src, bool value) => up[src] = value;

  @override
  void setConnecting(bool value) {}

  @override
  void emitSessionEnded(String src) => ended.add(src);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    lastPhase = phase;
  }

  @override
  void noteConnected() {}

  @override
  void flushPendingTx() => flushCalls++;

  @override
  void scheduleReconnect() => reconnectCalls++;

  @override
  void scheduleReconnectIfNeeded() => reconnectIfNeededCalls++;

  @override
  void updateNotification() {}

  @override
  void notifyRx() {}

  @override
  String sourceName(String src) => src;
}

void main() {
  test('connect 音频成功与 IC-705 文案分支', () async {
    final d = _Device()..isIcomLan = true;
    final c = _Controller()..beaconEnabled = true;
    final env = FakeLinkEnvironment();
    final s = AudioLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.connect();
    expect(c.up[DeviceSources.audio], isTrue);
    expect(c.lastPhase, ConnPhase.audioConnected);
    expect(c.flushCalls, 1);
    expect(env.logs.any((l) => l.$3.contains('IC-705 直连链路已建立')), isTrue);
    expect(env.logs.any((l) => l.$1 == LogLevel.warn && l.$3.contains('IC-705模式')),
        isTrue);
  });

  test('connect 失败进入 retryAudio', () async {
    final d = _Device()..connectResult = false;
    final c = _Controller()..reconnectAttempt = 2;
    final env = FakeLinkEnvironment();
    final s = AudioLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    await s.connect();
    expect(c.lastPhase, ConnPhase.retryAudio);
    expect(env.logs.last.$1, LogLevel.error);
    expect(env.logs.last.$3, contains('32 秒后自动重试'));
  });

  test('onClosed 非当前来源且非多源时仅置 down 不改横幅', () {
    final d = _Device();
    final c = _Controller()
      ..usingAudio = false
      ..multiSource = false;
    final env = FakeLinkEnvironment();
    final s = AudioLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    s.onClosed();
    expect(c.ended, [DeviceSources.audio]);
    expect(c.up[DeviceSources.audio], isFalse);
    expect(c.lastPhase, isNull);
    expect(c.reconnectCalls, 0);
  });

  test('onClosed 异常断开触发自动重连', () {
    final d = _Device();
    final c = _Controller();
    final env = FakeLinkEnvironment();
    final s = AudioLinkService(
      device: d,
      controller: c,
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
    s.onClosed();
    expect(c.lastPhase, ConnPhase.linkLostAudio);
    expect(c.reconnectCalls, 1);
  });
}
