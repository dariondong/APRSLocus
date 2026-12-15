library;

import 'dart:convert' show utf8;
import 'dart:typed_data';

import '../../utils/text_decode.dart';

class Kiss {
  Kiss._();

  static const int fend = 0xC0;
  static const int fesc = 0xDB;
  static const int tfend = 0xDC;
  static const int tfesc = 0xDD;

  static const int cmdTxDelay = 0x01;
  static const int cmdPersistence = 0x02;
  static const int cmdSlotTime = 0x03;
  static const int cmdTxTail = 0x04;
  static const int cmdFullDuplex = 0x05;
  static const int cmdSetHardware = 0x06;
  static const int cmdReturn = 0x0F;
  static const int cmdUnknown = 0x0F;

  static Uint8List escape(List<int> data) {
    final out = <int>[fend];
    for (final b in data) {
      if (b == fend) {
        out..add(fesc)..add(tfend);
      } else if (b == fesc) {
        out..add(fesc)..add(tfesc);
      } else {
        out.add(b);
      }
    }
    out.add(fend);
    return Uint8List.fromList(out);
  }

  static Uint8List dataFrame(int port, List<int> ax25) =>
      escape(<int>[(port & 0x0F) << 4] + ax25);

  static Uint8List paramFrame(int port, int command, int value) =>
      escape(<int>[(port & 0x0F) << 4 | (command & 0x0F), value & 0xFF]);

  static Uint8List commandFrame(int port, int command) =>
      escape(<int>[(port & 0x0F) << 4 | (command & 0x0F)]);
}

class KissFrame {
  final int port;
  final int command;

  final List<int> payload;

  const KissFrame(this.port, this.command, this.payload);

  bool get isData => command == 0;

  @override
  String toString() =>
      'KissFrame(port=$port, cmd=$command, ${payload.length}B)';
}

class KissDecoder {
  final List<int> _buf = [];
  bool _inFrame = false;
  bool _escaped = false;

  List<KissFrame> feed(List<int> bytes) {
    final out = <KissFrame>[];
    for (final b in bytes) {
      if (b == Kiss.fend) {
        if (_inFrame && _buf.isNotEmpty) {
          final f = _finish();
          if (f != null) out.add(f);
        }
        _buf.clear();
        _inFrame = true;
        _escaped = false;
        continue;
      }
      if (!_inFrame) continue;
      if (b == Kiss.fesc) {
        _escaped = true;
        continue;
      }
      if (_escaped) {
        _escaped = false;
        if (b == Kiss.tfend) {
          _buf.add(Kiss.fend);
        } else if (b == Kiss.tfesc) {
          _buf.add(Kiss.fesc);
        } else {
          _buf.add(b);
        }
        continue;
      }
      _buf.add(b);
    }
    return out;
  }

  KissFrame? _finish() {
    if (_buf.isEmpty) return null;
    final head = _buf[0];
    final port = (head >> 4) & 0x0F;
    final cmd = head & 0x0F;
    return KissFrame(port, cmd, _buf.sublist(1));
  }

  void reset() {
    _buf.clear();
    _inFrame = false;
    _escaped = false;
  }
}

class Ax25 {
  Ax25._();

  static (String, int) splitCall(String raw) {
    final s = raw.trim().toUpperCase();
    final i = s.lastIndexOf('-');
    if (i <= 0) return (s, 0);
    final ssid = int.tryParse(s.substring(i + 1));
    if (ssid == null) return (s, 0);
    return (s.substring(0, i), ssid.clamp(0, 15));
  }

  static List<int> address(String callSsid,
      {required bool last, bool dest = false}) {
    final (call, ssid) = splitCall(callSsid);
    final out = <int>[];
    final padded = call.padRight(6).substring(0, 6);
    for (var i = 0; i < 6; i++) {
      out.add((padded.codeUnitAt(i) << 1) & 0xFF);
    }
    final cr = dest ? 0x80 : 0x00;
    out.add(cr | 0x60 | ((ssid & 0x0F) << 1) | (last ? 1 : 0));
    return out;
  }

  static (String, int, bool) readAddress(List<int> b, int offset) {
    final sb = StringBuffer();
    for (var i = 0; i < 6; i++) {
      sb.writeCharCode((b[offset + i] >> 1) & 0x7F);
    }
    final ssidByte = b[offset + 6];
    final ssid = (ssidByte >> 1) & 0x0F;
    final last = (ssidByte & 0x01) == 1;
    var call = sb.toString().trim();
    if (call.isEmpty) call = '?';
    return (call, ssid, last);
  }

  static List<int>? encodeTnc2(String tnc2) {
    final gt = tnc2.indexOf('>');
    if (gt <= 0) return null;
    final src = tnc2.substring(0, gt).trim();
    final rest = tnc2.substring(gt + 1);
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    final header = rest.substring(0, colon);
    final info = rest.substring(colon + 1);
    if (src.isEmpty) return null;
    final parts = header
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && s != '*')
        .toList();
    if (parts.isEmpty) return null;
    final dest = parts.first;
    final digis = parts
        .skip(1)
        .where((d) => !d.toUpperCase().startsWith('TCPIP') && !d.toUpperCase().startsWith('TCPXX'))
        .toList();
    return encodeUi(source: src, dest: dest, digis: digis, info: info);
  }

  static List<int> encodeUi({
    required String source,
    required String dest,
    List<String> digis = const [],
    required String info,
  }) {
    final out = <int>[];
    out.addAll(address(dest, last: false, dest: true));
    out.addAll(address(source, last: digis.isEmpty));
    final lastUsed = digis.lastIndexWhere((d) => d.endsWith('*'));
    for (var i = 0; i < digis.length; i++) {
      final hop = digis[i].replaceAll('*', '');
      final addr = address(hop, last: i == digis.length - 1);
      if (i <= lastUsed) addr[6] |= 0x80;
      out.addAll(addr);
    }
    out.add(0x03);
    out.add(0xF0);
    out.addAll(utf8.encode(info));
    return out;
  }

  static String? decodeToTnc2(List<int> frame) {
    if (frame.length < 16) return null;
    var off = 0;
    final (dest, destSsid, destLast) = readAddress(frame, off);
    if (destLast) return null;
    off += 7;
    if (off + 7 > frame.length) return null;
    final (src, srcSsid, srcLast) = readAddress(frame, off);
    off += 7;
    final digis = <String>[];
    var last = destLast || srcLast;
    while (!last && off + 7 <= frame.length && digis.length < 8) {
      final (dCall, dSsid, dLast) = readAddress(frame, off);
      final used = (frame[off + 6] & 0x80) != 0;
      off += 7;
      last = dLast;
      var s = dCall;
      if (dSsid > 0) s = '$s-$dSsid';
      if (used) s = '$s*';
      digis.add(s);
    }
    if (!last || off + 2 > frame.length) return null;
    final ctrl = frame[off];
    off++;
    if ((ctrl & 0xEF) != 0x03) return null;
    if (off < frame.length) off++;
    if (off > frame.length) return null;
    final bytes = frame.sublist(off);
    final info = _decodeInfo(bytes);
    final srcFull = srcSsid > 0 ? '$src-$srcSsid' : src;
    final destFull = destSsid > 0 ? '$dest-$destSsid' : dest;
    final head = digis.isEmpty ? '$srcFull>$destFull' : '$srcFull>$destFull,${digis.join(',')}';
    return '$head:$info';
  }

  static String _decodeInfo(List<int> bytes) => decodeAprsBytes(bytes);
}
