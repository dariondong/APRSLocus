import 'dart:typed_data';

import '../../../model/device/k10_aprs_config.dart';
import '../../../model/device/k10_aprs_symbols.dart';
import '../../../utils/aprs_format.dart';
import '../kiss_codec.dart';

typedef K10AprsPacket = ({Uint8List bytes, String preview});

class K10AprsTx {
  K10AprsTx._();

  static const maxWireFrameLength = 128;
  static const fcsLength = 2;
  static const maxFrameLength = maxWireFrameLength - fcsLength;

  static bool validPreamble(K10AprsConfig config) {
    final ms = int.tryParse(config.value(K10AprsField.preamble));
    return ms != null && ms >= 100 && ms <= 1000;
  }
  static const _call = r'[A-Z0-9]{1,6}';
  static final _address = RegExp('^$_call\$');
  static final _hop = RegExp('^$_call(?:-(?:[0-9]|1[0-5]))?\$');
  static final _printable = RegExp(r'^[ -~]+$');

  static String _station(
    K10AprsConfig config,
    K10AprsField field,
    K10AprsField ssidField,
  ) {
    final call = config.value(field).trim().toUpperCase();
    final ssid = int.parse(config.value(ssidField));
    if (!_address.hasMatch(call)) throw K10AprsInputError(field);
    if (ssid > 15) throw K10AprsInputError(ssidField);
    return ssid == 0 ? call : '$call-$ssid';
  }

  static K10AprsPacket _packet(K10AprsConfig config, String info) {
    final source = _station(
      config,
      K10AprsField.localCall,
      K10AprsField.localSsid,
    );
    final dest = _station(
      config,
      K10AprsField.destination,
      K10AprsField.destinationSsid,
    );
    final path = config.value(K10AprsField.path).trim().toUpperCase();
    final hops = path.isEmpty
        ? <String>[]
        : path.split(',').map((hop) => hop.trim()).toList();
    if (hops.length > 8 ||
        hops.any(
          (hop) =>
              !_hop.hasMatch(hop) ||
              hop.startsWith('TCPIP') ||
              hop.startsWith('TCPXX'),
        )) {
      throw const K10AprsInputError(K10AprsField.path);
    }
    if (!validPreamble(config)) {
      throw const K10AprsInputError(K10AprsField.preamble);
    }
    final frame = Ax25.encodeUi(
      source: source,
      dest: dest,
      digis: hops,
      info: info,
    );
    if (frame.length > maxFrameLength) throw const FormatException();
    return (
      bytes: Uint8List.fromList(frame),
      preview: '$source>${[dest, ...hops].join(',')}:$info',
    );
  }

  static K10AprsPacket raw(K10AprsConfig config, String info) =>
      _packet(config, info);

  static K10AprsPacket beacon(
    K10AprsConfig config,
    double latitude,
    double longitude, {
    required int ambiguity,
    int? heartRate,
  }) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      throw const FormatException();
    }
    final symbol = K10AprsSymbols.at(
      int.tryParse(config.value(K10AprsField.symbol)),
    );
    if (symbol == null) throw const K10AprsInputError(K10AprsField.symbol);
    final code = symbol.$1;
    final lat = AprsFmt.blur(_coordinate(latitude, 2, 'N', 'S'), ambiguity);
    final lng = AprsFmt.blur(_coordinate(longitude, 3, 'E', 'W'), ambiguity);
    final packet = _packet(
      config,
      '!$lat${code[0]}$lng${code[1]}${config.value(K10AprsField.comment)}',
    );
    if (heartRate == null || heartRate <= 0) return packet;
    final attachment = ' HR=$heartRate';
    if (packet.bytes.length + attachment.length > maxFrameLength) return packet;
    return (
      bytes: Uint8List.fromList([...packet.bytes, ...attachment.codeUnits]),
      preview: '${packet.preview}$attachment',
    );
  }

  static String _coordinate(
    double value,
    int width,
    String positive,
    String negative,
  ) {
    final minutes = (value.abs() * 6000).round();
    final degrees = (minutes ~/ 6000).toString().padLeft(width, '0');
    final fraction = (minutes % 6000 / 100).toStringAsFixed(2).padLeft(5, '0');
    return '$degrees$fraction${value < 0 ? negative : positive}';
  }

  static K10AprsPacket message(
    K10AprsConfig config,
    String recipient,
    String text, {
    String? messageId,
  }) {
    final call = recipient.trim().toUpperCase();
    final message = text.trim();
    if (!_hop.hasMatch(call) ||
        !_printable.hasMatch(message) ||
        message.length > 67 ||
        message.contains('{')) {
      throw const FormatException();
    }
    if (messageId != null && !RegExp(r'^[A-Za-z0-9]{1,5}$').hasMatch(messageId)) {
      throw const FormatException();
    }
    final suffix = messageId == null ? '' : '{$messageId';
    return _packet(config, ':${call.padRight(9)}:$message$suffix');
  }
}
