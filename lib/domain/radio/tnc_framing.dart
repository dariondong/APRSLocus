library;

import 'dart:convert';
import 'dart:typed_data';

import 'afsk_codec.dart' show Hdlc, HdlcDecoder;
import 'kiss_codec.dart';

enum TncFramingMode {
  kiss,

  ax25Hdlc,

  uvK10,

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

abstract class TncFraming {
  String get name;

  bool get supportsKissParams;

  bool get supportsTx => true;

  void Function(List<int> payload)? onRaw;

  void Function(int command, List<int> payload)? onControl;

  List<Uint8List> feed(List<int> bytes);

  Uint8List encode(List<int> ax25, {int port = 0});

  void reset();
}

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

class Ax25HdlcFraming implements TncFraming {
  final List<Uint8List> _bitFrames = [];
  late final HdlcDecoder _bit = HdlcDecoder(onFrame: _bitFrames.add);

  final List<int> _byteBuf = [];
  final List<Uint8List> _byteFrames = [];
  bool _inByteFrame = false;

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
    if (_byteBuf.length > HdlcDecoder.maxFrame + 2) {
      _byteBuf.clear();
      _inByteFrame = false;
    }
  }

  @override
  Uint8List encode(List<int> ax25, {int port = 0}) {
    if (_stripped) {
      return Uint8List.fromList(<int>[
        Hdlc.flag, Hdlc.flag, Hdlc.flag,
        ...Hdlc.appendFcs(ax25),
        Hdlc.flag, Hdlc.flag,
      ]);
    }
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

class UvK10Framing implements TncFraming {
  bool usbCps = false;

  static const _usbKey = [
    0x16, 0x6C, 0x14, 0xE6, 0x2E, 0x91, 0x0D, 0x40,
    0x21, 0x35, 0xD5, 0x40, 0x13, 0x03, 0xE9, 0x80,
  ];
  static const List<int> _xorKey = <int>[
    0x7D, 0x18, 0x20, 0x7F, 0x0E, 0xD1, 0x41, 0xEE,
    0xA3, 0x4D, 0x29, 0x2E, 0x84, 0xF2, 0xA8, 0x71,
  ];

  static const int _maxPayload = 1024;

  final List<int> _buf = <int>[];
  final Set<Uint8List> _nativeFrames = Set<Uint8List>.identity();

  bool isNativeAx25(Uint8List frame) => _nativeFrames.contains(frame);

  void Function()? onPossiblyTruncated;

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
    for (final candidate in <List<int>>[payload, _xor(payload)]) {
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

class TextAprsFraming implements TncFraming {
  final StringBuffer _buf = StringBuffer();
  String? _header;
  DateTime? _headerAt;

  static const Duration _pairTimeout = Duration(seconds: 3);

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
    if (header == null) return null;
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
