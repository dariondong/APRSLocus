/// ─── 音频链路（声卡 TNC / AFSK 1200）───
///
/// 与 APRS-IS / TNC 的关系：三者是**并列的数据来源**，由 `AppState.dataSource`
/// 选择。本类负责把 TNC2 文本 ↔ AX.25 帧 ↔ AFSK 音频互转：
///   * 收：`AudioTransport` 上来的 PCM → `AfskDemodulator` → AX.25 → TNC2 →
///     交给 `AppState._onAprsLine`（与 APRS-IS / TNC 完全同一条解析管线）；
///   * 发：TNC2 → AX.25（复用 `kiss.dart` 的 `Ax25`）→ `AfskModulator` → PCM →
///     `AudioTransport` 播放出去。
///
/// 因此台站解析、消息、过滤、成就等逻辑对三个来源完全共用，不会出现
/// 「音频模式下台站不上图」这类分叉 bug。
///
/// 射频语义（与 TNC 一致，见 `AppState.usingRf`）：
///   * 目的呼号 `APALOC`，**不加 TCPIP***（那是 APRS-IS 专有路径）；
///   * 单条消息 67 字符上限、禁用群聊广播；
///   * 自动周期发射需用户显式打开「射频信标」（默认关）；
///   * 发射前做 CSMA（等信道空闲）—— 射频频段是共享资源。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// 只为一个 ValueNotifier：主页状态条的声压条要按采集节拍刷新，而其余 UI 仍按
// 每秒 tick 走。放在这里而不是 UI 层，是因为「电平」这个量只在本层产生。
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'afsk.dart';
import 'kiss.dart';
import 'net/audio.dart';
import 'net/audio_export.dart';
import 'net/audio_file.dart';
import 'net/icom_lan.dart';
import 'wav.dart';

/// 音频链路状态码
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

/// 音频数据源：系统声卡，还是 IC-705 局域网（Wi-Fi 直连电台）。
///
/// 两者共用同一条 AFSK/AX.25 管线 —— 区别只在"PCM 从哪来、往哪去"，
/// 所以这里只是一个开关，不会给台站解析/消息/地图引入任何分叉。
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

/// 音频链路设置
class AudioConfig {
  /// AFSK 调制解调参数（采样率 / 音调 / 比特率 / TxDelay / 幅度）
  AfskParams afsk;

  /// 射频中继路径（如 `WIDE1-1,WIDE2-1`；留空 = 不指定中继）。
  /// 与 TNC 各自独立配置 —— 声卡接手持台和接车台的中继策略常常不同。
  String path;

  /// 射频报文的目的呼号（ToCall）。默认 APALOC；可按外部电台要求修改。
  String toCall;

  /// 应用侧 AX.25 帧长上限（字节）。1200bd 下单帧上限约 330 字节，
  /// 超过则**不发送**（而不是让对端丢弃或截断）
  int maxFrame;

  /// 允许发射（总开关）。关闭后只收不发 —— 只想收听信标时最省心，
  /// 也避免误触发电台 PTT
  bool txEnabled;

  /// 是否允许自动周期发射位置（安全开关，默认关 —— 射频发射需持照操作）
  bool rfBeacon;

  /// 收到需要 ack 的消息时自动回复 ack
  bool autoAck;

  /// 链路断开后自动重连
  bool autoReconnect;

  /// 发射前等待信道空闲的最长时间（ms）；期间持续检测到信号则延后发射
  int csmaWaitMs;

  /// 播放（發射）设备序号；[kAudioDeviceDefault] = 系统默认（issue #14）。
  ///
  /// 只有 Windows（winmm）真的参与选择 —— 其它平台由系统路由决定，
  /// 存着这个值也不会有效果（UI 也不显示选择器）。
  int outDeviceId;

  /// 采集（接收）设备序号；语义同 [outDeviceId]。
  int inDeviceId;

  /// 数据源：系统声卡（默认）或 IC-705 局域网。
  AudioSource source;

  /// Windows 音频后端偏好：自动 / WASAPI / winmm。
  AudioBackend backend;

  /// 是否采集“系统播放”（WASAPI loopback）。仅 Windows + WASAPI 有效。
  bool inputLoopback;

  /// IC-705 局域网设置（仅 [source] 为 [AudioSource.icomLan] 时使用）。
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

/// 音频链路：参数、收发、统计与日志
class AudioLink {
  AudioLink({AudioTransport? transport})
      : _t = transport ?? createAudioTransport(),
        _injectedTransport = transport != null {
    _bindTransport();
    _rebuildModem();
  }

  /// 传输层。数据源切换（声卡 ↔ IC-705）时会整体替换，所以不是 final。
  AudioTransport _t;

  /// 测试注入的传输层不参与自动替换。
  final bool _injectedTransport;

  /// 当前传输层实际使用的后端；用于判断配置里的 backend 变了要不要重建。
  AudioBackend _backendInUse = AudioBackend.auto;

  /// 当前 IC-705 链路（数据源为电台时非空），供界面读取阶段/日志。
  IcomLanLink? _icomLan;

  void _bindTransport() {
    _t.onPcm = _onPcm;
    _t.onStatus = (s) {
      _log(s);
      onStateChanged?.call();
    };
    _t.onClosed = _onClosed;
    _t.onPlaybackDone = () {
      _playing = false;
      _playDone?.complete();
      _playDone = null;
      onStateChanged?.call();
    };
  }

  AudioConfig config = AudioConfig();

  bool connecting = false;
  bool connected = false;

  /// 状态码，见 [AudioStatus]
  String status = AudioStatus.idle;

  /// 状态补充说明（系统/后端错误原文，未本地化）
  String lastDetail = '';
  String lastError = '';

  /// 后端名称（winmm / native / stub）——界面提示用
  String get backendName => _t.backendName;

  /// 该平台是否支持实时收发（false = 只能走 WAV 文件模式）
  bool get realtime => _t.realtime;

  int rxFrames = 0;
  int txFrames = 0;
  int rxBytes = 0;
  int txBytes = 0;
  DateTime? lastRxAt;
  DateTime? lastTxAt;

  /// 解码中途中止的次数（失步/噪声）——信道质量参考
  int get badFrames => _demod.badFrameCount;

  /// 发射期间丢弃的采样字节数（半双工：不听自己）。
  ///
  /// Android 侧发射时会真的暂停采集（见 AudioManager.kt），这时不会有
  /// 数据上来，计数器自然为 0；其它后端仍是「收上来但丢掉」。
  int droppedDuringTx = 0;

  // ─── 最近一次发射的体检数据（UI 用来发现「发出去但电平不对」）───

  /// 最近一次发射的调制峰值（0~1 满量程）。
  ///
  /// 注意：这是**交给系统播放前**的峰值 —— 它只能证明「我们送的波形不低、
  /// 不削顶」，不能证明手机实际输出多大（那取决于音量）。Android 侧已在
  /// 发射期间把媒体音量拉满，两端合起来才是完整链路。
  double lastTxPeak = 0;

  /// 最近一次发射的音频时长（秒）
  double lastTxSeconds = 0;

  /// 最近一次发射的前导 flag 数（对端解调器锁定用）
  int lastTxPreamble = 0;

  /// 最近一次发射是否削顶（幅度 ≥ 0.999 视为削顶）
  bool lastTxClipped = false;

  /// 发射电平百分比（给 UI 画电平条）
  int get txPeakPercent => (lastTxPeak * 100).clamp(0, 100).round();

  /// 链路日志（环形，最多 100 条；供「音频」页排查用）
  final List<String> log = [];

  /// 收话音量（0~1）的实时通知器 —— 主页状态条那条声压条用它。
  ///
  /// 为什么不直接读 [level]：那个值每来一块 PCM 就变一次（44.1k/1024 ≈ 每秒
  /// 四十几次），而主页只在每秒的 tick 上重建，于是声压条会变成「一秒跳一格」，
  /// 看着像卡住。这里在采集回调里节流到 ~15Hz 推一次，只重建那几个像素的小条，
  /// 不惊动地图/状态条的其他部分（它们仍按 tick 走）。
  final ValueNotifier<double> levelNotifier = ValueNotifier<double>(0);

  /// 上一次推电平的时间（毫秒）—— 节流用，见 [levelNotifier]
  int _levelAt = 0;

  /// 解出的 TNC2 报文
  void Function(String line)? onLine;
  void Function(List<int> frame)? onRawAprsFrame;

  /// 链路断开（被动）
  void Function()? onClosed;
  void Function()? onSessionEnded;

  /// 状态变化（连接/断开/错误/电平刷新）
  void Function()? onStateChanged;

  /// 发射前按 PTT / 发射后放开（由电台控制接管时挂上，见 `state.dart`）。
  ///
  /// 音频链路自己只管调制与播放：没有电台控制时这两支是空的，行为与以前
  /// 逐字节一致。接上以后先按键再播，播完再放 —— 顺序反了就等于把一段
  /// 报文播给了没开机的电台。返回 false 表示别发：宁可这条不发，也不要
  /// 发一段对方收不到的音频却记成「已发射」。
  Future<bool> Function()? onTxKey;
  Future<void> Function()? onTxUnkey;

  bool get up => connected;

  AudioTransport get transport => _t;

  // ─── 调制解调 ───

  late AfskModulator _mod;
  late AfskDemodulator _demod;

  void _rebuildModem() {
    _mod = AfskModulator(config.afsk);
    _demod = AfskDemodulator(config.afsk);
  }

  /// 当前相关幅度（0~1）——UI 电平表
  double get level => _demod.level;

  /// 近期峰值（缓慢衰减）
  double get peak => _demod.peak;

  /// 解调器是否已锁定（用于「信道忙」判断与界面提示）
  bool get synced => _demod.synced;

  /// 信道是否忙（有 AFSK 信号）：发射前 CSMA 依据
  bool get channelBusy => connected && (_demod.level > 0.18 && _demod.synced);

  /// 把当前电平推给界面（~15Hz 节流，见 [levelNotifier]）。
  void _pushLevel() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _levelAt < 60) return;
    _levelAt = now;
    levelNotifier.value = level.clamp(0.0, 1.0);
  }

  /// 是否正在发射（半双工，期间不监听自己）
  bool get transmitting => _txActive;

  /// 是否正在播放音频（含尾音余量；[transmitting] 只看发射窗口）
  bool get playing => _playing;
  bool _txActive = false;
  bool _playing = false;

  void _log(String s) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
    log.insert(0, '$ts  $s');
    if (log.length > 100) log.removeRange(100, log.length);
  }

  List<String> get logs => List.unmodifiable(log);

  // ─── 生命周期 ───

  Future<bool> supported() => _t.supported;

  /// 请求平台权限（Android 的 RECORD_AUDIO）
  Future<bool> requestPermissions() => _t.requestPermissions();

  /// 当前数据源是否为 IC-705 局域网。
  bool get usingIcomLan => _t is IcomLanLink;

  /// 当前 IC-705 链路（非电台源时为 null）；界面据此显示握手阶段与日志。
  IcomLanLink? get icomLanLink => _icomLan;

  /// 按 `config.source` 选择传输层：系统声卡 ↔ IC-705 局域网。
  ///
  /// 只有**切换数据源**时才重建传输层（声卡后端与电台链路互不兼容），
  /// 同一数据源下调用是空操作 —— 因此可以安全地放在 connect() 里。
  Future<void> _selectTransport() async {
    if (_injectedTransport) return;
    final wantIcom = config.source == AudioSource.icomLan;
    if (wantIcom == usingIcomLan && _backendInUse == config.backend) {
      if (wantIcom) _syncIcomSampleRate();
      return;
    }
    await _t.dispose();
    _t = wantIcom
        ? createIcomLanLink(config: config.icomLan)
        : createAudioTransport(backend: config.backend);
    _backendInUse = config.backend;
    _icomLan = _t is IcomLanLink ? _t as IcomLanLink : null;
    _log(wantIcom
        ? '数据源切换为 IC-705 Wi-Fi（${config.icomLan.host}）'
        : '数据源切换回系统声卡（${_t.backendName}）');
    _bindTransport();
    if (wantIcom) _syncIcomSampleRate();
    _rebuildModem();
    onStateChanged?.call();
  }

  /// 用户改了音频后端/回环：重建传输层，连接中则自动重连。
  Future<void> rebuildTransport() async {
    if (_injectedTransport) return;
    final wasConnected = connected;
    await disconnect(manual: false);
    await _t.dispose();
    // 强制重建：即使 source/backend 与旧值相同，也要丢掉旧句柄。
    _t = config.source == AudioSource.icomLan
        ? createIcomLanLink(config: config.icomLan)
        : createAudioTransport(backend: config.backend);
    _backendInUse = config.backend;
    _icomLan = _t is IcomLanLink ? _t as IcomLanLink : null;
    _bindTransport();
    _rebuildModem();
    onStateChanged?.call();
    if (wasConnected) await connect();
  }

  /// IC-705 的局域网音频固定 12 kHz（协议协商值），AFSK 参数必须跟着走。
  void _syncIcomSampleRate() {
    const target = 12000;
    if (config.afsk.sampleRate == target) return;
    config.afsk = config.afsk.copyWith(sampleRate: target);
    _log('IC-705 音频固定 $target Hz，已同步 AFSK 采样率');
  }

  /// 建立链路：打开采集。音频链路没有「对端设备」，连上即可收。
  Future<bool> connect() async {
    if (connected) return true;
    await _selectTransport();
    if (!await _t.supported) {
      status = AudioStatus.unsupported;
      lastError = 'unsupported';
      _log('当前平台不支持实时音频（可用 WAV 文件模式）');
      onStateChanged?.call();
      return false;
    }
    if (!await _t.requestPermissions()) {
      status = AudioStatus.noPermission;
      lastError = 'no-permission';
      _log('缺少录音权限（RECORD_AUDIO）');
      onStateChanged?.call();
      return false;
    }
    connecting = true;
    status = AudioStatus.connecting;
    lastError = '';
    _log('打开音频采集 @${config.afsk.sampleRate}Hz（${_t.backendName}）…');
    onStateChanged?.call();
    _rebuildModem();
    // 采集设备必须在打开句柄**之前**告诉后端（Windows 换设备要重开 waveIn）
    _t.setInputLoopback(config.inputLoopback);
    _t.setInputDevice(config.inDeviceId);
    _t.setOutputDevice(config.outDeviceId);
    final err = await _t.startCapture(sampleRate: config.afsk.sampleRate);
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = AudioStatus.error;
      _log('打开采集失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    status = AudioStatus.connected;
    _log('音频链路已建立（${_t.backendName} @${config.afsk.sampleRate}Hz）');
    onStateChanged?.call();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    onSessionEnded?.call();
    // 与 TncLink 同理：**先**把 connected 置 false 再停采集。
    // 原生 `captureClosed` 事件是异步到达的，若那时 connected 仍为 true，
    // 会被当成「采集被系统中断」→ 上层自动重连（用户点了停止却又自己开）。
    connected = false;
    connecting = false;
    await _t.stopCapture();
    await _t.stopPlayback();
    _txQueue.clear();
    connected = false;
    connecting = false;
    _txActive = false;
    _playing = false;
    levelNotifier.value = 0;
    status = AudioStatus.idle;
    if (manual) _log('已断开');
    onStateChanged?.call();
  }

  void _onClosed() {
    // 已经不在「已连接」状态 → 这是主动停止采集的回声，不是链路丢失
    if (!connected) return;
    connected = false;
    onSessionEnded?.call();
    status = AudioStatus.closed;
    levelNotifier.value = 0;
    _log('音频采集被系统中断');
    onStateChanged?.call();
    onClosed?.call();
  }

  /// 重启链路（音频参数改动后必须重建：解调器与采集采样率都要跟着换）
  Future<bool> restart() async {
    _log('重启音频链路…');
    await disconnect(manual: false);
    await Future.delayed(const Duration(milliseconds: 200));
    return connect();
  }

  /// 参数（采样率/音调/比特率）改动后应用：连接中则重开采集
  Future<void> applyParams({bool restartIfConnected = true}) async {
    _rebuildModem();
    if (connected && restartIfConnected) {
      await restart();
    }
    onStateChanged?.call();
  }

  /// 只重建**调制器**（不动解调器）。
  ///
  /// 输出幅度这类纯发射参数改完应当立刻生效，但重建解调器会把当前接收的
  /// DPLL 锁定丢掉 —— 改一次发射电平不该打断正在进行的接收。采样率/音调
  /// 等同时影响收发的参数仍走 [applyParams]（会重启链路）。
  void applyTxParams() {
    _mod = AfskModulator(config.afsk);
    onStateChanged?.call();
  }

  // ─── 收 ───

  void _onPcm(Uint8List bytes) {
    if (bytes.isEmpty) return;
    rxBytes += bytes.length;
    // 半双工：发射期间听到的是自己的声音，喂给解调器会把自己的报文
    // 当外来报文再收一遍（还会污染 DPLL 锁定状态）
    if (_txActive) {
      droppedDuringTx += bytes.length;
      return;
    }
    final frames = _demod.feedBytes(bytes);
    // 声压条：逐块节流推送（见 [levelNotifier]）。放在解调之后 —— 先让
    // 解调器吃掉这一块，level 才是「刚收到的那段声音」的幅度。
    _pushLevel();
    for (final f in frames) {
      final tnc2 = Ax25.decodeToTnc2(f);
      if (tnc2 == null) {
        _log('丢弃非法 AX.25 帧（${f.length}B）');
        continue;
      }
      rxFrames++;
      lastRxAt = DateTime.now();
      onRawAprsFrame?.call(List<int>.of(f));
      onLine?.call(tnc2);
    }
    onStateChanged?.call();
  }

  // ─── 发 ───

  final List<({List<int> frame, String preview, bool Function()? allowed})> _txQueue = [];
  bool _txRunning = false;
  Completer<void>? _playDone;

  /// 发送一条 TNC2 报文；返回错误描述，null 表示已**接受**（进入发射队列）。
  ///
  /// 与 TNC 不同，音频发射天生异步（先等信道空闲、再播放整段音频），
  /// 因此这里只做「能否接受」的同步校验，真正的失败通过 [onStateChanged]
  /// 与日志上报 —— 调用方（`AppState._sendRaw`）无需改成异步。
  String? sendTnc2(String tnc2) {
    final frame = Ax25.encodeTnc2(tnc2);
    if (frame == null) {
      lastError = 'bad-format';
      return lastError;
    }
    return sendAx25(frame, preview: tnc2);
  }

  String? sendAx25(List<int> frame,
      {String? preview, bool Function()? allowed}) {
    if (!connected) {
      lastError = 'not-connected';
      return lastError;
    }
    if (!config.txEnabled) {
      lastError = 'tx-disabled';
      return lastError;
    }
    if (config.maxFrame > 0 && frame.length > config.maxFrame) {
      lastError = 'frame-too-long';
      _log('帧过长 ${frame.length}B > ${config.maxFrame}B，未发送');
      onStateChanged?.call();
      return lastError;
    }
    if (_txQueue.length >= 16) {
      lastError = 'queue-full';
      _log('发射队列已满（16 条），丢弃本包');
      onStateChanged?.call();
      return lastError;
    }
    _txQueue.add((frame: List<int>.of(frame),
        preview: preview ?? Ax25.decodeToTnc2(frame) ?? '', allowed: allowed));
    lastError = '';
    unawaited(_pumpTx());
    return null;
  }

  Future<void> _pumpTx() async {
    if (_txRunning) return;
    _txRunning = true;
    try {
      while (_txQueue.isNotEmpty && connected) {
        final packet = _txQueue.removeAt(0);
        await _txOne(packet.frame, packet.preview, allowed: packet.allowed);
      }
    } finally {
      _txRunning = false;
      onStateChanged?.call();
    }
  }

  Future<void> _txOne(List<int> frame, String tnc2,
      {bool Function()? allowed}) async {
    if (!connected || allowed?.call() == false) return;
    // ① CSMA：射频频段是共享资源，先听再发（最多等 config.csmaWaitMs）
    if (config.csmaWaitMs > 0 && channelBusy) {
      final deadline = DateTime.now().add(Duration(milliseconds: config.csmaWaitMs));
      while (channelBusy && connected && DateTime.now().isBefore(deadline)) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      if (channelBusy) _log('信道持续占用，延后发射');
    }
    if (!connected || allowed?.call() == false) return;
    final audio = _mod.modulate(frame);
    final pcm = Uint8List.view(audio.buffer, audio.offsetInBytes, audio.lengthInBytes);
    final seconds = audio.length / config.afsk.sampleRate;

    // 发射体检：峰值过低（对方信噪比不够）/ 削顶（产生谐波，直接毁掉 FSK
    // 频谱）都要在日志里说清楚 —— 这两种情况本机自检都「通过」，只有对方
    // 解不出，是最难查的一类问题。
    var peak = 0;
    for (final s in audio) {
      final v = s.abs();
      if (v > peak) peak = v;
    }
    lastTxPeak = peak / 32767.0;
    lastTxSeconds = seconds;
    lastTxPreamble = config.afsk.preambleFlags;
    lastTxClipped = lastTxPeak >= 0.999;
    _log('发射：${_trunc(tnc2)}'
        ' · ${seconds.toStringAsFixed(2)}s · 前导 $lastTxPreamble flag'
        ' · 峰值 $txPeakPercent%');
    if (lastTxClipped) {
      _log('⚠ 发射波形削顶：请把「输出幅度」调到 0.8 以下（削顶会产生谐波）');
    } else if (lastTxPeak < 0.15) {
      _log('⚠ 发射电平偏低：对方可能解不出，请调高「输出幅度」与设备音量');
    }

    // ② 电台控制：接上以后先按键，播完再由 finally 放开
    var keyed = false;
    if (onTxKey != null) {
      keyed = await onTxKey!();
      if (!keyed) {
        lastError = 'ptt-failed';
        _log('发射中止：电台没有按下 PTT');
        onStateChanged?.call();
        return;
      }
    }
    try {
      // ③ 半双工：发射期间不喂解调器；结束后复位，避免把发射尾音当半帧
      if (allowed?.call() == false) return;
      _txActive = true;
      _playing = true;
      _playDone = Completer<void>();
      // 发射前把当前选择的播放设备同步给后端（设置里刚改完也能直接生效，
      // 不必非要重连一次；Windows 侧_ensureOut 会发现设备变了而重开句柄）
      _t.setOutputDevice(config.outDeviceId);
      final err = await _t.play(pcm, sampleRate: config.afsk.sampleRate);
      if (err != null) {
        lastError = err;
        _log('发射失败（$err）：${_trunc(tnc2)}');
        _txActive = false;
        _playing = false;
        _playDone = null;
        onStateChanged?.call();
        return;
      }
      txFrames++;
      txBytes += pcm.length;
      lastTxAt = DateTime.now();
      // ④ 等播放结束（写完成 ≠ 播完），超时兜底免得队列卡死
      await _playDone?.future.timeout(
        Duration(milliseconds: (seconds * 1000).round() + 1500),
        onTimeout: () {},
      );
      _txActive = false;
      _playing = false;
      _demod.reset();
      onStateChanged?.call();
    } finally {
      // 放着不管电台会一直按着载波：这里必须是 finally，播放报错、超时、
      // 上面任何一条提前 return 都要放开。
      if (keyed) await onTxUnkey?.call();
    }
  }

  /// 停止发射（清空队列 + 停止播放）
  Future<void> stopTx() async {
    _txQueue.clear();
    await _t.stopPlayback();
    _txActive = false;
    _playing = false;
    onStateChanged?.call();
  }

  // ─── 文件模式（离线收 / 离线发）───
  //
  // 用途：现场没接上音频线时先录下音频事后分析；或把待发报文导出成
  // WAV，用外部播放器/对讲机声卡线发出去。

  /// 解码一段 WAV（任意采样率，自动按文件采样率建解调器）。
  /// 返回 (解出的 TNC2 列表, 错误描述)
  Future<(List<String>, String?)> decodeWavFile(String path) async {
    final bytes = await readAudioFile(path);
    if (bytes == null) return (const <String>[], 'read-failed');
    return decodeWavBytes(Uint8List.fromList(bytes));
  }

  /// 解码一段已经在内存里的 WAV（Android 走系统选择器时用）
  Future<(List<String>, String?)> decodeWavBytes(Uint8List bytes) async {
    final wav = Wav.decode(bytes);
    if (wav == null) return (const <String>[], 'bad-wav');
    final dem = AfskDemodulator(config.afsk.copyWith(sampleRate: wav.sampleRate));
    final out = <String>[];
    for (final f in dem.feed(wav.samples)) {
      final t = Ax25.decodeToTnc2(f);
      if (t != null) out.add(t);
    }
    return (out, null);
  }

  /// 把一条 TNC2 报文编码成 WAV 字节。
  ///
  /// 编码完**立刻自己解一遍**：导出是给「别的软件」用的，如果我们自己都
  /// 解不出来，那这个文件就毫无意义 —— 宁可在导出时就报错，也不要用户
  /// 拿着一个坏文件去对端反复试。
  ///
  /// 返回 (字节, 错误描述)。
  Future<(Uint8List?, String?)> encodeWavBytes(String tnc2) async {
    final frame = Ax25.encodeTnc2(tnc2);
    if (frame == null) return (null, 'bad-format');
    final audio = _mod.modulate(frame);
    final bytes = Wav.encode(audio, sampleRate: config.afsk.sampleRate);
    final (back, err) = await decodeWavBytes(bytes);
    if (err != null) return (null, err);
    final want = Ax25.decodeToTnc2(frame);
    if (back.length != 1 || back.first != want) {
      return (null, 'verify-failed');
    }
    return (bytes, null);
  }

  /// 把一条 TNC2 报文导出为 WAV 文件；返回保存结果（含用户可见路径）
  Future<AudioExportResult> exportWav(String tnc2, String filename) async {
    final (bytes, err) = await encodeWavBytes(tnc2);
    if (bytes == null) return AudioExportResult.fail(err ?? 'bad-format');
    return saveAudioBytes(filename, bytes);
  }

  /// 把一条 TNC2 报文编码成 WAV 文件（按路径，桌面用）；返回错误描述
  Future<String?> encodeWavFile(String path, String tnc2) async {
    final (bytes, err) = await encodeWavBytes(tnc2);
    if (bytes == null) return err;
    return writeAudioFile(path, bytes);
  }

  // ─── 持久化 ───

  static const _kConfig = 'audioConfigJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) config = AudioConfig.fromJson(jsonDecode(c));
    } catch (_) {}
    _rebuildModem();
  }

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kConfig, jsonEncode(config.toJson()));
    } catch (_) {}
  }
}

String _trunc(String s) => s.length <= 80 ? s : '${s.substring(0, 80)}…';
