import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../platform/icom_lan_android_network.dart';
import '../../../domain/radio/icom/icom_lan_base.dart';
import '../../../domain/radio/icom/icom_lan_protocol.dart' show IcomLanAudioCodec;
import 'icom_lan_rx_session.dart';
import '../../../domain/radio/icom/icom_lan_rx_session_engine.dart' show IcomLanPhase;
import '../../../domain/radio/icom/icom_lan_settings.dart';

class IcomLanLinkIo implements IcomLanLink {
  IcomLanLinkIo({required this.config});

  @override
  final IcomLanConfig config;

  @override
  bool get supportsLoopback => false;

  @override
  void setInputLoopback(bool value) {}

  IcomLanRxSession? _session;
  final List<String> _log = [];
  String _phaseLabel = '未连接';
  Completer<void>? _ready;
  bool _playing = false;
  bool _disposed = false;

  @override
  void Function(Uint8List pcm16le)? onPcm;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function()? onPlaybackDone;

  @override
  Future<bool> get supported async => true;

  @override
  bool get realtime => true;

  @override
  String get backendName => 'IC-705 Wi-Fi';

  @override
  bool get capturing => _session?.isRunning ?? false;

  @override
  bool get playing => _playing;

  @override
  bool get isReceiving => _session?.isReceiving ?? false;

  @override
  String get phaseLabel => _phaseLabel;

  @override
  List<String> get logs => List.unmodifiable(_log);

  @override
  String? validateConfig() => config.validate();

  @override
  Future<bool> requestPermissions() async {
    return true;
  }

  @override
  Future<String?> startCapture({required int sampleRate}) async {
    if (_disposed) return '链路已释放';
    final error = config.validate();
    if (error != null) return error;
    if (sampleRate != IcomLanAudioCodec.sampleRateHz) {
      _addLog('注意：IC-705 音频固定为 '
          '${IcomLanAudioCodec.sampleRateHz} Hz，'
          '已忽略请求的 $sampleRate Hz');
    }
    if (_session != null) return null;

    _ready = Completer<void>();
    final bindAddress = await _resolveRadioBindAddress();
    final session = IcomLanRxSession(
      config: config,
      bindLocalAddress: bindAddress,
      callbacks: IcomLanCallbacks(
        onLog: _addLog,
        onPcm: (pcm) => onPcm?.call(pcm),
        onAudioDiscontinuity: (reason) => _addLog('音频断点：$reason'),
        onStateChanged: (state) {
          _phaseLabel = _phaseOf(state.phase);
          if (state.phase == IcomLanPhase.receiving ||
              state.phase == IcomLanPhase.streamsReady) {
            if (_ready?.isCompleted == false) _ready?.complete();
          } else if (state.phase == IcomLanPhase.failed) {
            if (_ready?.isCompleted == false) {
              _ready?.completeError(StateError('连接失败'));
            }
          }
          onStatus?.call(_phaseLabel);
        },
      ),
    );
    _session = session;

    try {
      await session.start();
    } catch (error) {
      _session = null;
      return '建立电台链路失败：$error';
    }

    try {
      await _ready!.future.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      _addLog('等待电台就绪超时');
      await _teardown();
      return '等待电台就绪超时（检查 IP / 用户名 / 密码与电台 WLAN 设置）';
    } catch (_) {
      final reason = _session?.state.failureReason ?? '未知原因';
      await _teardown();
      return '电台链路失败：$reason';
    }
    onStatus?.call(_phaseLabel);
    return null;
  }

  @override
  Future<void> stopCapture() => _teardown();

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async {
    final session = _session;
    if (session == null) return 'IC-705 未连接';
    if (!session.isReceiving) return 'IC-705 尚未就绪（${session.state.phase.name}）';
    if (_playing) return '上一次发射尚未结束';
    _playing = true;
    onStatus?.call('正在通过电台发射…');
    unawaited(() async {
      try {
        final error = await session.transmitPcm(pcm16le, sampleRate: sampleRate);
        if (error != null) _addLog('发射失败：$error');
      } catch (error) {
        _addLog('发射异常：$error');
      } finally {
        _playing = false;
        onPlaybackDone?.call();
      }
    }());
    return null;
  }

  @override
  Future<void> stopPlayback() async {
    _session?.cancelTransmit();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _teardown(notifyClosed: false);
  }

  @override
  void setOutputDevice(int id) {}

  @override
  void setInputDevice(int id) {}

  @override
  Future<List<AudioDevice>> listOutputDevices() async => const [];

  @override
  Future<List<AudioDevice>> listInputDevices() async => const [];

  Future<InternetAddress?> _resolveRadioBindAddress() async {
    if (!Platform.isAndroid) return null;
    try {
      await IcomLanAndroidNetwork.requestRadioNetwork();
      for (var i = 0; i < 10; i++) {
        final info = await IcomLanAndroidNetwork.findRadioNetwork();
        final ip = info?.ipv4Address;
        if (info != null && info.isAvailable && ip != null && ip.isNotEmpty) {
          final addr = InternetAddress.tryParse(ip);
          if (addr != null) {
            _addLog('电台 Wi-Fi 本地地址 $ip：电台 UDP 将绑定此地址');
            return addr;
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    } catch (_) {}
    return null;
  }

  Future<void> _teardown({bool notifyClosed = false}) async {
    final session = _session;
    _session = null;
    if (session != null) {
      final completer = Completer<void>();
      session.close(() {
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future.timeout(
        const Duration(milliseconds: 500),
        onTimeout: () {},
      );
    }
    if (Platform.isAndroid) {
      unawaited(IcomLanAndroidNetwork.releaseRadioNetwork());
    }
    _phaseLabel = '未连接';
    _playing = false;
    if (notifyClosed) onClosed?.call();
    onStatus?.call(_phaseLabel);
  }

  void _addLog(String message) {
    _log.add(message);
    while (_log.length > 100) {
      _log.removeAt(0);
    }
    onStatus?.call(message);
  }

  static String _phaseOf(IcomLanPhase phase) => switch (phase) {
        IcomLanPhase.stopped => '未连接',
        IcomLanPhase.openingSockets => '正在打开端口…',
        IcomLanPhase.controlDiscovery => '正在发现电台…',
        IcomLanPhase.authenticating => '正在登录电台…',
        IcomLanPhase.negotiating => '正在协商音频流…',
        IcomLanPhase.openingStreams => '正在打开数据流…',
        IcomLanPhase.streamsReady => '已连接（等待音频）',
        IcomLanPhase.receiving => '已连接（接收中）',
        IcomLanPhase.reconnectWait => '连接中断，正在重连…',
        IcomLanPhase.failed => '连接失败',
      };
}

IcomLanLink createIcomLanLink({required IcomLanConfig config}) =>
    IcomLanLinkIo(config: config);
