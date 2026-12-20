const String kHamQslUrl = 'https://www.hamqsl.com/solarxml.php';

const Duration kHfTtl = Duration(minutes: 30);

class HfBand {
  final String name;
  final String day;
  final String night;

  const HfBand({required this.name, required this.day, required this.night});

  String get label => name.replaceAll('-', '/');

  String get best =>
      _rank(day) >= _rank(night) ? day : night;

  static int _rank(String q) => hfQualityRank(q);
}

int hfQualityRank(String q) {
  switch (q.trim().toLowerCase()) {
    case 'good':
      return 3;
    case 'fair':
      return 2;
    case 'poor':
      return 1;
    default:
      return 0;
  }
}

class HfNow {
  final String sfi;
  final String aIndex;
  final String kIndex;
  final String xray;
  final String sunspots;
  final String solarWind;
  final String geomag;
  final String noise;
  final String muf;
  final List<HfBand> bands;
  final HfVhf vhf;
  final String updated;

  const HfNow({
    required this.sfi,
    required this.aIndex,
    required this.kIndex,
    required this.xray,
    required this.sunspots,
    required this.solarWind,
    required this.geomag,
    required this.noise,
    required this.muf,
    required this.bands,
    this.vhf = const HfVhf(),
    required this.updated,
  });

  static const String none = '--';

  int get kValue => int.tryParse(kIndex) ?? -1;
  int get aValue => int.tryParse(aIndex) ?? -1;
  int get sfiValue => int.tryParse(sfi) ?? -1;

  bool get geomagActive {
    final g = geomag.toUpperCase();
    if (g.contains('STORM') || g.contains('ACTIVE') || g.contains('UNSETTLD')) {
      return true;
    }
    return kValue >= 4;
  }

  bool get geomagStorm => kValue >= 5 || geomag.toUpperCase().contains('STORM');

  bool get lowSolarFlux => sfiValue >= 0 && sfiValue < 100;

  bool get highNoise {
    final all = RegExp(r'S(\d)').allMatches(noise);
    var worst = -1;
    for (final m in all) {
      final n = int.tryParse(m.group(1)!) ?? -1;
      if (n > worst) worst = n;
    }
    return worst >= 3;
  }

  HfBand? band(String name) {
    final want = name.replaceAll('/', '-').toLowerCase();
    for (final b in bands) {
      if (b.name.toLowerCase() == want) return b;
    }
    return null;
  }

  HfBand? bestBandAt(DateTime t) {
    final isDay = hfIsDaytime(t);
    HfBand? best;
    var bestRank = 0;
    for (final b in bands) {
      final q = isDay ? b.day : b.night;
      final r = HfBand._rank(q);
      if (r > bestRank) {
        bestRank = r;
        best = b;
      }
    }
    return best;
  }
}

HfNow? parseHamQsl(String xml) {
  if (xml.trim().isEmpty) return null;
  final root = RegExp(r'<solar>', caseSensitive: false).firstMatch(xml);
  if (root == null) return null;

  String tag(String name) {
    final m = RegExp('<$name\\s*>(.*?)</$name\\s*>',
            caseSensitive: false, dotAll: true)
        .firstMatch(xml);
    final v = m?.group(1)?.trim() ?? '';
    return v.isEmpty || v.toLowerCase().contains('norpt') ? HfNow.none : v;
  }

  final bands = <String, Map<String, String>>{};
  final bandRe = RegExp(
    r'<band\s+name="([^"]+)"\s+time="([^"]+)"\s*>([^<]*)</band\s*>',
    caseSensitive: false,
  );
  for (final m in bandRe.allMatches(xml)) {
    final name = m.group(1)!.trim();
    final time = m.group(2)!.trim().toLowerCase();
    final cond = m.group(3)!.trim();
    bands.putIfAbsent(name, () => {})[time] = cond;
  }

  final es = <String, String>{};
  var aurora = '';
  final phRe = RegExp(
    r'<phenomenon\s+name="([^"]+)"\s+location="([^"]+)"\s*>([^<]*)</phenomenon\s*>',
    caseSensitive: false,
  );
  for (final m in phRe.allMatches(xml)) {
    final name = m.group(1)!.trim();
    final loc = m.group(2)!.trim();
    final cond = m.group(3)!.trim();
    if (cond.isEmpty) continue;
    if (name.toLowerCase().contains('aurora')) {
      aurora = cond;
    } else if (name.toLowerCase().contains('e-skip')) {
      es[loc] = cond;
    }
  }
  final vhf = HfVhf(eSkip: es, aurora: aurora);

  final list = <HfBand>[
    for (final e in bands.entries)
      if (e.value.containsKey('day') || e.value.containsKey('night'))
        HfBand(
          name: e.key,
          day: e.value['day'] ?? HfNow.none,
          night: e.value['night'] ?? HfNow.none,
        ),
  ];
  list.sort((a, b) => _bandOrder(a.name).compareTo(_bandOrder(b.name)));

  return HfNow(
    sfi: tag('solarflux'),
    aIndex: tag('aindex'),
    kIndex: tag('kindex'),
    xray: tag('xray'),
    sunspots: tag('sunspots'),
    solarWind: tag('solarwind'),
    geomag: tag('geomagfield'),
    noise: tag('signalnoise'),
    muf: tag('muf'),
    bands: list,
    vhf: vhf,
    updated: tag('updated'),
  );
}

int _bandOrder(String name) {
  const order = ['160m', '80m', '40m', '30m', '20m', '17m', '15m', '12m', '10m',
    '6m'];
  final first = name.split('-').first.toLowerCase();
  final i = order.indexOf(first);
  return i < 0 ? order.length : i;
}


class HfVhf {
  final Map<String, String> eSkip;

  final String aurora;

  const HfVhf({this.eSkip = const {}, this.aurora = ''});

  bool get hasData => eSkip.isNotEmpty || aurora.isNotEmpty;

  String get es6m {
    for (final e in eSkip.entries) {
      if (e.key.contains('6m')) return e.value;
    }
    var best = '';
    for (final v in eSkip.values) {
      if (hfQualityRank(v) > hfQualityRank(best)) best = v;
    }
    return best;
  }

  String get es4m {
    for (final e in eSkip.entries) {
      if (e.key.contains('4m')) return e.value;
    }
    return '';
  }
}

class HfSixMeter {
  final String es;
  final String aurora;
  final bool f2;
  final HfQuality quality;
  const HfSixMeter({
    required this.es,
    required this.aurora,
    required this.f2,
    required this.quality,
  });
}

const int kHfDayFromHour = 7;
const int kHfDayToHour = 19;

bool hfIsDaytime(DateTime t) =>
    t.hour >= kHfDayFromHour && t.hour < kHfDayToHour;

enum HfQuality { good, fair, poor, closed, unknown }

HfQuality hfQualityOf(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'good':
      return HfQuality.good;
    case 'fair':
      return HfQuality.fair;
    case 'poor':
      return HfQuality.poor;
    case 'band closed':
      return HfQuality.closed;
    default:
      return HfQuality.unknown;
  }
}


HfSixMeter hfSixMeter(HfNow? hf) {
  if (hf == null) {
    return const HfSixMeter(
        es: HfNow.none, aurora: HfNow.none, f2: false, quality: HfQuality.unknown);
  }
  final es = hf.vhf.es6m.isEmpty ? HfNow.none : hf.vhf.es6m;
  final auroraRaw = hf.vhf.aurora;
  final aurora = auroraRaw.isEmpty ? HfNow.none : auroraRaw;

  final muf = double.tryParse(hf.muf);
  final f2 = muf != null && muf >= 50;

  var q = hfQualityOf(es);
  final qa = hfQualityOf(aurora);
  if (_qualityRankOf(qa) > _qualityRankOf(q)) q = qa;
  if (f2) q = HfQuality.good;

  return HfSixMeter(es: es, aurora: aurora, f2: f2, quality: q);
}

int _qualityRankOf(HfQuality q) {
  switch (q) {
    case HfQuality.good:
      return 3;
    case HfQuality.fair:
      return 2;
    case HfQuality.poor:
      return 1;
    case HfQuality.closed:
    case HfQuality.unknown:
      return 0;
  }
}
