library;

final RegExp _metaRe =
    RegExp(r'^(PARM|UNIT|EQNS|BITS)[.,](.*)$', caseSensitive: false);
final RegExp _nonBitRe = RegExp(r'[^01]');

class TelemetryEquation {
  final double a, b, c;
  const TelemetryEquation([this.a = 0, this.b = 1, this.c = 0]);

  double apply(num raw) {
    final x = raw.toDouble();
    return a * x * x + b * x + c;
  }
}

class AprsTelemetry {
  AprsTelemetry(this.call);

  final String call;
  DateTime? at;
  String sequence = '';
  List<double> analog = const [];
  List<bool> bits = const [];

  List<String> params = const [];
  List<String> units = const [];
  List<TelemetryEquation> equations = const [];

  String bitSense = '';
  String project = '';

  bool get hasData => at != null;
  bool get hasMeta =>
      params.any((e) => e.isNotEmpty) ||
      units.any((e) => e.isNotEmpty) ||
      equations.isNotEmpty ||
      project.isNotEmpty;

  void applyReport({
    required String sequence,
    required List<double> analog,
    required List<bool> bits,
    DateTime? at,
  }) {
    this.sequence = sequence;
    this.analog = List<double>.unmodifiable(analog);
    this.bits = List<bool>.unmodifiable(bits);
    this.at = at ?? DateTime.now();
  }

  void copyReport(AprsTelemetry other) {
    applyReport(
      sequence: other.sequence,
      analog: other.analog,
      bits: other.bits,
      at: other.at,
    );
  }

  bool applyMetadata(String text) {
    final t = text.trim();
    final m = _metaRe.firstMatch(t);
    if (m == null) return false;
    final key = m.group(1)!.toUpperCase();
    final raw = m.group(2)!.trim();
    switch (key) {
      case 'PARM':
        params = _fields(raw);
        return true;
      case 'UNIT':
        units = _fields(raw);
        return true;
      case 'EQNS':
        final nums = <double>[];
        for (final f in raw.split(',')) {
          final v = double.tryParse(f.trim());
          if (v != null) nums.add(v);
        }
        final out = <TelemetryEquation>[];
        for (var i = 0; i < 5; i++) {
          final i0 = i * 3;
          out.add(
            TelemetryEquation(
              i0 < nums.length ? nums[i0] : 0,
              i0 + 1 < nums.length ? nums[i0 + 1] : 1,
              i0 + 2 < nums.length ? nums[i0 + 2] : 0,
            ),
          );
        }
        equations = List<TelemetryEquation>.unmodifiable(out);
        return true;
      case 'BITS':
        final parts = raw.split(',');
        bitSense = parts.isEmpty
            ? ''
            : parts.first.replaceAll(_nonBitRe, '');
        project = parts.length > 1 ? parts.skip(1).join(',').trim() : '';
        return true;
      default:
        return false;
    }
  }

  String analogName(int i) {
    final v = i < params.length ? params[i].trim() : '';
    return (v.isEmpty || v == '0') ? 'A${i + 1}' : v;
  }

  String analogUnit(int i) {
    final v = i < units.length ? units[i].trim() : '';
    return (v.isEmpty || v == '0') ? '' : v;
  }

  double analogValue(int i) {
    final raw = i < analog.length ? analog[i] : 0;
    final eq = i < equations.length
        ? equations[i]
        : const TelemetryEquation();
    return eq.apply(raw);
  }

  String bitName(int i) {
    final idx = 5 + i;
    final v = idx < params.length ? params[idx].trim() : '';
    return (v.isEmpty || v == '0') ? 'B${i + 1}' : v;
  }

  String bitLabel(int i) {
    final idx = 5 + i;
    final v = idx < units.length ? units[idx].trim() : '';
    return (v.isEmpty || v == '0') ? '' : v;
  }

  bool bitActive(int i) {
    if (i >= bits.length) return false;
    final sense = i < bitSense.length ? bitSense[i] : '1';
    return bits[i] == (sense == '1');
  }

  List<String> _fields(String raw) {
    if (raw.isEmpty) return const [];
    return List<String>.unmodifiable(raw.split(',').map((e) => e.trim()));
  }
}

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
