import 'dart:convert';

import 'package:gbk_codec/gbk_codec.dart';

String decodeAprsBytes(List<int> bytes) {
  var ascii = true;
  for (final b in bytes) {
    if (b >= 0x80) {
      ascii = false;
      break;
    }
  }
  if (ascii) return String.fromCharCodes(bytes);

  try {
    return utf8.decode(bytes);
  } on FormatException {
  }

  if (_isStrictGbk(bytes)) return gbk_bytes.decode(bytes);

  return _decodeMixed(bytes);
}

bool _isStrictGbk(List<int> bytes) {
  var i = 0;
  while (i < bytes.length) {
    final b = bytes[i];
    if (b < 0x80) {
      i++;
      continue;
    }
    if (i + 1 >= bytes.length || !_isGbkPair(b, bytes[i + 1])) return false;
    i += 2;
  }
  return true;
}

bool _isGbkPair(int lead, int trail) =>
    lead >= 0x81 && lead <= 0xFE && trail >= 0x40 && trail <= 0xFE && trail != 0x7F;

String _decodeMixed(List<int> bytes) {
  final out = StringBuffer();
  var i = 0;
  while (i < bytes.length) {
    final b = bytes[i];
    if (b < 0x80) {
      out.writeCharCode(b);
      i++;
      continue;
    }
    final n = _utf8SeqLen(bytes, i);
    if (n > 0) {
      out.write(utf8.decode(bytes.sublist(i, i + n)));
      i += n;
    } else if (i + 1 < bytes.length && _isGbkPair(b, bytes[i + 1])) {
      out.write(gbk_bytes.decode(bytes.sublist(i, i + 2)));
      i += 2;
    } else {
      out.writeCharCode(b);
      i++;
    }
  }
  return out.toString();
}

int _utf8SeqLen(List<int> bytes, int i) {
  final b = bytes[i];
  final int n;
  if (b >= 0xC2 && b <= 0xDF) {
    n = 2;
  } else if (b >= 0xE0 && b <= 0xEF) {
    n = 3;
  } else if (b >= 0xF0 && b <= 0xF4) {
    n = 4;
  } else {
    return 0;
  }
  if (i + n > bytes.length) return 0;
  try {
    utf8.decode(bytes.sublist(i, i + n));
    return n;
  } on FormatException {
    return 0;
  }
}
