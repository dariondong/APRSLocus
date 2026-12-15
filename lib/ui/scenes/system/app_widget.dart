import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


import '../../widgets/hf_widget.dart';

import '../../../l10n/app_localizations.dart';
import '../../../state.dart';
import '../../widgets/weather.dart';
import '../../../data/network/hf_service.dart';
import '../../../data/platform/system_widget_bridge.dart';


const String kAppWidgetChannel = 'com.aprslocus/app_widget';

const int kAppWidgetSnapshotVersion = 1;

const int kAppWidgetMaxTips = 4;

const int kAppWidgetMetricCount = 4;

const int kAppWidgetShortTextMax = 20;

int _intOf(String v, [int fallback = 0]) => int.tryParse(v) ?? fallback;

int colorToArgb(Color c) =>
    ((c.a * 255).round() << 24) |
    ((c.r * 255).round() << 16) |
    ((c.g * 255).round() << 8) |
    (c.b * 255).round();

String widgetWeatherIconName(String code) {
  final n = int.tryParse(code) ?? -1;
  if (n == 150) return 'nights_stay';
  if (n == 151 || n == 152 || n == 153) return 'wb_cloudy';
  if (n == 100) return 'wb_sunny';
  if (n == 101 || n == 102 || n == 103) return 'wb_cloudy';
  if (n == 104) return 'cloud';
  if (n >= 300 && n < 400) {
    if (n == 302 || n == 303 || n == 304) return 'thunderstorm';
    if (n == 305 || n == 309 || n == 313 || n == 314) return 'grain';
    return 'water_drop';
  }
  if (n >= 400 && n < 500) return 'ac_unit';
  if (n == 503 || n == 504 || n == 507 || n == 508) return 'grain';
  if (n >= 500 && n < 600) return 'blur_on';
  return 'cloud';
}

final Map<IconData, String> kAppWidgetIconNames = <IconData, String>{
  Icons.flash_on_rounded: 'flash_on',
  Icons.power_off_rounded: 'power_off',
  Icons.warning_amber_rounded: 'warning_amber',
  Icons.graphic_eq_rounded: 'graphic_eq',
  Icons.water_rounded: 'water',
  Icons.air_rounded: 'air',
  Icons.umbrella_rounded: 'umbrella',
  Icons.wifi_tethering_rounded: 'wifi_tethering',
  Icons.ac_unit_rounded: 'ac_unit',
  Icons.icecream_rounded: 'icecream',
  Icons.device_thermostat_rounded: 'device_thermostat',
  Icons.flag_rounded: 'flag',
  Icons.local_fire_department_rounded: 'local_fire_department',
  Icons.thermostat_rounded: 'thermostat',
  Icons.water_drop_rounded: 'water_drop',
  Icons.blur_on_rounded: 'blur_on',
  Icons.grain_rounded: 'grain',
  Icons.masks_rounded: 'masks',
  Icons.opacity_rounded: 'opacity',
  Icons.wb_sunny_rounded: 'wb_sunny',
  Icons.public_off_rounded: 'public_off',
  Icons.public_rounded: 'public',
  Icons.auto_awesome_rounded: 'auto_awesome',
  Icons.hearing_disabled_rounded: 'hearing_disabled',
  Icons.cell_tower_rounded: 'cell_tower',
  Icons.trending_down_rounded: 'trending_down',
  Icons.waves_rounded: 'waves',
  Icons.wb_twilight_rounded: 'wb_twilight',
  Icons.nightlight_round: 'nightlight',
  Icons.rss_feed_rounded: 'rss_feed',
};

const String kAppWidgetIconFallback = 'rss_feed';

String widgetTipIconName(IconData icon) =>
    kAppWidgetIconNames[icon] ?? kAppWidgetIconFallback;

String widgetWeatherKind(WeatherNow w) {
  final n = _intOf(w.icon, -1);
  if (n >= 300 && n < 305) return 'storm';
  if (n >= 300 && n < 400) return 'rain';
  if (n >= 400 && n < 500) return 'snow';
  if (n >= 500 && n < 600) return 'fog';
  if (n == 104 || n == 154) return 'overcast';
  if ((n >= 101 && n <= 103) || (n >= 151 && n <= 153)) return 'cloudy';
  return 'clear';
}

typedef WidgetMetricTile = ({String label, String value});

List<WidgetMetricTile> widgetMetricTiles(WeatherNow w, AppLocalizations s) {
  final n = _intOf(w.icon, -1);
  final t = _intOf(w.temp);
  final wind = _intOf(w.windScale);
  final vis = double.tryParse(w.vis) ?? 30;
  final precip = double.tryParse(w.precip) ?? 0;
  final isRain = (n >= 300 && n < 400) || precip > 0;
  final isSnow = n >= 400 && n < 500;
  final isFog = n >= 500 && n < 600 && n != 503 && n != 504;

  final windTile = (label: s.weatherWindScale, value: '$wind 级');
  final humTile = (label: s.weatherHumidity, value: '${w.humidity}%');
  final pressTile = (label: s.weatherPressure, value: '${w.pressure} hPa');
  final visTile = (label: s.weatherVis, value: '${w.vis} km');
  final precipTile = (label: s.weatherPrecip, value: '${w.precip} mm');
  final dewTile = (label: s.weatherDew, value: '${w.dew}°');
  final cloudTile = (label: s.weatherCloud, value: '${w.cloud}%');

  if (isFog || vis < 5) {
    return [visTile, humTile, windTile, pressTile];
  }
  if (isRain || isSnow) {
    return [precipTile, humTile, windTile, visTile];
  }
  if (t <= 5) {
    return [dewTile, humTile, windTile, pressTile];
  }
  if (t >= 30) {
    return [humTile, pressTile, windTile, cloudTile];
  }
  return [pressTile, humTile, windTile, visTile];
}

List<String> compactTipVariants(String text) {
  final t = text.trim();
  if (t.isEmpty) return const [];
  final out = <String>[];

  final m = RegExp(r'[^！。；;!?？]+[！。；;!?？]?').firstMatch(t);
  if (m != null && m.group(0)!.trim().isNotEmpty) {
    final head = m.group(0)!.trim();
    if (head != t) out.add(head);
  }
  for (final sep in const ['：', ':']) {
    final i = t.indexOf(sep);
    if (i > 0 && i + 1 < t.length) {
      out.add(t.substring(i + 1).trim());
      break;
    }
  }
  for (final sep in const ['：', ':']) {
    final i = t.indexOf(sep);
    if (i > 2) {
      out.add(t.substring(0, i).trim());
      break;
    }
  }

  final seen = <String>{};
  final uniq = <String>[];
  for (final v in out) {
    if (v.isEmpty || seen.contains(v)) continue;
    seen.add(v);
    uniq.add(v);
  }
  if (uniq.isEmpty) return [t];

  uniq.sort((a, b) => b.length.compareTo(a.length));

  final longest = uniq.first.length;
  return [
    for (final v in uniq)
      if (v.length == longest || v.endsWith('…')) v else '$v…',
  ];
}

String shortTipText(String text) {
  final variants = compactTipVariants(text);
  if (variants.isEmpty) return text;
  for (final v in variants) {
    if (v.length <= kAppWidgetShortTextMax) return v;
  }
  return variants.last;
}

Map<String, Object?> buildAppWidgetSnapshot({
  required WeatherCenter wc,
  required AppLocalizations s,
  DateTime? now,
}) {
  final t = now ?? DateTime.now();
  final w = wc.now;
  final d0 = wc.daily.isNotEmpty ? wc.daily.first : null;
  final aqi = wc.air?.aqiValue ?? -1;

  final snap = <String, Object?>{
    'v': kAppWidgetSnapshotVersion,
    'ts': t.millisecondsSinceEpoch,
    'hasData': false,
    'kind': 'cloudy',
    'header': <String, Object?>{
      'city': '',
      'aqi': '',
      'aqiLabel': '',
      'aqiColor': 0,
      'observed': '',
    },
    'hero': <String, Object?>{
      'iconName': 'cloud',
      'temp': '--',
      'cond': '',
      'range': '',
    },
    'metrics': <Map<String, Object?>>[],
    'tipsLabel': s.hamTitle,
    'tips': <Map<String, Object?>>[],
    'tipTotal': 0,
    'emptyLabel': s.weatherNoLoc,
  };

  if (w == null) return snap;

  final tips = hamTips(wc, s);

  snap['hasData'] = true;
  snap['kind'] = widgetWeatherKind(w);
  snap['header'] = <String, Object?>{
    'city': (w.city == null || w.city!.trim().isEmpty)
        ? s.weatherCurLoc
        : w.city!,
    'aqi': aqi < 0 ? '' : '$aqi',
    'aqiLabel': aqi < 0 ? '' : airLabel(aqi, s),
    'aqiColor': aqi < 0 ? 0 : colorToArgb(wc.air!.levelColor),
    'observed': s.weatherObserved(w.obsTimeShort),
  };
  snap['hero'] = <String, Object?>{
    'iconName': widgetWeatherIconName(w.icon),
    'temp': '${w.tempDisplay}°',
    'cond': w.text,
    'range': d0 == null
        ? ''
        : '${_intOf(d0.tempMin)}° / ${_intOf(d0.tempMax)}°',
  };
  snap['metrics'] = <Map<String, Object?>>[
    for (final m in widgetMetricTiles(w, s))
      <String, Object?>{'label': m.label, 'value': m.value},
  ];
  snap['tips'] = <Map<String, Object?>>[
    for (final tip in tips.take(kAppWidgetMaxTips))
      <String, Object?>{
        'iconName': widgetTipIconName(tip.icon),
        'levelLabel': hamLevelLabel(tip.level, s),
        'color': widgetTipTextArgb(tip.color),
        'level': tip.level.name,
        'text': tip.text,
        'shortText': shortTipText(tip.text),
      },
  ];
  snap['tipTotal'] = tips.length;
  return snap;
}

int widgetTipTextArgb(Color c) {
  int mix(int channel) => (channel * 0.65 + 255 * 0.35).round();
  final argb = colorToArgb(c);
  return (0xFF << 24) |
      (mix((argb >> 16) & 0xFF) << 16) |
      (mix((argb >> 8) & 0xFF) << 8) |
      mix(argb & 0xFF);
}

class AppWidgetBridge {
  AppWidgetBridge._();

  static const MethodChannel _ch = MethodChannel(kAppWidgetChannel);

  static String? _lastFingerprint;

  static Future<void> push({
    required AppLocalizations s,
    required WeatherCenter wc,
  }) async {
    final payload = jsonEncode(buildAppWidgetSnapshot(wc: wc, s: s));
    if (payload == _lastFingerprint) return;

    try {
      await _ch.invokeMethod<void>('update', payload);
      _lastFingerprint = payload;
    } on MissingPluginException {
      _lastFingerprint = payload;
    } on PlatformException {
    }
  }

  static Future<void> clear() async {
    _lastFingerprint = null;
    try {
      await _ch.invokeMethod<void>('clear');
    } on MissingPluginException {
    } on PlatformException {
    }
  }
}

class AppWidgetSync extends StatefulWidget {
  const AppWidgetSync({super.key, required this.state, required this.child});

  final AppState state;
  final Widget child;

  @override
  State<AppWidgetSync> createState() => _AppWidgetSyncState();
}

class _AppWidgetSyncState extends State<AppWidgetSync>
    with WidgetsBindingObserver {
  DateTime? _lastAutoLoad;

  DateTime? _lastSysPush;

  static const Duration kSysCountInterval = Duration(seconds: 20);

  String? _lastSysImportant;

  DateTime? _lastHfLoad;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WeatherCenter.instance.version.addListener(_sync);
    HfCenter.instance.version.addListener(_sync);
    widget.state.addListener(_syncSys);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  @override
  void didUpdateWidget(covariant AppWidgetSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.removeListener(_syncSys);
      widget.state.addListener(_syncSys);
      _syncSys(force: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.state.ensureLocationRunning());
      unawaited(widget.state.refreshStrongNotice());
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WeatherCenter.instance.version.removeListener(_sync);
    HfCenter.instance.version.removeListener(_sync);
    widget.state.removeListener(_syncSys);
    super.dispose();
  }

  void _maybeLoad() {
    final st = widget.state;
    final wc = WeatherCenter.instance;
    if (wc.simulating || wc.loading || wc.now != null) return;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) return;

    final now = DateTime.now();
    final last = _lastAutoLoad;
    if (last != null && now.difference(last) < const Duration(minutes: 2)) {
      return;
    }
    _lastAutoLoad = now;
    wc.load(st.myLat!, st.myLng!);
  }

  void _maybeLoadHf() {
    final hf = HfCenter.instance;
    if (hf.loading || hf.fresh) return;
    final now = DateTime.now();
    final last = _lastHfLoad;
    if (last != null && now.difference(last) < const Duration(minutes: 2)) {
      return;
    }
    _lastHfLoad = now;
    hf.load();
  }

  void _sync() {
    if (!mounted) return;
    _maybeLoad();
    _maybeLoadHf();
    final s = AppLocalizations.of(context);
    AppWidgetBridge.push(s: s, wc: WeatherCenter.instance);
    HfWidgetBridge.push(s: s, hf: HfCenter.instance);
    _syncSys(force: true);
  }

  void _syncSys({bool force = false}) {
    if (!mounted) return;
    final st = widget.state;
    final s = AppLocalizations.of(context);
    final important = [
      for (final t in sysLinkTiles(st, s)) '${t.name}=${t.state}',
      '${st.myHasFix}', st.myGrid, st.nextBeaconIn, '${st.stations.length}',
    ].join('|');
    final now = DateTime.now();
    final last = _lastSysPush;
    final changed = important != _lastSysImportant;
    if (!force && !changed) {
      if (last != null && now.difference(last) < kSysCountInterval) return;
    }
    _lastSysImportant = important;
    _lastSysPush = now;
    SysWidgetBridge.push(s: s, st: st);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
