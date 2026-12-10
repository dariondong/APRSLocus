import 'dart:typed_data';

import 'package:gbk_codec/gbk_codec.dart';

/// UV-K10 Pro 原厂 APRS 配置。偏移相对于外置 NOR 的 0x1E000。
enum K10AprsField {
  gap(0x03),
  messageId(0x04),
  source(0x05),
  symbol(0x06),
  filter(0x07),
  sidetone(0x08),
  bandwidth(0x09),
  toneType(0x0A),
  power(0x0B),
  preamble(0x0C, 2),
  localSsid(0x0E),
  destinationSsid(0x0F),
  toneValue(0x10, 4),
  altitude(0x14, 4),
  latitude(0x18, 4),
  longitude(0x1C, 4),
  interval(0x22, 2),
  format(0x24),
  autoReply(0x25),
  replyDelay(0x26),
  localCall(0x28, 6),
  destination(0x30, 6),
  path(0x38, 48),
  comment(0x70, 48),
  frequency1(0xA8, 4),
  frequency2(0xAC, 4),
  frequency3(0xB0, 4),
  frequency4(0xB4, 4),
  frequency5(0xB8, 4),
  frequency6(0xBC, 4),
  frequency7(0xC0, 4),
  frequency8(0xC4, 4),
  replyText(0xC8, 48);

  const K10AprsField(this.offset, [this.length = 1]);

  final int offset;
  final int length;

  Iterable<int> get offsets sync* {
    for (var i = offset; i < offset + length; i++) {
      yield i;
    }
    if (this == latitude) yield 0x20;
    if (this == longitude) yield 0x21;
  }

  static const frequencies = [
    frequency1,
    frequency2,
    frequency3,
    frequency4,
    frequency5,
    frequency6,
    frequency7,
    frequency8,
  ];
}

class K10AprsInputError implements Exception {
  const K10AprsInputError(this.field);

  final K10AprsField field;
}

typedef K10StoredReport = ({
  int sequence,
  DateTime time,
  int kind,
  String sender,
});

K10StoredReport? decodeK10StoredReport(Uint8List page) {
  if (page.length != 128) return null;
  final view = ByteData.sublistView(page);
  final sequence = view.getUint32(0, Endian.little);
  final kind = page[20];
  if (sequence > 0x7FFFFFFF || kind >= 8) return null;
  final sender = String.fromCharCodes(
    page.sublist(31, 37).map((byte) => byte >> 1),
  ).trim();
  if (!RegExp(r'^[A-Z0-9]{1,6}$').hasMatch(sender)) return null;
  final ssid = (page[37] >> 1) & 15;
  return (
    sequence: sequence,
    time: DateTime.fromMillisecondsSinceEpoch(
      view.getUint32(4, Endian.little) * 1000,
    ),
    kind: kind,
    sender: ssid == 0 ? sender : '$sender-$ssid',
  );
}

class K10AprsChannel {
  K10AprsChannel(this.number, Uint8List bytes)
    : _bytes = Uint8List.fromList(bytes);

  final int number;
  final Uint8List _bytes;
  int get ptt => _bytes[0x08];
  int get preset => _bytes[0x09];
  bool get receive => _bytes[0x3D] == 1;
  double get frequency =>
      ByteData.sublistView(_bytes).getUint32(0, Endian.little) / 100000;

  Uint8List copyBytes() => Uint8List.fromList(_bytes);

  Uint8List edit({
    required bool receive,
    required int ptt,
    required int preset,
  }) {
    if ((ptt != this.ptt && (ptt < 0 || ptt > 2)) ||
        (preset != this.preset && (preset < 0 || preset > 7))) {
      throw ArgumentError('Invalid APRS channel selection');
    }
    final bytes = copyBytes()
      ..[0x08] = ptt
      ..[0x09] = preset;
    if (receive != this.receive) bytes[0x3D] = receive ? 1 : 0;
    return bytes;
  }
}

class K10AprsConfig {
  static const address = 0x1E000;
  static const size = 256;

  K10AprsConfig(List<int> data) : _bytes = Uint8List.fromList(data) {
    if (data.length != size) throw ArgumentError.value(data.length, 'length');
  }

  final Uint8List _bytes;

  Uint8List copyBytes() => Uint8List.fromList(_bytes);

  int _number(K10AprsField field) {
    final view = ByteData.sublistView(_bytes);
    return switch (field.length) {
      1 => view.getUint8(field.offset),
      2 => view.getUint16(field.offset, Endian.little),
      4 => view.getUint32(field.offset, Endian.little),
      _ => throw ArgumentError.value(field),
    };
  }

  String value(K10AprsField field) {
    switch (field) {
      case K10AprsField.localCall:
      case K10AprsField.destination:
      case K10AprsField.path:
      case K10AprsField.comment:
      case K10AprsField.replyText:
        if (field == K10AprsField.destination && _bytes[field.offset] == 0xFF) {
          return 'APQSK8';
        }
        final bytes = _bytes
            .sublist(field.offset, field.offset + field.length)
            .takeWhile((byte) => byte != 0 && byte != 0xFF)
            .toList();
        return bytes.every((byte) => byte < 0x80)
            ? String.fromCharCodes(bytes)
            : gbk_bytes.decode(bytes);
      case K10AprsField.latitude:
      case K10AprsField.longitude:
        final latitude = field == K10AprsField.latitude;
        final raw = _number(field);
        final direction = _bytes[latitude ? 0x20 : 0x21];
        final degrees = raw ~/ 1000000;
        final minutes = raw % 1000000;
        final limit = latitude ? 90 : 180;
        final positive = latitude ? 78 : 69;
        final negative = latitude ? 83 : 87;
        if (degrees > limit ||
            minutes >= 600000 ||
            (degrees == limit && minutes != 0) ||
            ![0, 1, positive, negative].contains(direction)) {
          return '';
        }
        final sign = direction == negative ? -1 : 1;
        return (sign * (degrees + minutes / 600000)).toStringAsFixed(6);
      case K10AprsField.toneValue:
        return switch (_number(K10AprsField.toneType)) {
          1 => (_number(field) / 10).toStringAsFixed(1),
          2 || 3 => _number(field).toRadixString(8).padLeft(3, '0'),
          _ => _number(field).toString(),
        };
      default:
        final raw = _number(field);
        if (K10AprsField.frequencies.contains(field)) {
          return raw == 0 || raw == 0xFFFFFFFF
              ? ''
              : (raw / 100000).toStringAsFixed(5);
        }
        if (field == K10AprsField.altitude && raw > 300000) return '';
        return raw.toString();
    }
  }

  K10AprsConfig edit(Map<K10AprsField, String> changes) {
    final result = K10AprsConfig(_bytes);
    final view = ByteData.sublistView(result._bytes);
    final tone = changes.containsKey(K10AprsField.toneType)
        ? _boundedInt(
            K10AprsField.toneType,
            changes[K10AprsField.toneType]!,
            0,
            5,
          )
        : _number(K10AprsField.toneType);
    for (final change in changes.entries) {
      final field = change.key;
      final value = switch (field) {
        K10AprsField.comment || K10AprsField.replyText => change.value,
        _ => change.value.trim(),
      };
      switch (field) {
        case K10AprsField.localCall:
        case K10AprsField.destination:
        case K10AprsField.path:
        case K10AprsField.comment:
        case K10AprsField.replyText:
          final bytes = _text(field, value);
          result._bytes.fillRange(field.offset, field.offset + field.length, 0);
          result._bytes.setRange(
            field.offset,
            field.offset + bytes.length,
            bytes,
          );
        case K10AprsField.latitude:
        case K10AprsField.longitude:
          final latitude = field == K10AprsField.latitude;
          final coordinate = double.tryParse(value);
          final limit = latitude ? 90 : 180;
          if (coordinate == null ||
              !coordinate.isFinite ||
              coordinate.abs() > limit) {
            throw K10AprsInputError(field);
          }
          view.setUint32(
            field.offset,
            _radioCoordinate(coordinate),
            Endian.little,
          );
          result._bytes[latitude ? 0x20 : 0x21] = _hemisphere(
            coordinate,
            latitude,
          );
        default:
          final number = _encodeNumber(field, value, tone);
          switch (field.length) {
            case 1:
              view.setUint8(field.offset, number);
            case 2:
              view.setUint16(field.offset, number, Endian.little);
            case 4:
              view.setUint32(field.offset, number, Endian.little);
          }
      }
    }
    if (changes[K10AprsField.source]?.trim() == '1') {
      for (final field in [
        K10AprsField.latitude,
        K10AprsField.longitude,
        K10AprsField.altitude,
      ]) {
        if (result.value(field).isEmpty) throw K10AprsInputError(field);
      }
    }
    if (changes.containsKey(K10AprsField.toneType) &&
        tone != 0 &&
        !changes.containsKey(K10AprsField.toneValue)) {
      _encodeNumber(
        K10AprsField.toneValue,
        result.value(K10AprsField.toneValue),
        tone,
      );
    }
    return result;
  }

  static List<int> _text(K10AprsField field, String value) {
    if (field == K10AprsField.localCall || field == K10AprsField.destination) {
      final call = value.toUpperCase();
      if (!RegExp(r'^[A-Z0-9]{0,6}$').hasMatch(call)) {
        throw K10AprsInputError(field);
      }
      return call.codeUnits;
    }
    if (field == K10AprsField.path) {
      final hops = value.isEmpty
          ? <String>[]
          : value.toUpperCase().split(',').map((v) => v.trim()).toList();
      final hopPattern = RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');
      final path = hops.join(',');
      if (hops.length > 8 ||
          path.length > field.length ||
          hops.any((hop) => !hopPattern.hasMatch(hop))) {
        throw K10AprsInputError(field);
      }
      return path.codeUnits;
    }
    if (value.codeUnits.any((code) => code < 32 || code == 127)) {
      throw K10AprsInputError(field);
    }
    try {
      final bytes = gbk_bytes.encode(value);
      if (bytes.length <= field.length &&
          bytes.every((byte) => byte <= 0xFF) &&
          gbk_bytes.decode(bytes) == value) {
        return bytes;
      }
    } on FormatException {
      // 原厂文本字段以 GBK 字节计数，不能把无法编码的字符替换为问号后写入。
    }
    throw K10AprsInputError(field);
  }

  static int _boundedInt(
    K10AprsField field,
    String value,
    int min,
    int max, {
    int radix = 10,
  }) {
    final number = int.tryParse(value, radix: radix);
    if (number == null || number < min || number > max) {
      throw K10AprsInputError(field);
    }
    return number;
  }

  static int _encodeNumber(K10AprsField field, String value, int tone) {
    if (K10AprsField.frequencies.contains(field)) {
      if (value.isEmpty || value == '0') return 0;
      final mhz = double.tryParse(value);
      if (mhz == null ||
          !mhz.isFinite ||
          mhz < 25 ||
          mhz > 580 ||
          (mhz > 76 && mhz < 108)) {
        throw K10AprsInputError(field);
      }
      final units = (mhz * 100000).round();
      if ((mhz * 100000 - units).abs() > 0.000001) {
        throw K10AprsInputError(field);
      }
      return units;
    }
    if (field == K10AprsField.toneValue) {
      if (tone == 1) {
        final hz = double.tryParse(value);
        if (hz == null || !hz.isFinite || hz < 60 || hz > 260) {
          throw K10AprsInputError(field);
        }
        return (hz * 10).round();
      }
      final (radix, max) = switch (tone) {
        2 || 3 => (8, 0x1FF),
        4 => (10, 0x7FFFFF),
        5 => (10, 0xFFFFFF),
        _ => (10, 0),
      };
      return _boundedInt(field, value, 0, max, radix: radix);
    }
    final (min, max) = switch (field) {
      K10AprsField.gap || K10AprsField.replyDelay => (0, 60),
      K10AprsField.source => (0, 2),
      K10AprsField.symbol => (0, 147),
      K10AprsField.filter => (0, 255),
      K10AprsField.toneType => (0, 5),
      K10AprsField.preamble => (30, 1000),
      K10AprsField.localSsid || K10AprsField.destinationSsid => (0, 15),
      K10AprsField.altitude => (0, 300000),
      K10AprsField.interval => (0, 7200),
      _ => (0, 1),
    };
    return _boundedInt(field, value, min, max);
  }
}

int _radioCoordinate(double coordinate) {
  final units = (coordinate.abs() * 600000).round();
  return units ~/ 600000 * 1000000 + units % 600000;
}

int _hemisphere(double coordinate, bool latitude) => latitude
    ? (coordinate < 0 ? 83 : 78) // S/N
    : (coordinate < 0 ? 87 : 69); // W/E

/// 官方 HELLO 中的位置只在本次开机内有效，坐标用原机的度分格式。
class K10AprsPhoneFix {
  K10AprsPhoneFix(this.latitude, this.longitude, this.altitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      throw ArgumentError('Invalid coordinates');
    }
  }

  final double latitude;
  final double longitude;
  final double? altitude;

  void writeToHello(ByteData hello) {
    final height = altitude;
    hello
      ..setUint8(12, 1)
      ..setUint8(13, _hemisphere(latitude, true))
      ..setUint8(14, _hemisphere(longitude, false))
      ..setUint32(16, _radioCoordinate(latitude), Endian.little)
      ..setUint32(20, _radioCoordinate(longitude), Endian.little)
      ..setUint32(
        24,
        height != null && height.isFinite ? height.clamp(0, 300000).round() : 0,
        Endian.little,
      );
  }
}
