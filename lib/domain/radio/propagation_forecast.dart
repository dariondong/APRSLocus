import 'dart:math' as math;

import '../../model/hf_state.dart';

class PropagationSample {
  final double elevationDeg;
  final bool night;
  final bool grayline;
  final HfQuality dayQuality;
  final HfQuality nightQuality;

  const PropagationSample({
    required this.elevationDeg,
    required this.night,
    required this.grayline,
    required this.dayQuality,
    required this.nightQuality,
  });

  HfQuality get quality => night ? nightQuality : dayQuality;
}

class PropagationForecast {
  const PropagationForecast({this.hf, this.bandName = defaultBand});

  static const String defaultBand = '30m-20m';

  static const List<String> bandNames = [
    '80m-40m',
    '30m-20m',
    '17m-15m',
    '12m-10m',
  ];

  static const double graylineBoundaryDeg = 6;

  final HfNow? hf;

  final String bandName;

  HfBand? get band => hf?.band(bandName);

  bool get hasData => band != null;

  HfQuality get dayQuality => hfQualityOf(band?.day ?? '');

  HfQuality get nightQuality => hfQualityOf(band?.night ?? '');

  String get bandLabel => band?.label ?? bandName.replaceAll('-', '/');

  PropagationForecast withBand(String name) =>
      PropagationForecast(hf: hf, bandName: name);

  PropagationForecast withHf(HfNow? value) =>
      PropagationForecast(hf: value, bandName: bandName);

  PropagationSample sample(double lat, double lng, DateTime utc) {
    final elevation = solarElevationDeg(lat, lng, utc);
    return PropagationSample(
      elevationDeg: elevation,
      night: elevation < 0,
      grayline: elevation.abs() <= graylineBoundaryDeg,
      dayQuality: dayQuality,
      nightQuality: nightQuality,
    );
  }

  static double solarElevationDeg(double lat, double lng, DateTime at) {
    final t = at.toUtc();
    final n = _dayOfYear(t);
    final hours = t.hour + t.minute / 60 + t.second / 3600;
    final b = 2 * math.pi * (n - 81) / 364;
    final eotMin =
        9.87 * math.sin(2 * b) - 7.53 * math.cos(b) - 1.5 * math.sin(b);
    final decl =
        23.44 * math.pi / 180 * math.sin(2 * math.pi * (n - 81) / 365);
    final solarHour = hours + lng / 15 + eotMin / 60;
    final hourAngle = (solarHour - 12) * 15 * math.pi / 180;
    final latRad = lat * math.pi / 180;
    final sinElev = math.sin(latRad) * math.sin(decl) +
        math.cos(latRad) * math.cos(decl) * math.cos(hourAngle);
    return math.asin(sinElev.clamp(-1.0, 1.0)) * 180 / math.pi;
  }

  static int _dayOfYear(DateTime t) {
    final day = DateTime.utc(t.year, t.month, t.day);
    return day.difference(DateTime.utc(t.year)).inDays + 1;
  }
}
