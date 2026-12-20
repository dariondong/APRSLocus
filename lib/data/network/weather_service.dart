import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../model/weather.dart';

const String kQwHost = String.fromEnvironment('QWEATHER_HOST',
    defaultValue: 'pf4ewvjfqj.re.qweatherapi.com');
const String kQwKey = String.fromEnvironment('QWEATHER_KEY',
    defaultValue: '');

class WeatherCenter {
  WeatherCenter._();
  static final WeatherCenter instance = WeatherCenter._();

  final ValueNotifier<int> version = ValueNotifier<int>(0);

  WeatherNow? now;
  bool loading = false;
  int errorCode = 0;
  double? lat, lng;
  bool _busy = false;

  List<WeatherDaily> daily = const [];
  AirNow? air;
  List<WeatherDaily> daily15 = const [];
  bool loading15 = false;
  int errorCode15 = 0;
  bool _busy15 = false;

  String? simIcon;
  String simText = '模拟';
  String simTemp = '24';
  String simPrecip = '0';

  bool get simulating => simIcon != null;

  void setSimulation(String? icon,
      {String text = '模拟', String temp = '24', String precip = '0'}) {
    if (icon == null) {
      simIcon = null;
      version.value++;
      return;
    }
    simIcon = icon;
    simText = text;
    simTemp = temp;
    simPrecip = precip;
    _applySimToNow();
    _applySimAux();
    version.value++;
  }

  void _applySimAux() {
    final icon = simIcon;
    if (icon == null) return;
    final base = int.tryParse(simTemp) ?? 24;
    final nowD = DateTime.now();
    const codes = ['100', '101', '104', '305', '306', '307', '400', '501'];
    List<WeatherDaily> gen(int days) => [
          for (var i = 0; i < days; i++)
            WeatherDaily(
              fxDate: _fmtDate(nowD.add(Duration(days: i))),
              tempMax: '${base + 4 - (i % 3)}',
              tempMin: '${base - 5 + (i % 4)}',
              iconDay: i == 0 ? icon : codes[i % codes.length],
              textDay: i == 0 ? simText : '模拟',
              precip: simPrecip,
              humidity: '55',
              uvIndex: '${i % 6}',
              windDirDay: '--',
              windScaleDay: '2',
              windSpeedDay: '9',
              sunrise: '06:12',
              sunset: '18:40',
            ),
        ];
    daily = gen(3);
    daily15 = gen(15);
    air = const AirNow(
        aqi: '42', category: '', primary: '', pm2p5: '18', pm10: '32');
    updated = DateTime.now();
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _applySimToNow() {
    final nowT = DateTime.now();
    now = WeatherNow(
      temp: simTemp,
      text: simText,
      icon: simIcon!,
      feelsLike: simTemp,
      humidity: '50',
      windDir: '--',
      windScale: '2',
      windSpeed: '8',
      pressure: '1013',
      vis: '20',
      precip: simPrecip,
      cloud: '40',
      dew: simTemp,
      obsTime: nowT.toIso8601String(),
      city: null,
    );
    updated = nowT;
    errorCode = 0;
    loading = false;
  }

  bool get hasData => now != null;

  bool _withinTtl(double lat, double lng) {
    final n = now;
    if (n == null || updated == null) return false;
    if (DateTime.now().difference(updated!) > const Duration(minutes: 15)) {
      return false;
    }
    if (this.lat == null || this.lng == null) return false;
    final d = _haversineKm(this.lat!, this.lng!, lat, lng);
    return d < 3.0;
  }

  DateTime? updated;

  Future<void> load(double lat, double lng, {bool force = false}) async {
    if (simulating) return;
    if (_busy) return;
    if (!force && _withinTtl(lat, lng)) return;
    _busy = true;
    loading = true;
    errorCode = 0;
    this.lat = lat;
    this.lng = lng;
    version.value++;
    try {
      final cityF = _fetchCity(lat, lng);
      final d3F = _fetchDaily(lat, lng, 3);
      final airF = _fetchAir(lat, lng);
      final n = await _fetchNow(lat, lng);
      final city = await cityF;
      final d3 = await d3F;
      final airNow = await airF;
      if (n != null) {
        now = WeatherNow(
          temp: n.temp,
          text: n.text,
          icon: n.icon,
          feelsLike: n.feelsLike,
          humidity: n.humidity,
          windDir: n.windDir,
          windScale: n.windScale,
          windSpeed: n.windSpeed,
          pressure: n.pressure,
          vis: n.vis,
          precip: n.precip,
          cloud: n.cloud,
          dew: n.dew,
          obsTime: n.obsTime,
          city: city ?? n.city,
        );
        daily = d3;
        air = airNow;
        updated = DateTime.now();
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

  static double _haversineKm(double la1, double lo1, double la2, double lo2) {
    const r = 6371.0;
    final dLat = (la2 - la1) * math.pi / 180;
    final dLon = (lo2 - lo1) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(la1 * math.pi / 180) *
            math.cos(la2 * math.pi / 180) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  Future<String?> _fetchCity(double lat, double lng) async {
    try {
      final url =
          'https://$kQwHost/geo/v2/city/lookup?location=$lng,$lat&key=$kQwKey';
      final d = await _getJson(url);
      if (d == null) return null;
      final list = d['location'];
      if (list is List && list.isNotEmpty) {
        final loc = list.first;
        if (loc is Map) {
          final name = loc['name']?.toString();
          final adm1 = loc['adm1']?.toString();
          final adm2 = loc['adm2']?.toString();
          if (adm1 != null && adm1 != name && adm2 != null && adm2 != name) {
            return '$adm1 $name';
          }
          return name ?? adm1;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<WeatherNow?> _fetchNow(double lat, double lng) async {
    final url =
        'https://$kQwHost/v7/weather/now?location=$lng,$lat&key=$kQwKey';
    final d = await _getJson(url);
    if (d == null) return null;
    if ((d['code']?.toString() ?? '') != '200') return null;
    final now = d['now'];
    if (now is! Map) return null;
    String s(Object? v) => (v ?? '').toString();
    return WeatherNow(
      temp: s(now['temp']),
      text: s(now['text']),
      icon: s(now['icon']),
      feelsLike: s(now['feelsLike']),
      humidity: s(now['humidity']),
      windDir: s(now['windDir']),
      windScale: s(now['windScale']),
      windSpeed: s(now['windSpeed']),
      pressure: s(now['pressure']),
      vis: s(now['vis']),
      precip: s(now['precip']),
      cloud: s(now['cloud']),
      dew: s(now['dew']),
      obsTime: s(now['obsTime']),
    );
  }

  Future<List<WeatherDaily>> _fetchDaily(
      double lat, double lng, int days) async {
    try {
      final url =
          'https://$kQwHost/v7/weather/${days}d?location=$lng,$lat&key=$kQwKey';
      final d = await _getJson(url);
      if (d == null) return const [];
      if ((d['code']?.toString() ?? '') != '200') return const [];
      final list = d['daily'];
      if (list is! List) return const [];
      final out = <WeatherDaily>[];
      for (final e in list) {
        if (e is Map) out.add(_dailyFromMap(e));
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static WeatherDaily _dailyFromMap(Map e) {
    String s(Object? v) => (v ?? '').toString();
    return WeatherDaily(
      fxDate: s(e['fxDate']),
      tempMax: s(e['tempMax']),
      tempMin: s(e['tempMin']),
      iconDay: s(e['iconDay']),
      textDay: s(e['textDay']),
      iconNight: s(e['iconNight']),
      textNight: s(e['textNight']),
      precip: s(e['precip']),
      humidity: s(e['humidity']),
      uvIndex: s(e['uvIndex']),
      windDirDay: s(e['windDirDay']),
      windScaleDay: s(e['windScaleDay']),
      windSpeedDay: s(e['windSpeedDay']),
      sunrise: s(e['sunrise']),
      sunset: s(e['sunset']),
      moonPhase: s(e['moonPhase']),
    );
  }

  Future<AirNow?> _fetchAir(double lat, double lng) async {
    try {
      final url =
          'https://$kQwHost/v7/air/now?location=$lng,$lat&key=$kQwKey';
      final d = await _getJson(url);
      if (d == null) return null;
      if ((d['code']?.toString() ?? '') != '200') return null;
      final n = d['now'];
      if (n is! Map) return null;
      String s(Object? v) => (v ?? '').toString();
      return AirNow(
        aqi: s(n['aqi']),
        category: s(n['category']),
        primary: s(n['primary']),
        pm2p5: s(n['pm2p5']),
        pm10: s(n['pm10']),
        no2: s(n['no2']),
        so2: s(n['so2']),
        co: s(n['co']),
        o3: s(n['o3']),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> load15({bool force = false}) async {
    if (simulating) return;
    final la = lat, ln = lng;
    if (la == null || ln == null) {
      errorCode15 = 1;
      return;
    }
    if (_busy15) return;
    if (!force && daily15.isNotEmpty) return;
    _busy15 = true;
    loading15 = true;
    errorCode15 = 0;
    version.value++;
    try {
      final d = await _fetchDaily(la, ln, 15);
      if (d.isNotEmpty) {
        daily15 = d;
      } else {
        errorCode15 = 1;
      }
    } catch (_) {
      errorCode15 = 2;
    } finally {
      _busy15 = false;
      loading15 = false;
      version.value++;
    }
  }

  Future<Map<String, dynamic>?> _getJson(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
      final resp = await req.close().timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final body = await resp.transform(utf8.decoder).join();
      final d = jsonDecode(body);
      if (d is Map) {
        final m = <String, dynamic>{};
        d.forEach((k, v) => m[k.toString()] = v);
        return m;
      }
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
