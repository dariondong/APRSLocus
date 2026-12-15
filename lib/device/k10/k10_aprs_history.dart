import 'dart:typed_data';
import '../../model/parsed_position.dart';
import '../../domain/radio/aprs_position_parser.dart';
import '../../domain/radio/kiss_codec.dart';




enum K10HistoryRing {
  reports(0x22000),
  inbox(0x26000),
  outbox(0x2A000);

  const K10HistoryRing(this.address);
  final int address;

  static const slots = 64;
  static const slotSize = 256;
  static const frameOffset = 24;
  static const sequenceMask = 0x7FFFFFFF;
}

enum K10HistoryWindow {
  off(0),
  quarterHour(15),
  hour(60),
  sixHours(360),
  day(1440);

  const K10HistoryWindow(this.minutes);
  final int minutes;

  Duration get duration => Duration(minutes: minutes);
}

class K10HistoryEntry {
  const K10HistoryEntry._(
    this.ring,
    this.sequence,
    this.seconds,
    this.type,
    this.line,
  );

  final K10HistoryRing ring;
  final int sequence;
  final int seconds;
  final int type;
  final String line;

  String get key => '${ring.index}:$sequence:$seconds:$line';
  DateTime? get time => seconds == 0 || seconds == 0xFFFFFFFF
      ? null
      : DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  String get sender => line.substring(0, line.indexOf('>'));
  String get addressee =>
      info.startsWith(':') && info.length >= 11 && info[10] == ':'
      ? info.substring(1, 10).trim()
      : '';
  String get info => line.substring(line.indexOf(':') + 1);
  String get message => addressee.isEmpty
      ? info
      : info
            .substring(11)
            .replaceFirst(
              RegExp(r'\{[A-Za-z0-9]{1,5}(?:\}[A-Za-z0-9]{0,5})?$'),
              '',
            );
  ParsedPos? get position => parseAprsPosition(
    info,
    dest: line
        .substring(line.indexOf('>') + 1, line.indexOf(':'))
        .split(',')
        .first,
  );

  List<Object> toJson() => [ring.index, sequence, seconds, type, line];

  static K10HistoryEntry? fromJson(Object? value) {
    if (value case [int ring, int sequence, int seconds, int type, String line]
        when ring >= 0 &&
            ring < K10HistoryRing.values.length &&
            sequence >= 0 &&
            sequence <= K10HistoryRing.sequenceMask &&
            seconds >= 0 &&
            seconds <= 0xFFFFFFFF &&
            type >= 0 &&
            type < 8 &&
            line.indexOf('>') > 0 &&
            line.indexOf(':') > line.indexOf('>')) {
      return K10HistoryEntry._(
        K10HistoryRing.values[ring],
        sequence,
        seconds,
        type,
        line,
      );
    }
    return null;
  }
}

K10HistoryEntry? decodeK10HistoryEntry(K10HistoryRing ring, Uint8List page) {
  if (page.length < K10HistoryRing.frameOffset) return null;
  final view = ByteData.sublistView(page);
  final sequence = view.getUint32(0, Endian.little);
  final type = page[20];
  if (sequence > K10HistoryRing.sequenceMask || type >= 8) return null;
  final end = page.indexOf(0, K10HistoryRing.frameOffset);
  if (end < 0) return null;
  final line = Ax25.decodeToTnc2(
    Uint8List.sublistView(page, K10HistoryRing.frameOffset, end),
  );
  if (line == null || !RegExp(r'^[A-Z0-9]{1,6}(?:-\d{1,2})?>').hasMatch(line)) {
    return null;
  }
  return K10HistoryEntry._(
    ring,
    sequence,
    view.getUint32(4, Endian.little),
    type,
    line,
  );
}
