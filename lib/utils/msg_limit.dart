library;

import 'dart:convert';

const int aprsSpecMsgChars = 67;

const int aprsIsMaxLineBytes = 512;

enum MsgFit {
  ok,

  overSpec,

  overServerLimit,
}

class MsgLimitResult {
  final MsgFit fit;

  final int packetBytes;

  final int textChars;

  final int textBytes;

  final int bytesLeft;

  const MsgLimitResult({
    required this.fit,
    required this.packetBytes,
    required this.textChars,
    required this.textBytes,
    required this.bytesLeft,
  });

  bool get ok => fit == MsgFit.ok;
}

class MsgLimit {
  MsgLimit._();

  static MsgLimitResult check({
    required String from,
    required String path,
    required String to,
    required String text,
    String id = '',
    bool noAck = false,
  }) {
    final addressee = to.padRight(9);
    final tail = id.isEmpty ? '' : '{$id${noAck ? '_' : ''}';
    final packet = '$from>$path::$addressee:$text$tail';
    final packetBytes = utf8.encode(packet).length;
    final textBytes = utf8.encode(text).length;
    final textChars = text.characters_length;

    final fit = packetBytes > aprsIsMaxLineBytes
        ? MsgFit.overServerLimit
        : (textChars > aprsSpecMsgChars ? MsgFit.overSpec : MsgFit.ok);
    return MsgLimitResult(
      fit: fit,
      packetBytes: packetBytes,
      textChars: textChars,
      textBytes: textBytes,
      bytesLeft: aprsIsMaxLineBytes - packetBytes,
    );
  }
}

extension on String {
  int get characters_length => runes.length;
}
