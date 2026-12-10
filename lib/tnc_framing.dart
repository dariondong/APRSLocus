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

import 'dart:convert';
import 'dart:typed_data';

import 'afsk.dart' show Hdlc, HdlcDecoder;
import 'kiss.dart';

/// 用户可选的链路帧格式。
enum TncFramingMode {
  /// 标准 KISS（默认，兼容绝大多数 TNC）
  kiss,

  /// AX.25 HDLC 原始帧（带 FCS 和位填充）
  ax25Hdlc,

  /// 泉盛 UV-K10 Pro 的 BLE 自定义帧（AB CD … DC BA），只读取 APRS
  uvK10,

  /// 电台 PC / GPS 口输出的**行式文本 APRS**：
  ///   头行 `SRC>DST,PATH [时间] <UI>:` + 下一行信息体。
  /// 常见于八重洲等内置 TNC 的「文本输出」模式；只收不发。
  textAprs;

  String get wireName => switch (this) {
        TncFramingMode.kiss => 'kiss',
        TncFramingMode.ax25Hdlc => 'ax25',
        TncFramingMode.uvK10 => 'uvk10',
        TncFramingMode.textAprs => 'text',
      };

  static TncFramingMode fromWire(Object? value) {
    final v = value?.toString().trim().toLowerCase();
    if (v == 'uvk10' || v == 'k10' || v == 'quansheng') {
      return TncFramingMode.uvK10;
    }
    if (v == 'text' || v == 'textaprs' || v == 'text-aprs' || v == 'line') {
      return TncFramingMode.textAprs;
    }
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

  /// 是否支持从本应用发送。泉盛 K10 Pro 的自定义 BLE 帧目前只做接收。
  bool get supportsTx => true;

  /// 原始 payload 回调，供 K10 等自定义帧在无法解析时写日志。
  void Function(List<int> payload)? onRaw;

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
  bool get supportsTx => true;

  @override
  void Function(int command, List<int> payload)? onControl;

  @override
  void Function(List<int> payload)? onRaw;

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
  bool get supportsTx => true;

  @override
  void Function(int command, List<int> payload)? onControl;

  @override
  void Function(List<int> payload)? onRaw;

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

/// 泉盛 Quansheng UV-K10 Pro 的 BLE 自定义帧。
///
/// 帧格式（逆向报告 A.2）：
///   `AB CD len_lo len_hi payload... crc_lo crc_hi DC BA`
/// - CRC-16/X.25（初值 0xFFFF、多项式 0x8408、结果取反）
/// - payload 可能是 APRS TNC2 文本，也可能是 AX.25 原始帧；
///   某些固件分支还会用 16 字节密钥做 XOR，这里两种都尝试。
///
/// 只做接收：K10 Pro 的发送路径还没有可靠验证，避免误发。
class UvK10Framing implements TncFraming {
  bool usbCps = false;

  static const _usbKey = [
    0x16, 0x6C, 0x14, 0xE6, 0x2E, 0x91, 0x0D, 0x40,
    0x21, 0x35, 0xD5, 0x40, 0x13, 0x03, 0xE9, 0x80,
  ];
  /// 逆向报告附录 A.4 的 16 字节 XOR 密钥。
  static const List<int> _xorKey = <int>[
    0x7D, 0x18, 0x20, 0x7F, 0x0E, 0xD1, 0x41, 0xEE,
    0xA3, 0x4D, 0x29, 0x2E, 0x84, 0xF2, 0xA8, 0x71,
  ];

  static const int _maxPayload = 1024;

  final List<int> _buf = <int>[];
  final Set<Uint8List> _nativeFrames = Set<Uint8List>.identity();

  /// Text fallback frames are for display only, not lossless RF relay.
  bool isNativeAx25(Uint8List frame) => _nativeFrames.contains(frame);

  // Stock 0x02E1 clips longer RF packets to 128 bytes with no truncation bit.
  // Drop ambiguous reports before *any* RF processing, including iGate/ACK.
  void Function()? onPossiblyTruncated;

  /// 写频应答与位置上报共用 BLE 通知，分别送给各自的解析器。
  void Function(Uint8List body)? onCpsReply;

  @override
  String get name => 'Quansheng K10 Pro';

  @override
  bool get supportsKissParams => false;

  @override
  bool get supportsTx => false;

  @override
  void Function(int command, List<int> payload)? onControl;

  @override
  void Function(List<int> payload)? onRaw;

  @override
  List<Uint8List> feed(List<int> bytes) {
    _nativeFrames.clear();
    _buf.addAll(bytes);
    final out = <Uint8List>[];
    while (true) {
      final start = _headerIndex();
      if (start < 0) {
        if (_buf.length > 1) _buf.removeRange(0, _buf.length - 1);
        break;
      }
      if (start > 0) _buf.removeRange(0, start);
      if (_buf.length < 4) break;
      final len = _buf[2] | (_buf[3] << 8);
      if (len <= 0 || len > _maxPayload) {
        _buf.removeAt(0);
        continue;
      }
      final total = 4 + len + 4;
      if (_buf.length < total) break;
      final body = _buf.sublist(4, 6 + len);
      if (usbCps) _whitenUsb(body);
      final payload = body.sublist(0, len);
      final crc = body[len] | (body[len + 1] << 8);
      final tail0 = _buf[total - 2];
      final tail1 = _buf[total - 1];
      final ok = tail0 == 0xDC &&
          tail1 == 0xBA &&
          (crc == _crc(payload) ||
              (usbCps && crc == 0xFFFF && _isCpsReply(payload)));
      if (!ok) {
        _buf.removeAt(0);
        continue;
      }
      _buf.removeRange(0, total);
      if (_isCpsReply(payload)) {
        onCpsReply?.call(Uint8List.fromList(payload));
        continue;
      }
      if (usbCps) continue;
      final decoded = _decodePayload(payload);
      if (decoded != null) {
        final (frame, native) = decoded;
        out.add(frame);
        if (native) _nativeFrames.add(frame);
      } else {
        onRaw?.call(payload);
      }
    }
    return out;
  }

  int _headerIndex() {
    for (var i = 0; i + 1 < _buf.length; i++) {
      if (_buf[i] == 0xAB && _buf[i + 1] == 0xCD) return i;
    }
    return -1;
  }

  static int _crc(List<int> data) => Hdlc.crc16X25(data) ^ 0xFFFF;

  static Uint8List encodeCps(Uint8List body, {bool usb = false}) {
    final wire = Uint8List(body.length + 8);
    final view = ByteData.sublistView(wire);
    view.setUint16(0, 0xABCD);
    view.setUint16(2, body.length, Endian.little);
    wire.setRange(4, 4 + body.length, body);
    view.setUint16(4 + body.length, _crc(body), Endian.little);
    if (usb) _whitenUsb(Uint8List.sublistView(wire, 4, wire.length - 2));
    view.setUint16(6 + body.length, 0xDCBA);
    return wire;
  }

  static void _whitenUsb(List<int> data) {
    for (var index = 0; index < data.length; index++) {
      data[index] ^= _usbKey[index % _usbKey.length];
    }
  }

  static bool _isCpsReply(List<int> body) {
    if (body.length < 4 || (body[2] | body[3] << 8) != body.length - 4) return false;
    return switch (body[0] | body[1] << 8) {
      0x02BD => body.length == 56,
      0x02C4 => body.length > 12 && body.length <= 140,
      0x02C6 => body.length == 8,
      0x02DE => body.length == 8,
      _ => false,
    };
  }

  (Uint8List, bool)? _decodePayload(List<int> payload) {
    // 先按明文试；再按报告里的 16 字节 XOR 试。
    for (final candidate in <List<int>>[payload, _xor(payload)]) {
      // 原厂 0x02E1 在 8 字节头后附带固定的 128 字节数据区。
      // 偏移 4 的有效长度仅计算 AX.25 数据，不含尾部填充。
      if (candidate.length >= 8 &&
          candidate[0] == 0xE1 && candidate[1] == 0x02) {
        final commandLength = candidate[2] | (candidate[3] << 8);
        final frameLength = candidate[4] | (candidate[5] << 8);
        if (commandLength != candidate.length - 4 ||
            frameLength == 0 || frameLength > 128 ||
            8 + frameLength > candidate.length) {
          continue;
        }
        if (frameLength == 128) {
          onPossiblyTruncated?.call();
          return null;
        }
        final frame = candidate.sublist(8, 8 + frameLength);
        if (Ax25.decodeToTnc2(frame) != null) {
          return (Uint8List.fromList(frame), true);
        }
        continue;
      }
      final text = _asText(candidate);
      if (text.contains('>') && text.contains(':')) {
        final frame = Ax25.encodeTnc2(text);
        if (frame != null) return (Uint8List.fromList(frame), false);
      }
      if (Ax25.decodeToTnc2(candidate) != null) {
        return (Uint8List.fromList(candidate), true);
      }
    }
    return null;
  }

  static List<int> _xor(List<int> data) {
    final out = List<int>.filled(data.length, 0);
    for (var i = 0; i < data.length; i++) {
      out[i] = data[i] ^ _xorKey[i % _xorKey.length];
    }
    return out;
  }

  static String _asText(List<int> data) {
    final end = data.indexOf(0);
    final bytes = end >= 0 ? data.sublist(0, end) : data;
    return latin1.decode(bytes, allowInvalid: true).trim();
  }

  @override
  Uint8List encode(List<int> ax25, {int port = 0}) => Uint8List(0);

  @override
  void reset() {
    _buf.clear();
    _nativeFrames.clear();
  }
}

/// 电台 PC / GPS 口输出的**行式文本 APRS**（不是 TNC，也不做 AX.25 转换）。
///
/// 电台把收到的报文以两行文本吐出（八重洲内置 TNC 的文本输出常见）：
/// ```text
/// BG6KJB>DM9100,WIDE1,WIDE2 [26/12/05 17:10:02] <UI>:
/// !3439.88N/11224.60E-439.875 -9 T88.5
/// ```
/// [feedLines] 把「头行 + 下一行」直接拼成 TNC2 文本返回，由 TncLink 原样
/// 送进解析管线 —— 不组 AX.25、不封 KISS。只收不发。
class TextAprsFraming implements TncFraming {
  final StringBuffer _buf = StringBuffer();
  String? _header;
  DateTime? _headerAt;

  /// 头行最长等待时间：超时丢弃，避免「头行 + 无关行」拼成报文。
  static const Duration _pairTimeout = Duration(seconds: 3);

  /// 头行：`SRC>DST,PATH [时间] <UI>:`（`<UI R>` / `<UI C>` 也认）
  static final RegExp headerRe =
      RegExp(r'^([A-Z0-9\-\*>]+>.+?)\s+\[[^\]]*\]\s+<[^>]*>:\s*$');

  @override
  String get name => '文本 APRS';

  @override
  bool get supportsKissParams => false;

  @override
  bool get supportsTx => false;

  @override
  void Function(int command, List<int> payload)? onControl;

  @override
  void Function(List<int> payload)? onRaw;

  /// 喂入字节，返回本次拼好的 TNC2 行（不是 AX.25 帧）。
  List<String> feedLines(List<int> bytes) {
    _buf.write(utf8.decode(bytes, allowMalformed: true));
    final out = <String>[];
    final text = _buf.toString();
    var start = 0;
    for (var i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) != 0x0A) continue;
      final line = text.substring(start, i).replaceAll('\r', '');
      start = i + 1;
      final tnc2 = _onLine(line);
      if (tnc2 != null) out.add(tnc2);
    }
    final rest = text.substring(start);
    _buf.clear();
    _buf.write(rest);
    if (_header != null &&
        DateTime.now().difference(_headerAt ?? DateTime.now()) > _pairTimeout) {
      _header = null;
      _headerAt = null;
    }
    return out;
  }

  String? _onLine(String line) {
    if (line.trim().isEmpty) return null;
    final m = headerRe.firstMatch(line.trim());
    if (m != null) {
      _header = m.group(1);
      _headerAt = DateTime.now();
      return null;
    }
    final header = _header;
    if (header == null) return null; // 孤立信息行：丢弃
    _header = null;
    _headerAt = null;
    return '$header:$line';
  }

  @override
  List<Uint8List> feed(List<int> bytes) => const [];

  @override
  Uint8List encode(List<int> ax25, {int port = 0}) => Uint8List(0);

  @override
  void reset() {
    _buf.clear();
    _header = null;
    _headerAt = null;
  }
}

TncFraming createTncFraming(TncFramingMode mode) => switch (mode) {
      TncFramingMode.ax25Hdlc => Ax25HdlcFraming(),
      TncFramingMode.uvK10 => UvK10Framing(),
      TncFramingMode.textAprs => TextAprsFraming(),
      TncFramingMode.kiss => KissFraming(),
    };
