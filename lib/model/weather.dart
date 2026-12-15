class WeatherNow {
  final String temp;
  final String text;
  final String icon;
  final String feelsLike;
  final String humidity;
  final String windDir;
  final String windScale;
  final String windSpeed;
  final String pressure;
  final String vis;
  final String precip;
  final String cloud;
  final String dew;
  final String obsTime;
  final String? city;

  const WeatherNow({
    required this.temp,
    required this.text,
    required this.icon,
    required this.feelsLike,
    required this.humidity,
    required this.windDir,
    required this.windScale,
    required this.windSpeed,
    required this.pressure,
    required this.vis,
    required this.precip,
    required this.cloud,
    required this.dew,
    required this.obsTime,
    this.city,
  });

  String get obsTimeShort {
    final t = DateTime.tryParse(obsTime);
    if (t == null) return obsTime;
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  String get tempDisplay => temp;
}

class AirNow {
  final String aqi;
  final String category;
  final String primary;
  final String pm2p5;
  final String pm10;
  final String no2;
  final String so2;
  final String co;
  final String o3;

  const AirNow({
    required this.aqi,
    required this.category,
    required this.primary,
    this.pm2p5 = '',
    this.pm10 = '',
    this.no2 = '',
    this.so2 = '',
    this.co = '',
    this.o3 = '',
  });

  int get aqiValue => int.tryParse(aqi) ?? -1;

  int get aqiColorArgb {
    final v = aqiValue;
    if (v < 0) return 0xFF94A3B8;
    if (v <= 50) return 0xFF22C55E;
    if (v <= 100) return 0xFFEAB308;
    if (v <= 150) return 0xFFF97316;
    if (v <= 200) return 0xFFEF4444;
    if (v <= 300) return 0xFFA21CAF;
    return 0xFF8B1A1A;
  }
}

class WeatherDaily {
  final String fxDate;
  final String tempMax;
  final String tempMin;
  final String iconDay;
  final String textDay;
  final String iconNight;
  final String textNight;
  final String precip;
  final String humidity;
  final String uvIndex;
  final String windDirDay;
  final String windScaleDay;
  final String windSpeedDay;
  final String sunrise;
  final String sunset;
  final String moonPhase;

  const WeatherDaily({
    required this.fxDate,
    required this.tempMax,
    required this.tempMin,
    required this.iconDay,
    required this.textDay,
    this.iconNight = '',
    this.textNight = '',
    this.precip = '',
    this.humidity = '',
    this.uvIndex = '',
    this.windDirDay = '',
    this.windScaleDay = '',
    this.windSpeedDay = '',
    this.sunrise = '',
    this.sunset = '',
    this.moonPhase = '',
  });

  int get maxV => int.tryParse(tempMax) ?? 0;
  int get minV => int.tryParse(tempMin) ?? 0;
  DateTime? get date => DateTime.tryParse(fxDate);
}
