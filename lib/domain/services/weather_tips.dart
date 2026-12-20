import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../model/weather.dart';

enum TipLevel { danger, warn, good, tip }

class HamTip {
  final IconData icon;
  final String text;
  final Color color;
  final TipLevel level;
  const HamTip(this.icon, this.text, this.color, this.level);
}

bool _nearClock(String hhmm, int nowMin, {int win = 60}) {
  final p = hhmm.split(':');
  if (p.length < 2) return false;
  final h = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  if (h == null || m == null) return false;
  var d = (h * 60 + m - nowMin).abs();
  if (d > 720) d = 1440 - d;
  return d <= win;
}

List<HamTip> hamTipsFromData(
  WeatherNow? w,
  AirNow? air,
  List<WeatherDaily> daily,
  AppLocalizations s,
) {
  if (w == null) {
    return const [];
  }
  const cDanger = Color(0xFFE11D48);
  const cWarn = Color(0xFFD97706);
  const cGood = Color(0xFF16A34A);
  const cTip = Color(0xFF2563EB);
  const cCold = Color(0xFF0E7490);
  const cViolet = Color(0xFF7C3AED);

  final n = int.tryParse(w.icon) ?? -1;
  final t = int.tryParse(w.temp) ?? 0;
  final wind = int.tryParse(w.windScale) ?? 0;
  final hum = int.tryParse(w.humidity) ?? 0;
  final vis = double.tryParse(w.vis) ?? 30;
  final precip = double.tryParse(w.precip);
  final pressure = double.tryParse(w.pressure) ?? 1013;
  final dew = double.tryParse(w.dew);
  final isRain = (n >= 300 && n < 400) || (precip != null && precip > 0);
  final isThunder = n == 302 || n == 303 || n == 304;
  final isShower = n == 300 || n == 301;
  final isExtreme = n == 308 || (n >= 310 && n <= 318);
  final isSnow = n >= 400 && n < 500;
  final isDust = n == 503 || n == 504 || n == 507 || n == 508;
  final isHaze = n == 502 || n == 511 || n == 512 || n == 513;
  final aqi = air?.aqiValue ?? -1;
  final uv = int.tryParse(
          daily.isNotEmpty ? daily.first.uvIndex : '') ??
      -1;
  final nowD = DateTime.now();
  final nowMin = nowD.hour * 60 + nowD.minute;

  final danger = <HamTip>[];
  final warn = <HamTip>[];
  final good = <HamTip>[];
  final tip = <HamTip>[];

  if (isThunder) {
    danger.add(HamTip(Icons.flash_on_rounded, s.hamStorm1, cDanger, TipLevel.danger));
    danger.add(HamTip(Icons.power_off_rounded, s.hamStorm3, cDanger, TipLevel.danger));
    warn.add(HamTip(Icons.warning_amber_rounded, s.hamStorm2, cWarn, TipLevel.warn));
    warn.add(HamTip(Icons.graphic_eq_rounded, s.hamStorm4, cWarn, TipLevel.warn));
  }
  if (isExtreme) {
    danger.add(HamTip(Icons.water_rounded, s.hamExtreme, cDanger, TipLevel.danger));
  }
  if (wind >= 6) {
    danger.add(HamTip(Icons.air_rounded, s.hamGale('$wind'), cDanger, TipLevel.danger));
  }

  if (isRain && !isShower) {
    tip.add(HamTip(Icons.umbrella_rounded, s.hamRain, cTip, TipLevel.tip));
  }
  if (isShower) {
    tip.add(HamTip(Icons.umbrella_rounded, s.hamShower, cTip, TipLevel.tip));
  }
  if ((n >= 300 && n < 400) && (n >= 310 || n == 301 || n == 307)) {
    tip.add(HamTip(Icons.wifi_tethering_rounded, s.hamRainFade, cTip, TipLevel.tip));
  }
  if (isSnow || t <= 2) {
    warn.add(HamTip(Icons.ac_unit_rounded, s.hamCold, cCold, TipLevel.warn));
  }
  if (isSnow) {
    warn.add(HamTip(Icons.icecream_rounded, s.hamIce, cCold, TipLevel.warn));
  }
  if (t <= 0) {
    warn.add(HamTip(
        Icons.device_thermostat_rounded, s.hamFrost, cCold, TipLevel.warn));
  }
  if (wind >= 5 && wind < 6) {
    warn.add(HamTip(Icons.air_rounded, s.hamWind('$wind'), cWarn, TipLevel.warn));
  }
  if (wind == 4) {
    tip.add(HamTip(Icons.flag_rounded, s.hamWindExtra('$wind'), cWarn, TipLevel.tip));
  }
  if (t >= 35) {
    warn.add(HamTip(Icons.local_fire_department_rounded, s.hamHot('$t'), cWarn, TipLevel.warn));
    warn.add(HamTip(Icons.thermostat_rounded, s.hamHeat2, cWarn, TipLevel.warn));
  } else if (t >= 33) {
    tip.add(HamTip(Icons.local_fire_department_rounded, s.hamHot('$t'), cWarn, TipLevel.tip));
  }
  if (hum >= 85) {
    tip.add(HamTip(Icons.water_drop_rounded, s.hamHumid('$hum'), cTip, TipLevel.tip));
  }
  if (vis < 3) {
    warn.add(HamTip(Icons.blur_on_rounded, s.hamFog(w.vis), cViolet, TipLevel.warn));
  }
  if (isDust) {
    warn.add(HamTip(Icons.grain_rounded, s.hamDust, cViolet, TipLevel.warn));
  }
  if (aqi > 150 || isHaze) {
    warn.add(HamTip(Icons.masks_rounded, s.hamAir, cViolet, TipLevel.warn));
  }
  if (dew != null && (t - dew) <= 3) {
    tip.add(HamTip(Icons.opacity_rounded,
        s.hamDew((t - dew).toStringAsFixed(0)), cTip, TipLevel.tip));
  }
  if (uv >= 8) {
    tip.add(HamTip(Icons.wb_sunny_rounded, s.hamUV('$uv'), cWarn, TipLevel.tip));
  }

  if (pressure > 0 && pressure <= 1000) {
    warn.add(HamTip(Icons.trending_down_rounded, s.hamLowPressure(w.pressure), cWarn, TipLevel.warn));
  }
  if (pressure >= 1020) {
    good.add(HamTip(Icons.waves_rounded, s.hamHighPressure(w.pressure), cGood, TipLevel.good));
  }
  if (daily.isNotEmpty) {
    final d0 = daily.first;
    if (_nearClock(d0.sunrise, nowMin) || _nearClock(d0.sunset, nowMin)) {
      good.add(HamTip(Icons.wb_twilight_rounded, s.hamGrayLine, cGood, TipLevel.good));
    }
  }
  if (nowD.hour >= 20 || nowD.hour < 5) {
    good.add(HamTip(Icons.nightlight_round, s.hamNight, cGood, TipLevel.good));
  }
  if (danger.isEmpty && warn.isEmpty && !isRain && !isSnow && vis >= 3) {
    good.add(HamTip(Icons.rss_feed_rounded, s.hamGood, cGood, TipLevel.good));
  }

  return [...danger, ...warn, ...good, ...tip];
}

String airLabel(int aqi, AppLocalizations s) {
  if (aqi < 0) return '--';
  if (aqi <= 50) return s.airExcellent;
  if (aqi <= 100) return s.airGood;
  if (aqi <= 150) return s.airModerate;
  if (aqi <= 200) return s.airUnhealthy;
  if (aqi <= 300) return s.airVeryUnhealthy;
  return s.airHazardous;
}

String hamLevelLabel(TipLevel l, AppLocalizations s) {
  switch (l) {
    case TipLevel.danger:
      return s.hamLevelDanger;
    case TipLevel.warn:
      return s.hamLevelWarn;
    case TipLevel.good:
      return s.hamLevelGood;
    case TipLevel.tip:
      return s.hamLevelTip;
  }
}
