import 'model/station.dart';
import 'satellite.dart';

class OnAirInfo {
  final String freq;

  final String mode;

  final String tone;

  final String offset;

  final String extra;

  const OnAirInfo({
    required this.freq,
    this.mode = 'FM',
    this.tone = '',
    this.offset = '',
    this.extra = '',
  });

  static const String legacyMark = 'OAF:';

  static const int extraMax = 24;

  bool get configured => freq.isNotEmpty;

  String get label {
    if (!configured) return '';
    final bits = <String>['$freq ${mode.isEmpty ? 'FM' : mode}'];
    final ctcss = [tone, offset].where((x) => x.isNotEmpty).join(' ');
    if (ctcss.isNotEmpty) bits.add(ctcss);
    if (extra.isNotEmpty) bits.add(extra);
    return bits.join(' · ');
  }

  String encode() {
    if (!configured) return '';
    var t = tone;
    var o = offset;
    var e = extra;
    if (t.isEmpty && o.isEmpty) {
      final split = _splitToneOffset(extra);
      t = split.$1;
      o = split.$2;
      e = split.$3;
    }
    if (e.length > extraMax) e = e.substring(0, extraMax);
    final bits = <String>['${freq}MHz'];
    if (t.isNotEmpty) bits.add(t);
    if (o.isNotEmpty) bits.add(o);
    bits.add(mode.isEmpty ? 'FM' : mode);
    if (e.isNotEmpty) bits.add(e);
    return bits.join(' ');
  }

  String encodeLegacy() {
    if (!configured) return '';
    final bits = <String>[freq, mode.isEmpty ? 'FM' : mode];
    final tail = [tone, offset, extra].where((e) => e.isNotEmpty).join(' ');
    if (tail.isNotEmpty) bits.add(tail);
    return '$legacyMark${bits.join(':')}';
  }

  static OnAirInfo? decode(String? comment) {
    if (comment == null) return null;
    return _decodeLegacy(comment) ?? _decodeAfrs(comment);
  }

  static OnAirInfo? _decodeLegacy(String comment) {
    final i = comment.indexOf(legacyMark);
    if (i < 0) return null;
    var rest = comment.substring(i + legacyMark.length);
    final cut = rest.indexOf(SatQso.mark);
    if (cut > 0) rest = rest.substring(0, cut);
    rest = rest.trim();
    if (rest.isEmpty) return null;
    final f = _tokenEnd(rest);
    if (f <= 0) return null;
    final freq = normalizeOnAirFreq(rest.substring(0, f));
    if (freq.isEmpty) return null;
    var after = f < rest.length ? rest.substring(f + 1).trim() : '';
    if (after.isEmpty) return null;
    var modeRaw = '';
    var extraRaw = '';
    if (after.isNotEmpty) {
      final m = _tokenEnd(after);
      modeRaw = after.substring(0, m).trim();
      if (m < after.length) {
        extraRaw = after.substring(after[m] == ':' ? m + 1 : m).trim();
      }
    }
    if (modeRaw.isEmpty) return null;
    if (!_modeRe.hasMatch(modeRaw)) return null;
    final split = _splitToneOffset(extraRaw);
    final e = split.$3;
    return OnAirInfo(
      freq: freq,
      mode: modeRaw.toUpperCase(),
      tone: split.$1,
      offset: split.$2,
      extra: e.length > extraMax ? e.substring(0, extraMax) : e,
    );
  }

  static OnAirInfo? _decodeAfrs(String comment) {
    final m = _afrsRe.firstMatch(comment);
    if (m == null) return null;
    final freq = normalizeOnAirFreq('${m.group(1)}.${m.group(2)}');
    if (freq.isEmpty) return null;
    var rest = comment.substring(m.end).trim();
    final satCut = rest.indexOf(SatQso.mark);
    if (satCut > 0) rest = rest.substring(0, satCut).trim();
    rest = rest.replaceFirst(RegExp(r'^[/,:;\-]+'), '').trim();
    var tone = '';
    var offset = '';
    var tm = RegExp(r'^([TtCcDd]\d{3})(?=\s|$)').firstMatch(rest);
    if (tm != null) {
      tone = tm.group(1)!;
      rest = rest.substring(tm.end).trim();
    }
    var om = RegExp(r'^([+\-oO]\d{3})(?=\s|$)').firstMatch(rest);
    if (om != null) {
      offset = om.group(1)!;
      rest = rest.substring(om.end).trim();
    }
    var mode = '';
    var extra = rest;
    final first = RegExp(r'^([A-Za-z0-9/+.\-]{1,8})').firstMatch(rest);
    if (first != null) {
      final cand = first.group(1)!.toUpperCase();
      if (_knownModes.contains(cand)) {
        mode = cand;
        extra = rest.substring(first.end).trim();
      }
    }
    if (mode.isEmpty) mode = 'FM';
    if (extra.length > extraMax) extra = extra.substring(0, extraMax);
    return OnAirInfo(
      freq: freq,
      mode: mode,
      tone: tone,
      offset: offset,
      extra: extra,
    );
  }

  static const Set<String> _knownModes = {
    'FM', 'NFM', 'WFM', 'AM', 'USB', 'LSB', 'SSB', 'CW',
    'C4FM', 'DMR', 'DSTAR', 'D-STAR', 'YSF', 'P25', 'NXDN', 'M17',
    'FT8', 'FT4', 'RTTY', 'PSK31',
  };

  static final RegExp _afrsRe = RegExp(
    r'(?<![0-9.])(\d{1,4})\.(\d{1,3})\s*MHz',
    caseSensitive: false,
  );

  static int _tokenEnd(String s) {
    for (var k = 0; k < s.length; k++) {
      final c = s[k];
      if (c == ':' || c == ' ' || c == '\t') return k;
    }
    return s.length;
  }

  static final RegExp _modeRe = RegExp(r'^[A-Za-z0-9/+.]{1,8}$');
  static (String tone, String offset, String rest) _splitToneOffset(String raw) {
    var s = raw.trim();
    var tone = '';
    var offset = '';
    var m = RegExp(r'^([TtCcDd]\d{3})(?=\s|$)').firstMatch(s);
    if (m != null) {
      tone = m.group(1)!;
      s = s.substring(m.end).trim();
    }
    m = RegExp(r'^([+\-oO]\d{3})(?=\s|$)').firstMatch(s);
    if (m != null) {
      offset = m.group(1)!;
      s = s.substring(m.end).trim();
    }
    return (tone, offset, s);
  }

  @override
  bool operator ==(Object other) =>
      other is OnAirInfo &&
      other.freq == freq &&
      other.mode == mode &&
      other.tone == tone &&
      other.offset == offset &&
      other.extra == extra;

  @override
  int get hashCode => Object.hash(freq, mode, tone, offset, extra);
}

class QsyRequest {
  final String freq;

  final String suffix;

  const QsyRequest(this.freq, this.suffix);

  static QsyRequest? parse(String text) {
    final m = RegExp(
      r'^\s*QSY\s+(\d{1,4}(?:\.\d{1,3})?)\s*(?:MHz)?\s*([?!.]?)(?:\s+.*)?$',
      caseSensitive: false,
    ).firstMatch(text.trim());
    if (m == null) return null;
    final freq = normalizeOnAirFreq(m.group(1)!);
    if (freq.isEmpty) return null;
    return QsyRequest(freq, m.group(2) ?? '');
  }
}

bool isValidOnAirMode(String mode) =>
    RegExp(r'^[A-Za-z0-9/+.]{1,8}$').hasMatch(mode.trim());

String normalizeOnAirFreq(String raw) {
  var t = raw.trim();
  if (t.isEmpty) return '';
  t = t.replaceAll(RegExp(r'\s*[mk]?hz$', caseSensitive: false), '').trim();
  double? mhz;
  if (t.contains('.')) {
    mhz = double.tryParse(t);
  } else {
    final n = int.tryParse(t);
    if (n == null) return '';
    if (t.length <= 4) {
      mhz = n.toDouble();
    } else if (t.length <= 7) {
      mhz = n / 1000;
    } else {
      mhz = n / 1000000;
    }
  }
  if (mhz == null || mhz.isNaN || mhz <= 0 || mhz > 6000) return '';
  return mhz.toStringAsFixed(3);
}

class OnAirFriend {
  final Station station;
  final OnAirInfo info;

  final SatQso? sat;

  const OnAirFriend(this.station, this.info, {this.sat});

  String get call => station.call;
  DateTime get seen => station.lastHeard;
}

const Duration kOnAirTtl = Duration(minutes: 30);

List<OnAirFriend> filterOnAirByDistance(
  List<OnAirFriend> friends, {
  double? myLat,
  double? myLng,
  int maxKm = 0,
}) {
  if (maxKm <= 0 || myLat == null || myLng == null) return friends;
  return friends.where((f) {
    final s = f.station;
    if (s.lat == 0 && s.lng == 0) return true;
    return s.distKm(myLat, myLng) <= maxKm;
  }).toList();
}

List<OnAirFriend> onAirFriendsOf(
  Iterable<Station> stations, {
  String self = '',
  DateTime? now,
  Duration ttl = kOnAirTtl,
}) {
  final at = now ?? DateTime.now();
  final me = self.trim().toUpperCase();
  final out = <OnAirFriend>[];
  for (final s in stations) {
    if (me.isNotEmpty && s.call.trim().toUpperCase() == me) continue;
    if (at.difference(s.lastHeard) > ttl) continue;
    final info = OnAirInfo.decode(s.comment);
    if (info == null) continue;
    out.add(OnAirFriend(s, info, sat: SatQso.decode(s.comment)));
  }
  out.sort((a, b) => b.seen.compareTo(a.seen));
  return out;
}

List<String> onAirModesOf(List<OnAirFriend> friends) {
  final count = <String, int>{};
  for (final f in friends) {
    final m = f.info.mode.isEmpty ? 'FM' : f.info.mode;
    count[m] = (count[m] ?? 0) + 1;
  }
  final modes = count.keys.toList();
  modes.sort((a, b) {
    final d = (count[b] ?? 0).compareTo(count[a] ?? 0);
    return d != 0 ? d : a.compareTo(b);
  });
  return modes;
}
