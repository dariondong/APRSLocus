library;

import 'dart:typed_data';

Int16List decodePcm16LittleEndian(Uint8List bytes) {
  final count = bytes.length ~/ 2;
  final out = Int16List(count);
  for (var i = 0; i < count; i++) {
    final low = bytes[i * 2];
    final high = bytes[i * 2 + 1];
    final value = (high << 8) | low;
    out[i] = value >= 0x8000 ? value - 0x10000 : value;
  }
  return out;
}

Uint8List encodePcm16LittleEndian(Int16List samples) {
  final out = Uint8List(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    final value = samples[i] & 0xffff;
    out[i * 2] = value & 0xff;
    out[i * 2 + 1] = (value >> 8) & 0xff;
  }
  return out;
}
