import '../../model/aprs_telemetry.dart';

final RegExp _nonBitRe = RegExp(r'[^01]');

AprsTelemetry? parseTelemetryReport(String body, {String call = ''}) {
  final raw = body.trim();
  if (!raw.startsWith('T#')) return null;
  var rest = raw.substring(2).trim();
  if (rest.isEmpty) return null;

  var seq = '';
  if (rest.length >= 3) {
    seq = rest.substring(0, 3);
    rest = rest.substring(3);
  }
  if (rest.startsWith(',')) rest = rest.substring(1);

  final parts = rest.split(',').map((e) => e.trim()).toList();
  final analog = <double>[];
  var i = 0;
  while (i < parts.length && analog.length < 5) {
    final v = double.tryParse(parts[i]);
    if (v == null) break;
    analog.add(v);
    i++;
  }

  final bits = <bool>[];
  if (i < parts.length) {
    final b = parts[i].replaceAll(_nonBitRe, '');
    if (b.length >= 8) {
      for (var j = 0; j < 8; j++) {
        bits.add(b[j] == '1');
      }
    }
  }
  if (analog.isEmpty && bits.isEmpty) return null;
  return AprsTelemetry(call)
    ..applyReport(sequence: seq, analog: analog, bits: bits);
}
