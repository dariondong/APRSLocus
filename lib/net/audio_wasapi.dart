/// Windows WASAPI 采集/播放后端。
///
/// 原生实现在 `windows/audio/wasapi_audio.cpp`，通过一个很小的 C ABI 暴露：
/// 枚举端点、启动采集/播放、读写环形缓冲。Dart 侧只做三件事：
///   1. 把设备名/端点 ID 转成 [AudioDevice]；
///   2. 用 Timer 轮询 `al_read`，把 PCM16 交给 [AudioTransport.onPcm]；
///   3. 把 `play()` 的 PCM 写进原生播放环形缓冲。
///
/// 不在 Dart 里手写 COM：IAudioClient/IMMDeviceEnumerator 的 vtable 调用
/// 用 dart:ffi 写起来又长又脆，排错成本远高于多编一个 DLL。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'audio_base.dart';

// ─── C ABI ───

const int _alMaxName = 256;
const int _alMaxId = 512;

final class _AlDeviceInfo extends Struct {
  @Int32()
  external int index;
  @Int32()
  external int flow;
  @Array(_alMaxName)
  external Array<Uint8> name;
  @Array(_alMaxId)
  external Array<Uint8> id;
}

typedef _VersionC = Int32 Function();
typedef _VersionD = int Function();

typedef _EnumC = Int32 Function(Int32 flow, Pointer<_AlDeviceInfo> out, Int32 cap);
typedef _EnumD = int Function(int flow, Pointer<_AlDeviceInfo> out, int cap);

typedef _StartCaptureC = Int32 Function(Int32 index, Int32 rate, Int32 loopback);
typedef _StartCaptureD = int Function(int index, int rate, int loopback);

typedef _ReadC = Int32 Function(Pointer<Int16> buf, Int32 frames, Int32 timeoutMs);
typedef _ReadD = int Function(Pointer<Int16> buf, int frames, int timeoutMs);

typedef _StopC = Int32 Function();
typedef _StopD = int Function();

typedef _IntGetC = Int32 Function();
typedef _IntGetD = int Function();

typedef _StartRenderC = Int32 Function(Int32 index, Int32 rate);
typedef _StartRenderD = int Function(int index, int rate);

typedef _WriteC = Int32 Function(Pointer<Int16> buf, Int32 frames);
typedef _WriteD = int Function(Pointer<Int16> buf, int frames);

typedef _LastErrorC = Pointer<Uint8> Function();
typedef _LastErrorD = Pointer<Uint8> Function();

class _WasapiApi {
  _WasapiApi(this.lib) {
    version = lib.lookupFunction<_VersionC, _VersionD>('al_version');
    enumDevices =
        lib.lookupFunction<_EnumC, _EnumD>('al_enum_devices');
    startCapture =
        lib.lookupFunction<_StartCaptureC, _StartCaptureD>('al_start_capture');
    read = lib.lookupFunction<_ReadC, _ReadD>('al_read');
    stopCapture =
        lib.lookupFunction<_StopC, _StopD>('al_stop_capture');
    captureRate =
        lib.lookupFunction<_IntGetC, _IntGetD>('al_capture_rate');
    captureChannels =
        lib.lookupFunction<_IntGetC, _IntGetD>('al_capture_channels');
    startRender =
        lib.lookupFunction<_StartRenderC, _StartRenderD>('al_start_render');
    write = lib.lookupFunction<_WriteC, _WriteD>('al_write');
    renderPending =
        lib.lookupFunction<_IntGetC, _IntGetD>('al_render_pending');
    stopRender = lib.lookupFunction<_StopC, _StopD>('al_stop_render');
    lastError = lib.lookupFunction<_LastErrorC, _LastErrorD>('al_last_error');
  }

  final DynamicLibrary lib;
  late final _VersionD version;
  late final _EnumD enumDevices;
  late final _StartCaptureD startCapture;
  late final _ReadD read;
  late final _StopD stopCapture;
  late final _IntGetD captureRate;
  late final _IntGetD captureChannels;
  late final _StartRenderD startRender;
  late final _WriteD write;
  late final _IntGetD renderPending;
  late final _StopD stopRender;
  late final _LastErrorD lastError;
}

// ─── 后端 ───

class WasapiAudio implements AudioTransport {
  _WasapiApi? _api;
  Object? _initError;
  bool _disposed = false;

  bool _capturing = false;
  bool _playing = false;
  int _inDev = kAudioDeviceDefault;
  int _outDev = kAudioDeviceDefault;
  bool _loopback = false;
  int _renderRate = 0;
  int _emptySinceMs = 0;

  Timer? _poll;
  Timer? _playPoll;
  Pointer<Int16>? _readBuf;

  /// 每次轮询最多读 2048 个样本（约 93ms @22050），给 10ms 定时器留足余量。
  static const int _pollFrames = 2048;

  _WasapiApi? get _lib {
    if (_disposed) return null;
    if (_api != null) return _api;
    if (_initError != null) return null;
    try {
      DynamicLibrary lib;
      try {
        lib = DynamicLibrary.open('aprslocus_audio.dll');
      } catch (_) {
        // flutter run 的 CWD 不一定是 exe 目录；按可执行文件位置再试一次。
        final exe = File(Platform.resolvedExecutable);
        lib = DynamicLibrary.open(
            '${exe.parent.path}${Platform.pathSeparator}aprslocus_audio.dll');
      }
      final api = _WasapiApi(lib);
      if (api.version() < 1) {
        throw StateError('unexpected wasapi helper ABI ${api.version()}');
      }
      _api = api;
      return api;
    } catch (e) {
      _initError = e;
      onStatus?.call('WASAPI 初始化失败：$e');
      return null;
    }
  }

  @override
  bool get realtime => true;

  @override
  String get backendName => 'wasapi';

  @override
  bool get capturing => _capturing;

  @override
  bool get playing => _playing;

  @override
  void Function(Uint8List pcm16le)? onPcm;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function()? onPlaybackDone;

  @override
  Future<bool> get supported async => _lib != null;

  @override
  Future<bool> requestPermissions() async => true;

  @override
  bool get supportsLoopback => true;

  /// 同步探测 DLL 是否可用（不启动任何流），供 UI/回退选择使用。
  bool get available => _lib != null;

  @override
  void setInputLoopback(bool value) => _loopback = value;

  @override
  void setInputDevice(int id) => _inDev = id;

  @override
  void setOutputDevice(int id) => _outDev = id;

  String _lastError(_WasapiApi api) {
    final p = api.lastError();
    if (p == nullptr) return 'wasapi-error';
    final bytes = <int>[];
    for (var i = 0; i < 512; i++) {
      final b = p[i];
      if (b == 0) break;
      bytes.add(b);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  List<AudioDevice> _enum(_WasapiApi api, int flow) {
    const cap = 64;
    final ptr = calloc<_AlDeviceInfo>(cap);
    try {
      final n = api.enumDevices(flow, ptr, cap);
      if (n < 0) {
        onStatus?.call('WASAPI 枚举设备失败：${_lastError(api)}');
        return const [];
      }
      final out = <AudioDevice>[];
      for (var i = 0; i < n && i < cap; i++) {
        final info = ptr[i];
        final name = _cString(info.name, _alMaxName);
        out.add(AudioDevice(
          info.index,
          name.isEmpty ? '${flow == 1 ? 'Output' : 'Input'} ${i + 1}' : name,
        ));
      }
      return out;
    } finally {
      calloc.free(ptr);
    }
  }

  @override
  Future<List<AudioDevice>> listInputDevices() async {
    final api = _lib;
    if (api == null) return const [];
    // loopback 采集的是“播放端点”（render），不是麦克风端点。
    return _enum(api, _loopback ? 1 : 0);
  }

  @override
  Future<List<AudioDevice>> listOutputDevices() async {
    final api = _lib;
    if (api == null) return const [];
    return _enum(api, 1);
  }

  @override
  Future<String?> startCapture({required int sampleRate}) async {
    if (_disposed) return 'disposed';
    final api = _lib;
    if (api == null) return 'wasapi-unavailable';
    await stopCapture();
    final rc = api.startCapture(_inDev, sampleRate, _loopback ? 1 : 0);
    if (rc != 0) {
      return 'WASAPI: ${_lastError(api)}';
    }
    _capturing = true;
    _readBuf ??= calloc<Int16>(_pollFrames);
    _poll = Timer.periodic(const Duration(milliseconds: 10), (_) {
      if (!_capturing) return;
      try {
        final n = api.read(_readBuf!, _pollFrames, 0);
        if (n < 0) {
          _capturing = false;
          _poll?.cancel();
          _poll = null;
          onStatus?.call('WASAPI 采集中断：${_lastError(api)}');
          onClosed?.call();
          return;
        }
        if (n == 0) return;
        // Windows 是小端；Int16 样本按字节原样交给 AFSK。
        final bytes = Uint8List.fromList(
          _readBuf!.cast<Uint8>().asTypedList(n * 2),
        );
        onPcm?.call(bytes);
      } catch (e) {
        onStatus?.call('WASAPI 轮询异常：$e');
      }
    });
    final actual = api.captureRate();
    final ch = api.captureChannels();
    onStatus?.call(
        'WASAPI 采集已启动 @${sampleRate}Hz（设备 ${actual}Hz/$ch ch'
        '${_loopback ? '，系统回环' : ''}）');
    return null;
  }

  @override
  Future<void> stopCapture() async {
    _poll?.cancel();
    _poll = null;
    _capturing = false;
    final api = _api;
    if (api != null) {
      try {
        api.stopCapture();
      } catch (_) {}
    }
  }

  Future<String?> _ensureRender(_WasapiApi api, int sampleRate) async {
    if (_playing && _renderRate == sampleRate) return null;
    if (_playing) {
      _playPoll?.cancel();
      _playPoll = null;
      api.stopRender();
      _playing = false;
    }
    final rc = api.startRender(_outDev, sampleRate);
    if (rc != 0) return 'WASAPI: ${_lastError(api)}';
    _renderRate = sampleRate;
    _playing = true;
    _emptySinceMs = 0;
    _playPoll = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!_playing) return;
      final pending = api.renderPending();
      if (pending > 0) {
        _emptySinceMs = 0;
        return;
      }
      // 原生环形缓冲空了，设备里还剩最多 200ms；等一小会儿再报“播完”，
      // 否则界面会在尾音还没发完时提前变回空闲。
      _emptySinceMs += 40;
      if (_emptySinceMs >= 280) {
        _playing = false;
        _playPoll?.cancel();
        _playPoll = null;
        onPlaybackDone?.call();
      }
    });
    return null;
  }

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async {
    if (_disposed) return 'disposed';
    if (pcm16le.isEmpty) return null;
    final api = _lib;
    if (api == null) return 'wasapi-unavailable';
    final err = await _ensureRender(api, sampleRate);
    if (err != null) return err;
    final byteLen = pcm16le.length & ~1;
    if (byteLen <= 0) return null;
    final ptr = calloc<Uint8>(byteLen);
    try {
      ptr.asTypedList(byteLen).setAll(0, pcm16le);
      final n = api.write(ptr.cast<Int16>(), byteLen ~/ 2);
      if (n < 0) return 'WASAPI: ${_lastError(api)}';
      return null;
    } finally {
      calloc.free(ptr);
    }
  }

  @override
  Future<void> stopPlayback() async {
    _playPoll?.cancel();
    _playPoll = null;
    _playing = false;
    _renderRate = 0;
    final api = _api;
    if (api != null) {
      try {
        api.stopRender();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stopCapture();
    await stopPlayback();
    final buf = _readBuf;
    _readBuf = null;
    if (buf != null) calloc.free(buf);
    _api = null;
  }
}

/// 名字字段是 `char[N]`（UTF-8，NUL 结尾），按字节读到 NUL 为止。
String _cString(Array<Uint8> array, int max) {
  final bytes = <int>[];
  for (var i = 0; i < max; i++) {
    final b = array[i];
    if (b == 0) break;
    bytes.add(b);
  }
  return utf8.decode(bytes, allowMalformed: true).trim();
}

/// 构造一个 WASAPI 后端；DLL 不存在时 [supported] 为 false。
AudioTransport createWasapiAudio() => WasapiAudio();

/// 仅用于诊断/测试：WASAPI 的采样上限常量。
const int wasapiMaxPollFrames = WasapiAudio._pollFrames;
