import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'ui/widgets/weather.dart';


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

String hfQualityLabel(HfQuality q, AppLocalizations s) {
  switch (q) {
    case HfQuality.good:
      return s.hfQGood;
    case HfQuality.fair:
      return s.hfQFair;
    case HfQuality.poor:
      return s.hfQPoor;
    case HfQuality.closed:
      return s.hfQClosed;
    case HfQuality.unknown:
      return HfNow.none;
  }
}

Color hfQualityColor(HfQuality q) {
  switch (q) {
    case HfQuality.good:
      return const Color(0xFF16A34A);
    case HfQuality.fair:
      return const Color(0xFFD97706);
    case HfQuality.poor:
      return const Color(0xFFE11D48);
    case HfQuality.closed:
    case HfQuality.unknown:
      return const Color(0xFF94A3B8);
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

List<HamTip> hfTips(HfNow? hf, AppLocalizations s, {DateTime? now}) {
  if (hf == null) return const [];
  final t = now ?? DateTime.now();
  const cGood = Color(0xFF16A34A);
  const cWarn = Color(0xFFD97706);
  const cTip = Color(0xFF2563EB);
  const cViolet = Color(0xFF7C3AED);

  final warn = <HamTip>[];
  final good = <HamTip>[];
  final tip = <HamTip>[];

  if (hf.geomagStorm) {
    warn.add(HamTip(Icons.public_off_rounded, s.hfTipStorm, cWarn,
        TipLevel.warn));
  } else if (hf.geomagActive) {
    tip.add(HamTip(Icons.public_rounded, s.hfTipGeomagActive, cTip,
        TipLevel.tip));
  }

  if (hf.lowSolarFlux) {
    tip.add(HamTip(Icons.wb_twilight_rounded, s.hfTipLowSfi, cTip,
        TipLevel.tip));
  } else if (hf.sfiValue >= 150) {
    good.add(HamTip(Icons.auto_awesome_rounded, s.hfTipHighSfi, cGood,
        TipLevel.good));
  }

  if (hf.highNoise) {
    tip.add(HamTip(Icons.hearing_disabled_rounded, s.hfTipHighNoise, cViolet,
        TipLevel.tip));
  }

  final best = hf.bestBandAt(t);
  if (best != null) {
    final q = hfQualityOf(hfIsDaytime(t) ? best.day : best.night);
    if (q == HfQuality.good) {
      good.add(HamTip(Icons.cell_tower_rounded,
          s.hfTipBandGood(best.label), cGood, TipLevel.good));
    } else if (q == HfQuality.poor || q == HfQuality.closed) {
      tip.add(HamTip(Icons.trending_down_rounded,
          s.hfTipBandPoor(best.label), cTip, TipLevel.tip));
    }
  }

  return [...warn, ...good, ...tip];
}

class HfCenter {
  HfCenter._();
  static final HfCenter instance = HfCenter._();

  final ValueNotifier<int> version = ValueNotifier<int>(0);

  HfNow? now;
  bool loading = false;
  int errorCode = 0;

  DateTime? _fetchedAt;
  bool _busy = false;

  bool get hasData => now != null;

  bool get fresh {
    final at = _fetchedAt;
    if (at == null || now == null) return false;
    return DateTime.now().difference(at) < kHfTtl;
  }

  Future<void> load({bool force = false}) async {
    if (_busy) return;
    if (!force && fresh) return;
    _busy = true;
    loading = true;
    version.value++;
    try {
      final xml = await _fetch(kHamQslUrl);
      final parsed = parseHamQsl(xml);
      if (parsed != null) {
        now = parsed;
        errorCode = 0;
        _fetchedAt = DateTime.now();
      } else {
        errorCode = 1;
      }
    } catch (_) {
      errorCode = 2;
    } finally {
      _busy = false;
      loading = false;
      version.value++;
    }
  }

  Future<String> _fetch(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSLocus');
      final res = await req.close().timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final bytes = await res
          .fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk))
          .timeout(const Duration(seconds: 15));
      return utf8.decode(bytes, allowMalformed: true);
    } finally {
      client.close(force: true);
    }
  }
}
