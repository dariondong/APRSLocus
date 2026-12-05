/// ─── AFSK 1200（Bell 202）声卡调制解调 + HDLC 帧定界 ───
///
/// 用途：「音频」数据来源的**协议层**。把本应用生成的 APRS 报文（TNC2 文本）
/// 编成 AX.25 → HDLC → NRZI → AFSK 音频（发）；把麦克风/线路输入的音频
/// 解出 AX.25 帧（收）。收到的帧仍交给 `Ax25.decodeToTnc2`（见 kiss.dart）与
/// `AppState._onAprsLine`，因此台站解析、消息、过滤等逻辑与 APRS-IS / TNC
/// 完全共用同一条管线。
///
/// 与 KISS/TNC 的关系：TNC 走「KISS 字节流」，音频走「PCM 采样流」，
/// 但 **HDLC/AX.25 那一层是同一套规范**：
///   * KISS 数据帧的载荷就是 AX.25 帧（含 FCS），由 `kiss.dart` 编解码；
///   * 音频链路的载荷同样是 AX.25 帧 —— 区别只是「字节 → 声音」这一段。
///
/// 参数（APRS 标准，1200bd VHF 分组无线）：
///   * 调制：AFSK，mark = 1200 Hz，space = 2200 Hz（Bell 202），1200 bd；
///   * 编码：NRZI（1 = 不变号，0 = 变号）+ HDLC 位填充（连续 5 个 1 后插 0）；
///   * 校验：CRC-16/X.25（poly 0x1021，反射 0x8408，初值 0xFFFF，取反后 LSB 先发）；
///   * 帧定界：flag 0x7E（HDLC 位反转后仍是自身，故收发方向无关）。
///
/// 解调算法（确定性、可单测，不依赖任何平台音频 API）：
///   ① 前端带通 FIR（mark/space 两侧各留 0.155×baud）先去带外噪声与直流；
///   ② 分别与 mark / space 复本振混频，再用 RRC 低通取 I/Q 包络
///      （宽度 2.8 符号、滚降 0.2，抑制码间干扰）；
///   ③ 两路包络各做峰值/谷值 AGC 后相减（归一化判决量），
///      不再直接比较两路原始能量 —— 前级去加重不一致时也不会判偏；
///   ④ 判决量过零点牵引 DPLL，在比特中心取样 → NRZI → HDLC 解填充 →
///      FCS 校验 → AX.25 帧。
///
/// 参考实现：Bell 202 / AX.25（APRS101 第 9 章）、Dire Wolf 1.7 的
/// 「profile A」解调器（WB2OSZ, GPL-2+，本实现按其公开算法重写）、
/// `kiss.c`（Phil Karn KA9Q）。
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// AFSK / HDLC 参数
class AfskParams {
  /// 采样率（Hz）。22050 是声卡 TNC 的常用值（1200bd 下每比特 18.375 点）；
  /// 若设备不支持 22050，可改用 44100 / 48000 —— 本实现与采样率无关。
  final int sampleRate;

  /// 比特率（bd）。APRS 标准为 1200
  final double baud;

  /// 标号频率（Hz）：Bell 202 规定 mark = 1200
  final double markHz;

  /// 空号频率（Hz）：Bell 202 规定 space = 2200
  final double spaceHz;

  /// 发射前导时长（ms）。等价 KISS 的 TxDelay：发连续 flag 让对端解调器
  /// 锁定位时钟（射频上还要等中继/接收机静噪打开）。默认 300ms。
  final int txDelayMs;

  /// 帧尾 flag 数（≥1；2 更稳，给对端留出结束判定的余量）
  final int tailFlags;

  /// 输出幅度（0~1，相对满量程）。默认 0.6，给声卡/电台输入留 4dB 余量，
  /// 避免削顶（削顶会产生谐波，直接毁掉 FSK 频谱）。
  ///
  /// 这个值是**波形幅度**，与手机侧「媒体音量」是两级增益：手机音量决定
  /// 送到电台/对端的整体电平，本值决定是否削顶。发射电平的排查与调整见
  /// 音频设置页的「发射体检」与「输出幅度」。
  final double amplitude;

  const AfskParams({
    this.sampleRate = 22050,
    this.baud = 1200,
    this.markHz = 1200,
    this.spaceHz = 2200,
    this.txDelayMs = 300,
    this.tailFlags = 2,
    this.amplitude = 0.6,
  });

  /// 每比特采样数（可能不是整数，如 22050 / 1200 = 18.375）
  double get samplesPerBit => sampleRate / baud;

  /// 前导 flag 数：按时长算，但至少 4 个（约 27ms）——
  /// 即使 TxDelay 配 0，也要给对端解调器留锁定时间，否则整帧都收不到。
  int get preambleFlags {
    final n = (txDelayMs / 1000.0 * baud / 8).ceil();
    return n < 4 ? 4 : n;
  }

  AfskParams copyWith({
    int? sampleRate,
    double? baud,
    double? markHz,
    double? spaceHz,
    int? txDelayMs,
    int? tailFlags,
    double? amplitude,
  }) =>
      AfskParams(
        sampleRate: sampleRate ?? this.sampleRate,
        baud: baud ?? this.baud,
        markHz: markHz ?? this.markHz,
        spaceHz: spaceHz ?? this.spaceHz,
        txDelayMs: txDelayMs ?? this.txDelayMs,
        tailFlags: tailFlags ?? this.tailFlags,
        amplitude: amplitude ?? this.amplitude,
      );

  Map<String, dynamic> toJson() => {
        'sampleRate': sampleRate,
        'baud': baud,
        'markHz': markHz,
        'spaceHz': spaceHz,
        'txDelayMs': txDelayMs,
        'tailFlags': tailFlags,
        'amplitude': amplitude,
      };

  static AfskParams fromJson(Object? j) {
    if (j is! Map) return const AfskParams();
    double d(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    int i(Object? v, int fallback) => v is num ? v.toInt() : fallback;
    return AfskParams(
      sampleRate: i(j['sampleRate'], 22050).clamp(8000, 192000),
      baud: d(j['baud'], 1200).clamp(300, 9600),
      markHz: d(j['markHz'], 1200).clamp(300, 4000),
      spaceHz: d(j['spaceHz'], 2200).clamp(300, 4000),
      txDelayMs: i(j['txDelayMs'], 300).clamp(0, 2550),
      tailFlags: i(j['tailFlags'], 2).clamp(1, 16),
      amplitude: d(j['amplitude'], 0.6).clamp(0.05, 1.0),
    );
  }
}

/// HDLC：FCS、位序、位填充与帧组装（纯函数部分）
class Hdlc {
  Hdlc._();

  /// HDLC 帧定界符
  static const int flag = 0x7E;

  /// CRC-16/X.25：poly 0x1021（反射 0x8408），初值 0xFFFF，取反输出
  static int crc16X25(List<int> bytes, {int crc = 0xFFFF}) {
    for (var i = 0; i < bytes.length; i++) {
      crc ^= bytes[i] & 0xFF;
      for (var b = 0; b < 8; b++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0x8408 : crc >> 1;
      }
    }
    return crc & 0xFFFF;
  }

  /// 收端校验：整帧（含 2 字节 FCS）的 CRC 残差恒为 0xF0B8
  static bool checkFcs(List<int> frameWithFcs) =>
      crc16X25(frameWithFcs) == 0xF0B8;

  /// 追加 FCS。AX.25 规定 FCS **取反后低字节在前**（LSB first）
  static List<int> appendFcs(List<int> payload) {
    final fcs = crc16X25(payload) ^ 0xFFFF;
    return <int>[...payload, fcs & 0xFF, (fcs >> 8) & 0xFF];
  }

  /// 字节流 → 比特流。HDLC 每字节 **LSB 先发**
  static List<int> bits(List<int> bytes) {
    final out = <int>[];
    for (final b in bytes) {
      for (var i = 0; i < 8; i++) {
        out.add((b >> i) & 1);
      }
    }
    return out;
  }

  /// 位填充（透明传输）：数据区连续 5 个 1 之后插入一个 0
  static List<int> stuff(List<int> raw) {
    final out = <int>[];
    var ones = 0;
    for (final b in raw) {
      out.add(b);
      if (b == 1) {
        ones++;
        if (ones == 5) {
          out.add(0);
          ones = 0;
        }
      } else {
        ones = 0;
      }
    }
    return out;
  }

  /// 组装完整帧的比特流：前导 flag + 填充后的「数据+FCS」+ 尾 flag
  static List<int> frameBits(
    List<int> payload, {
    required int preambleFlags,
    required int tailFlags,
  }) {
    final out = <int>[];
    for (var i = 0; i < preambleFlags; i++) {
      out.addAll(bits(const [flag]));
    }
    out.addAll(stuff(bits(appendFcs(payload))));
    for (var i = 0; i < tailFlags; i++) {
      out.addAll(bits(const [flag]));
    }
    return out;
  }
}

/// 流式 HDLC 比特解码器
///
/// 输入是 NRZI 解码后的比特流（约定 1 = 不变号），输出是校验通过的
/// AX.25 帧（**不含** FCS）。状态机与 `KissDecoder` 同一思路：必须增量喂入，
/// 因为一次音频回调可能拿到半帧、也可能拿到多帧。
class HdlcDecoder {
  HdlcDecoder({this.onFrame});

  /// 解出一帧（已去掉 FCS，已通过校验）
  void Function(Uint8List frame)? onFrame;

  /// AX.25 UI 帧最小长度（地址 14 + 控制 1 + PID 1），再加 2 字节 FCS
  static const int minFrame = 16;

  /// 单帧长度上限，防噪声把内存撑爆
  static const int maxFrame = 512;

  int _shift = 0; // 8 位滑动寄存器（flag 检测）
  int _ones = 0; // 连续 1 的个数（填充/abort 判定）
  int _byte = 0; // 当前字节（LSB 先收）
  int _bitCount = 0;
  final List<int> _buf = <int>[];
  bool _inFrame = false;

  /// 是否已进入帧（供 DCD/日志用）
  bool get inFrame => _inFrame;

  void reset() {
    _shift = 0;
    _ones = 0;
    _byte = 0;
    _bitCount = 0;
    _buf.clear();
    _inFrame = false;
  }

  /// 处理一个 NRZI 解码后的比特
  void feedBit(int bit) {
    final b = bit & 1;
    // flag 检测：滑动 8 位比较 0x7E。0x7E 位反转后仍是自身，
    // 因此无论按 MSB 还是 LSB 方向移位都能识别（与字节边界无关）。
    _shift = ((_shift >> 1) | (b << 7)) & 0xFF;
    if (_shift == Hdlc.flag) {
      if (_inFrame) _finish();
      // flag 既结束上一帧也开启下一帧（共享 flag 约定）
      _inFrame = true;
      _buf.clear();
      _ones = 0;
      _byte = 0;
      _bitCount = 0;
      return;
    }
    if (!_inFrame) return;
    // 连续 7 个 1：既不是 flag（flag 是 6 个 1 + 0，已在上面识别）也不是填充，
    // 属非法序列（中止/噪声/失步）→ 丢弃本次接收。
    if (_ones >= 6) {
      reset();
      return;
    }
    // 位填充：数据区连续 5 个 1 后的那个 0 是填充位，丢弃
    if (b == 0 && _ones == 5) {
      _ones = 0;
      return;
    }
    _ones = b == 1 ? _ones + 1 : 0;
    _byte = (_byte >> 1) | (b << 7);
    if (++_bitCount == 8) {
      _buf.add(_byte);
      _byte = 0;
      _bitCount = 0;
      if (_buf.length > maxFrame) reset(); // 噪声：立刻停，别等 FCS
    }
  }

  void feedBits(Iterable<int> bits) {
    for (final b in bits) {
      feedBit(b);
    }
  }

  void _finish() {
    final n = _buf.length;
    // 太短（AX.25 地址+控制+PID 至少 16 字节）或 FCS 不符 → 丢弃
    if (n - 2 < minFrame) return;
    final frame = Uint8List.fromList(_buf);
    if (!Hdlc.checkFcs(frame)) return;
    onFrame?.call(Uint8List.sublistView(frame, 0, n - 2));
  }
}

/// AFSK 调制器：AX.25 帧字节 → PCM16 采样
class AfskModulator {
  final AfskParams params;

  AfskModulator(this.params);

  /// 调制一帧。返回单声道 16 位有符号 PCM（小端由调用方处理）
  Int16List modulate(List<int> ax25Frame) {
    final bits = Hdlc.frameBits(
      ax25Frame,
      preambleFlags: params.preambleFlags,
      tailFlags: params.tailFlags,
    );
    return modulateBits(bits);
  }

  /// 直接调制一段 HDLC 比特流（测试用；NRZI 编码在这里做）
  Int16List modulateBits(List<int> hdlcBits) {
    final spb = params.samplesPerBit;
    final total = (hdlcBits.length * spb).round();
    if (total <= 0) return Int16List(0);
    final out = Int16List(total);
    final incMark = 2 * math.pi * params.markHz / params.sampleRate;
    final incSpace = 2 * math.pi * params.spaceHz / params.sampleRate;
    final amp = params.amplitude * 32767.0;
    // 两个周期常量（相位归约，避免长时间累加丢精度）
    const twoPi = 2 * math.pi;
    // NRZI：初始发标号；数据位 0 → 变号，1 → 不变号。
    // ⚠️ 变号必须**每比特一次**：写在逐采样循环里会让 0 比特期间每个采样
    // 都翻转一次（等效发出近奈奎斯特的噪声），解调端必然解不出 —— 这个
    // bug 曾同时存在于 Dart 与 Python 参考实现，靠交叉验证才发现。
    var tone = 1;
    var toneBit = -1;
    var phase = 0.0;
    for (var n = 0; n < total; n++) {
      final bi = (n / spb).floor();
      final bit = bi < hdlcBits.length ? hdlcBits[bi] : 1;
      if (bi != toneBit) {
        toneBit = bi;
        if (bit == 0) tone ^= 1;
      }
      phase += tone == 1 ? incMark : incSpace;
      if (phase >= twoPi) phase -= twoPi;
      out[n] = (math.sin(phase) * amp).round().clamp(-32768, 32767);
    }
    _applyEdgeRamp(out);
    return out;
  }

  /// 首尾各 5ms 升余弦淡入淡出：避免开/关声造成的爆音与宽频冲击
  void _applyEdgeRamp(Int16List s) {
    final ramp = (params.sampleRate * 0.005).round();
    if (ramp * 2 >= s.length) return;
    for (var i = 0; i < ramp; i++) {
      final w = 0.5 - 0.5 * math.cos(math.pi * i / ramp);
      s[i] = (s[i] * w).round();
      final j = s.length - 1 - i;
      s[j] = (s[j] * w).round();
    }
  }
}

/// AFSK 解调器：PCM16 采样 → AX.25 帧
///
/// 使用方式（流式）：不断 `feed` / `feedBytes`，解出的帧通过 [onFrame] 回调
/// 或返回值拿到。内部状态可长期保持 —— 相邻报文共享 DPLL 相位，锁定更快。
///
/// ─── 解调算法（参考 Dire Wolf 1.7 的「profile A」, WB2OSZ, GPL-2+）───
///
/// 旧实现是「一比特滑窗复数相关 + 相关能量差分 + 单极点 PLL」，干净信号没问题，
/// 但弱信号下有两个先天缺口：**前端没有带通**（噪声全进相关器），以及
/// **直接比较两路相关能量**（前级去加重不一致时 mark/space 幅度会被做偏）。
///
/// 现在按 Dire Wolf 的做法重写：
///   ① **前端带通 FIR**：`mark − 0.155×baud` ~ `space + 0.155×baud`
///      （1200bd 时 1014~2386 Hz），约 10.4 个符号长、矩形窗、中频归一化。
///      先把带外噪声/语音/直流滤掉 —— 弱信号下这是最值钱的一步；
///   ② **两路复本振混频 + RRC 低通**：分别与 1200 / 2200 Hz 混频，
///      再走 RRC（宽度 2.8 符号、滚降 0.2）取 I/Q 包络，抑制码间干扰；
///   ③ **两路峰值/谷值 AGC**（快攻 0.70 / 慢放 0.00009）：把两路包络归一到
///      同一量级（各约 −0.5~+0.5），两路差异（去加重、滤波不匹配）不再影响判决；
///   ④ **归一化判决量** `mark_norm − space_norm` 的过零点牵引 DPLL，
///      在比特中心取样 → NRZI 解码 → HDLC 解填充 → FCS 校验。
///
/// 本地基准见 `tool/afsk_bench.dart`（纯 Dart，可直接 `dart run`）：
/// 旧实现在 SNR 0dB 时几乎全丢，新实现在同一基准上明显更高（具体数字见该脚本输出）。
class AfskDemodulator {
  AfskDemodulator(this.params, {this.onFrame}) {
    final sr = params.sampleRate.toDouble();
    _sps = params.samplesPerBit;
    if (_sps < 4) _sps = 4;

    // ① 前端带通：f1 = mark − 0.155·baud，f2 = space + 0.155·baud
    final baud = params.baud;
    final lo = (params.markHz < params.spaceHz ? params.markHz : params.spaceHz) -
        0.155 * baud;
    final hi = (params.markHz > params.spaceHz ? params.markHz : params.spaceHz) +
        0.155 * baud;
    var preTaps = (10.42 * _sps).round();
    if (preTaps.isEven) preTaps++;
    if (preTaps < 31) preTaps = 31;
    _preTaps = preTaps;
    _preCoeffs = _bandpass(lo / sr, hi / sr, preTaps);
    _preRing = Float64List(preTaps);

    // ② RRC 低通：宽度 2.8 符号、滚降 0.2
    var rrcTaps = (2.80 * _sps).round();
    if (rrcTaps.isEven) rrcTaps++;
    if (rrcTaps < 9) rrcTaps = 9;
    _rrcTaps = rrcTaps;
    _rrcCoeffs = _rrcLowpass(2.8, 0.20, _sps);
    _mI = Float64List(rrcTaps);
    _mQ = Float64List(rrcTaps);
    _sI = Float64List(rrcTaps);
    _sQ = Float64List(rrcTaps);

    _mDelta = 2 * math.pi * params.markHz / sr;
    _sDelta = 2 * math.pi * params.spaceHz / sr;
    _hdlc = HdlcDecoder();
  }

  final AfskParams params;

  /// 解出一帧（不含 FCS 的 AX.25 帧）
  void Function(Uint8List frame)? onFrame;

  late final double _sps; // 每比特采样数（可为小数，如 22050 / 1200 = 18.375）
  late final int _preTaps;
  late final Float64List _preCoeffs;
  late final Float64List _preRing;
  late final int _rrcTaps;
  late final Float64List _rrcCoeffs;
  late final Float64List _mI, _mQ, _sI, _sQ;
  late final double _mDelta, _sDelta;

  int _preIdx = 0;
  int _rrcIdx = 0;
  double _mPhase = 0;
  double _sPhase = 0;
  late final HdlcDecoder _hdlc;

  // AGC（每路一套峰值/谷值）
  double _mPeak = 0, _mValley = 0;
  double _sPeak = 0, _sValley = 0;

  // DPLL：相位以采样点计，取样点 = 相位回绕处（比特中心）
  double _phase = 0;
  int _lastSign = 0; // 判决量的符号（DPLL 过零牵引用）
  int _lastTone = -1; // NRZI 的上一个音调（-1 = 还没收到第一个比特）
  bool _synced = false;
  int _goodRun = 0;
  int _badRun = 0;

  // 电平/质量指标（供 UI 电平表与日志）
  double _level = 0;
  double _peak = 0;
  int _frames = 0;
  int _badFrames = 0;

  /// 最近一次相关幅度（0~1，1 ≈ 满量程单音）
  double get level => _level;

  /// 近期峰值（缓慢衰减），UI 可据此画相对电平条
  double get peak => _peak;

  /// 解出的有效帧数
  int get frameCount => _frames;

  /// 已开始接收但中途中止（失步/噪声/超长）的帧数，用于判断信道质量
  int get badFrameCount => _badFrames;

  /// DPLL 是否已锁定（有信号且相位误差稳定）
  bool get synced => _synced;

  void reset() {
    _preIdx = 0;
    _rrcIdx = 0;
    _mPhase = 0;
    _sPhase = 0;
    _mPeak = 0;
    _mValley = 0;
    _sPeak = 0;
    _sValley = 0;
    _phase = 0;
    _lastSign = 0;
    _lastTone = -1;
    _level = 0;
    _peak = 0;
    _synced = false;
    _goodRun = 0;
    _badRun = 0;
    _fill(_preRing, 0);
    _fill(_mI, 0);
    _fill(_mQ, 0);
    _fill(_sI, 0);
    _fill(_sQ, 0);
    _hdlc.reset();
  }

  /// 喂入一段 16 位有符号 PCM，返回本次解出的所有帧（同时也会触发 [onFrame]）
  List<Uint8List> feed(Int16List samples) {
    final out = <Uint8List>[];
    final prevOnFrame = _hdlc.onFrame;
    _hdlc.onFrame = (f) {
      _frames++;
      out.add(f);
      onFrame?.call(f);
    };
    try {
      for (var s = 0; s < samples.length; s++) {
        _processSample(samples[s] / 32768.0);
      }
    } finally {
      _hdlc.onFrame = prevOnFrame;
    }
    return out;
  }

  /// 喂入小端 16 位 PCM 字节流（Android 原生 / WAV 数据块的原始形态）
  List<Uint8List> feedBytes(Uint8List bytes) {
    final n = bytes.length >> 1;
    final s = Int16List(n);
    for (var i = 0; i < n; i++) {
      var v = bytes[i * 2] | (bytes[i * 2 + 1] << 8);
      if (v >= 0x8000) v -= 0x10000; // 小端有符号
      s[i] = v;
    }
    return feed(s);
  }

  void _processSample(double x) {
    // ① 前端带通（直流/语音/带外噪声在这里就被滤掉）
    var fsam = _convolveInto(_preRing, _preTaps, _preIdx, x, _preCoeffs);
    if (++_preIdx >= _preTaps) _preIdx = 0;

    // ② 两路混频 + RRC 低通
    final mCos = math.cos(_mPhase);
    final mSin = math.sin(_mPhase);
    final sCos = math.cos(_sPhase);
    final sSin = math.sin(_sPhase);
    _mPhase += _mDelta;
    if (_mPhase >= 2 * math.pi) _mPhase -= 2 * math.pi;
    _sPhase += _sDelta;
    if (_sPhase >= 2 * math.pi) _sPhase -= 2 * math.pi;

    final mI = _convolveInto(_mI, _rrcTaps, _rrcIdx, fsam * mCos, _rrcCoeffs);
    final mQ = _convolveInto(_mQ, _rrcTaps, _rrcIdx, fsam * mSin, _rrcCoeffs);
    final sI = _convolveInto(_sI, _rrcTaps, _rrcIdx, fsam * sCos, _rrcCoeffs);
    final sQ = _convolveInto(_sQ, _rrcTaps, _rrcIdx, fsam * sSin, _rrcCoeffs);
    if (++_rrcIdx >= _rrcTaps) _rrcIdx = 0;

    final mAmp = math.sqrt(mI * mI + mQ * mQ);
    final sAmp = math.sqrt(sI * sI + sQ * sQ);

    // 电平表：混频把幅度减半（复单边带），×2 归一到「满幅单音 ≈ 1」
    final lv = 2.0 * (mAmp > sAmp ? mAmp : sAmp);
    _level = lv > 1.0 ? 1.0 : lv;
    if (_level > _peak) {
      _peak = _level;
    } else {
      _peak *= 0.9995;
    }

    // ③ 两路 AGC（快攻 / 慢放），把 mark、space 归一到同一量级
    final mNorm = _agc(mAmp, _mPeak, _mValley);
    if (mAmp >= _mPeak) {
      _mPeak = mAmp * 0.70 + _mPeak * 0.30;
    } else {
      _mPeak = mAmp * 0.00009 + _mPeak * 0.99991;
    }
    if (mAmp <= _mValley) {
      _mValley = mAmp * 0.70 + _mValley * 0.30;
    } else {
      _mValley = mAmp * 0.00009 + _mValley * 0.99991;
    }
    final sNorm = _agc(sAmp, _sPeak, _sValley);
    if (sAmp >= _sPeak) {
      _sPeak = sAmp * 0.70 + _sPeak * 0.30;
    } else {
      _sPeak = sAmp * 0.00009 + _sPeak * 0.99991;
    }
    if (sAmp <= _sValley) {
      _sValley = sAmp * 0.70 + _sValley * 0.30;
    } else {
      _sValley = sAmp * 0.00009 + _sValley * 0.99991;
    }

    // ④ 判决量：两路归一化幅度之差（约 −1~+1）
    final demodOut = mNorm - sNorm;
    final sign = demodOut > 0 ? 1 : (demodOut < 0 ? -1 : 0);

    // DPLL：过零（音调切换）牵引，相位回绕处（比特中心）取样
    if (sign != 0 && _lastSign != 0 && sign != _lastSign) {
      var err = _phase - _sps / 2; // 理想：切换点落在两个取样点中间
      if (err > _sps / 2) {
        err -= _sps;
      } else if (err < -_sps / 2) {
        err += _sps;
      }
      // 搜索期拉得动，锁定后只做小幅修正，避免噪声把相位拽跑
      final gain = _synced ? 0.055 : 0.20;
      _phase -= err * gain;
      if (err.abs() < _sps * 0.18) {
        _goodRun++;
        _badRun = 0;
        if (_goodRun > 24) _synced = true;
      } else {
        _badRun++;
        if (_badRun > 40) {
          _synced = false;
          _goodRun = 0;
        }
      }
    } else {
      _badRun++;
      if (_badRun > 400) {
        _synced = false;
        _goodRun = 0;
      }
    }
    if (sign != 0) _lastSign = sign;

    _phase += 1.0;
    if (_phase >= _sps) {
      _phase -= _sps;
      final tone = demodOut > 0 ? 1 : 0;
      if (_lastTone < 0) {
        _lastTone = tone;
      } else {
        // NRZI 解码：变号 = 0，不变 = 1
        final bit = tone == _lastTone ? 1 : 0;
        _lastTone = tone;
        final before = _hdlc.inFrame;
        _hdlc.feedBit(bit);
        if (before && !_hdlc.inFrame) _badFrames++;
      }
    }
  }

  /// 峰值/谷值 AGC：把输入线性归一到 −0.5~+0.5（Dire Wolf 同款做法）
  double _agc(double v, double peak, double valley) {
    if (peak <= valley + 1e-12) return 0.0;
    var x = v;
    if (x > peak) x = peak;
    if (x < valley) x = valley;
    return (x - 0.5 * (peak + valley)) / (peak - valley);
  }

  void _fill(Float64List a, double v) {
    for (var i = 0; i < a.length; i++) {
      a[i] = v;
    }
  }

  /// 环形缓冲写入 + 卷积。返回「最新采样经过滤波后」的值。
  double _convolveInto(
      Float64List ring, int taps, int idx, double sample, Float64List coeffs) {
    ring[idx] = sample;
    var sum = 0.0;
    var j = idx;
    for (var k = 0; k < taps; k++) {
      sum += ring[j] * coeffs[k];
      if (--j < 0) j = taps - 1;
    }
    return sum;
  }

  /// 带通 FIR（矩形窗，中频归一化）——与 Dire Wolf `gen_bandpass` 同式。
  static Float64List _bandpass(double f1, double f2, int taps) {
    final c = Float64List(taps);
    final center = 0.5 * (taps - 1);
    for (var j = 0; j < taps; j++) {
      final d = j - center;
      final double sinc;
      if (d == 0) {
        sinc = 2 * (f2 - f1);
      } else {
        sinc = math.sin(2 * math.pi * f2 * d) / (math.pi * d) -
            math.sin(2 * math.pi * f1 * d) / (math.pi * d);
      }
      c[j] = sinc; // 矩形窗（Dire Wolf BP_WINDOW_TRUNCATED）
    }
    // 中频归一化（不能按 DC 归一化：带通在 DC 的增益就是 0）
    final w = 2 * math.pi * (f1 + f2) / 2;
    var g = 0.0;
    for (var j = 0; j < taps; j++) {
      g += 2 * c[j] * math.cos((j - center) * w);
    }
    if (g.abs() > 1e-12) {
      for (var j = 0; j < taps; j++) {
        c[j] /= g;
      }
    }
    return c;
  }

  /// 根升余弦低通（DC 归一化为 1）
  static Float64List _rrcLowpass(double widthSym, double rolloff, double sps) {
    var taps = (widthSym * sps).round();
    if (taps.isEven) taps++;
    if (taps < 9) taps = 9;
    final c = Float64List(taps);
    final center = (taps - 1) / 2.0;
    for (var k = 0; k < taps; k++) {
      final t = (k - center) / sps;
      final a = rolloff;
      final double sinc;
      if (t.abs() < 1e-3) {
        sinc = 1.0;
      } else {
        sinc = math.sin(math.pi * t) / (math.pi * t);
      }
      final double window;
      if ((a * t).abs() > 0.499 && (a * t).abs() < 0.501) {
        window = math.pi / 4;
      } else {
        window = math.cos(math.pi * a * t) /
            (1 - math.pow(2 * a * t, 2)).toDouble();
      }
      c[k] = sinc * window;
    }
    var sum = 0.0;
    for (var k = 0; k < taps; k++) {
      sum += c[k];
    }
    if (sum.abs() > 1e-12) {
      for (var k = 0; k < taps; k++) {
        c[k] /= sum;
      }
    }
    return c;
  }
}
