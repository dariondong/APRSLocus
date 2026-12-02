/// TNC 链路上的「帧格式」
///
/// 同一条串口/蓝牙链路上，不同 TNC 送的字节流有两种常见形态：
///
///   * **KISS**：`0xC0` 帧界 + 命令字节 + 转义，里面是**不含 FCS** 的 AX.25 帧。
///     绝大多数 KISS TNC、Direwolf、蓝牙 TNC 走这个。
///   * **AX.25 HDLC 原始帧**：`0x7E` flag + 位填充后的地址/控制/PID/信息 +
///     **2 字节 FCS** + `0x7E`。八重洲内置 TNC 的 DATA/PACKET 输出常见这种。
///
/// 本文件只做「字节流 ↔ AX.25 帧（不含 FCS）」的转换，不碰 TNC2 文本解析。
/// 这样 `TncLink` 的收发逻辑、日志、发射自检都不需要知道底层是哪种格式。
library;

import 'dart:typed_data';

import 'afsk.dart' show Hdlc, HdlcDecoder;
import 'kiss.dart';

/// 用户可选的链路帧格式。
enum TncFramingMode {
  /// 标准 KISS（默认，兼容绝大多数 TNC）
  kiss,

  /// AX.25 HDLC 原始帧（带 FCS 和位填充）
  ax25Hdlc;

  String get wireName => this == TncFramingMode.kiss ? 'kiss' : 'ax25';

  static TncFramingMode fromWire(Object? value) {
    final v = value?.toString().trim().toLowerCase();
    return v == 'ax25' || v == 'ax25-hdlc' || v == 'hdlc'
        ? TncFramingMode.ax25Hdlc
        : TncFramingMode.kiss;
  }
}

/// 链路帧格式的统一接口。
abstract class TncFraming {
  /// 供日志/UI 展示的名字（未本地化）
  String get name;

  /// KISS 参数帧（TxDelay/P/SlotTime 等）是否适用。
  /// 原始 HDLC 由电台自己控制发射时序，下发 KISS 参数没有意义。
  bool get supportsKissParams;

  /// KISS 控制帧（命令响应）回调；原始 HDLC 模式不会触发。
  void Function(int command, List<int> payload)? onControl;

  /// 增量喂入链路字节，返回本次完整解出的 AX.25 帧（不含 FCS）。
  List<Uint8List> feed(List<int> bytes);

  /// 把 AX.25 帧（不含 FCS）编码成链路字节。
  Uint8List encode(List<int> ax25, {int port = 0});

  /// 清空解析状态（连接/重连时调用）。
  void reset();
}

/// 标准 KISS。
class KissFraming implements TncFraming {
  final KissDecoder _dec = KissDecoder();

  @override
  String get name => 'KISS';

  @override
  bool get supportsKissParams => true;

  @override
  void Function(int command, List<int> payload)? onControl;

  @override
  List<Uint8List> feed(List<int> bytes) {
    final out = <Uint8List>[];
    for (final f in _dec.feed(bytes)) {
      if (f.isData) {
        out.add(Uint8List.fromList(f.payload));
      } else {
        onControl?.call(f.command, f.payload);
      }
    }
    return out;
  }

  @override
  Uint8List encode(List<int> ax25, {int port = 0}) =>
      Kiss.dataFrame(port, ax25);

  @override
  void reset() => _dec.reset();
}

/// AX.25 HDLC 原始帧。
///
/// 兼容两种设备输出：
///   1. **带位填充的原始比特流**（最常见）：按 LSB-first 把每个字节拆成
///      8 个比特，交给 [HdlcDecoder]。它负责 flag 检测、去位填充、abort、
///      FCS 校验和去 FCS。
///   2. **已去位填充、只保留 0x7E 帧界的字节流**：按 0x7E 切帧后直接
///      `Hdlc.checkFcs()`。这种输出不需要再拆比特，否则会把合法数据位
///      当成填充位删掉。
///
/// 两种解析同时跑：如果字节流里出现了 FCS 正确的 0x7E 块，优先用它；
/// 否则用位解码器的结果。这样用户不需要知道电台固件到底做到哪一层。
class Ax25HdlcFraming implements TncFraming {
  final List<Uint8List> _bitFrames = [];
  late final HdlcDecoder _bit = HdlcDecoder(onFrame: _bitFrames.add);

  final List<int> _byteBuf = [];
  final List<Uint8List> _byteFrames = [];
  bool _inByteFrame = false;

  /// 最近一次成功解出的帧来自“已去位填充”的字节流。
  /// 发送时跟着对端的实际格式走：去填充设备通常也期望 0x7E + 原始帧 + 0x7E，
  /// 而不是再替它做一遍位填充。
  bool _stripped = false;

  @override
  String get name => 'AX.25 HDLC';

  @override
  bool get supportsKissParams => false;

  @override
  void Function(int command, List<int> payload)? onControl;

  /// 位填充后的原始字节流：HDLC 的 flag 可以跨字节边界，必须按比特解析。
  /// 已去填充的字节流：flag 是完整的 0x7E 字节，按字节切即可。
  @override
  List<Uint8List> feed(List<int> bytes) {
    _bitFrames.clear();
    _byteFrames.clear();
    for (final raw in bytes) {
      final b = raw & 0xFF;
      _feedByteFrame(b);
      for (var i = 0; i < 8; i++) {
        _bit.feedBit((b >> i) & 1);
      }
    }
    // 字节级解析命中说明对端已经去过填充，位解码器的结果可能是噪声。
    if (_byteFrames.isNotEmpty) {
      _stripped = true;
      return List<Uint8List>.of(_byteFrames);
    }
    if (_bitFrames.isNotEmpty) _stripped = false;
    return List<Uint8List>.of(_bitFrames);
  }

  void _feedByteFrame(int b) {
    if (b == Hdlc.flag) {
      if (_inByteFrame &&
          _byteBuf.length >= HdlcDecoder.minFrame + 2 &&
          Hdlc.checkFcs(_byteBuf)) {
        _byteFrames.add(
          Uint8List.fromList(_byteBuf.sublist(0, _byteBuf.length - 2)),
        );
      }
      _byteBuf.clear();
      _inByteFrame = true;
      return;
    }
    if (!_inByteFrame) return;
    _byteBuf.add(b);
    // 噪声/失步：超过最大帧长立刻丢弃，别把内存撑爆。
    if (_byteBuf.length > HdlcDecoder.maxFrame + 2) {
      _byteBuf.clear();
      _inByteFrame = false;
    }
  }

  @override
  Uint8List encode(List<int> ax25, {int port = 0}) {
    if (_stripped) {
      // 对端输出的是“已去填充”的 0x7E 字节流：发送同样用 3 个前导 flag +
      // 原始 AX.25 帧（含 FCS）+ 2 个尾部 flag，不再做位填充。
      return Uint8List.fromList(<int>[
        Hdlc.flag, Hdlc.flag, Hdlc.flag,
        ...Hdlc.appendFcs(ax25),
        Hdlc.flag, Hdlc.flag,
      ]);
    }
    // 串口原始 HDLC：前导 3 个 flag 帮助对端同步，尾部 2 个 flag。
    // 位流打包成字节时，最后一个字节的空位必须补 1（HDLC 空闲态），
    // 补 0 会制造出额外的 0 比特，破坏 flag/abort 语义。
    final bits = Hdlc.frameBits(ax25, preambleFlags: 3, tailFlags: 2);
    return _packBits(bits);
  }

  static Uint8List _packBits(List<int> bits) {
    final out = Uint8List((bits.length + 7) >> 3);
    for (var i = 0; i < bits.length; i++) {
      if ((bits[i] & 1) != 0) out[i >> 3] |= 1 << (i & 7);
    }
    final rem = bits.length & 7;
    if (rem != 0) {
      out[out.length - 1] |= (0xFF << rem) & 0xFF;
    }
    return out;
  }

  @override
  void reset() {
    _bit.reset();
    _bitFrames.clear();
    _byteBuf.clear();
    _byteFrames.clear();
    _inByteFrame = false;
    _stripped = false;
  }
}

TncFraming createTncFraming(TncFramingMode mode) =>
    mode == TncFramingMode.ax25Hdlc ? Ax25HdlcFraming() : KissFraming();
