import 'package:aprslocus/domain/radio/propagation_forecast.dart';
import 'package:aprslocus/model/hf_state.dart';
import 'package:flutter_test/flutter_test.dart';

HfNow _hfFor(String band, {String day = 'Good', String night = 'Poor'}) {
  return HfNow(
    sfi: '100',
    aIndex: '5',
    kIndex: '2',
    xray: 'B1',
    sunspots: '50',
    solarWind: '400',
    geomag: 'QUIET',
    noise: 'S1',
    muf: '20',
    bands: [HfBand(name: band, day: day, night: night)],
    updated: 'test',
  );
}

void main() {
  group('PropagationForecast solar elevation', () {
    test('太阳高度角：赤道春分正午接近 90°，午夜接近 -90°', () {
      final noon = PropagationForecast.solarElevationDeg(
        0,
        0,
        DateTime.utc(2026, 3, 20, 12),
      );
      final midnight = PropagationForecast.solarElevationDeg(
        0,
        0,
        DateTime.utc(2026, 3, 20, 0),
      );
      expect(noon, closeTo(90, 4));
      expect(midnight, closeTo(-90, 4));
    });

    test('北京夏至正午高、午夜低；北极夏季太阳高度约等于黄赤交角', () {
      final beijingNoon = PropagationForecast.solarElevationDeg(
        39.9,
        116.4,
        DateTime.utc(2026, 6, 21, 4),
      );
      final beijingMidnight = PropagationForecast.solarElevationDeg(
        39.9,
        116.4,
        DateTime.utc(2026, 6, 21, 16),
      );
      final pole = PropagationForecast.solarElevationDeg(
        90,
        0,
        DateTime.utc(2026, 6, 21, 12),
      );
      expect(beijingNoon, greaterThan(65));
      expect(beijingMidnight, lessThan(-20));
      expect(pole, closeTo(23.44, 2));
    });
  });

  group('PropagationForecast sample', () {
    test('昼夜与灰线边界、白天/夜间质量选择', () {
      final hf = _hfFor('80m-40m', day: 'Good', night: 'Poor');
      final forecast = PropagationForecast(hf: hf, bandName: '80m-40m');
      final day = forecast.sample(
        0,
        0,
        DateTime.utc(2026, 3, 20, 12),
      );
      expect(day.night, isFalse);
      expect(day.grayline, isFalse);
      expect(day.quality, HfQuality.good);

      final gray = forecast.sample(
        0,
        0,
        DateTime.utc(2026, 3, 20, 6),
      );
      expect(gray.grayline, isTrue);
      expect(gray.night, isTrue);
      expect(gray.quality, HfQuality.poor);

      final night = forecast.sample(
        0,
        0,
        DateTime.utc(2026, 3, 20, 0),
      );
      expect(night.night, isTrue);
      expect(night.grayline, isFalse);
      expect(night.quality, HfQuality.poor);
    });

    test('未知波段或无数据时 hasData 为 false、质量为 unknown', () {
      final hf = _hfFor('80m-40m');
      final missing = PropagationForecast(hf: hf, bandName: '12m-10m');
      expect(missing.hasData, isFalse);
      expect(missing.dayQuality, HfQuality.unknown);
      expect(missing.bandLabel, '12m/10m');
      final empty = PropagationForecast(hf: null);
      expect(empty.hasData, isFalse);
      expect(empty.sample(0, 0, DateTime.utc(2026, 3, 20, 12)).quality,
          HfQuality.unknown);
    });

    test('波段列表与切换、质量标签', () {
      final hf = _hfFor('30m-20m', day: 'Fair', night: 'Good');
      final forecast = PropagationForecast(hf: hf);
      expect(PropagationForecast.bandNames, contains(forecast.bandName));
      expect(forecast.bandLabel, '30m/20m');
      expect(forecast.dayQuality, HfQuality.fair);
      expect(forecast.nightQuality, HfQuality.good);
      final switched = forecast.withBand('30m-20m');
      expect(switched.bandName, '30m-20m');
      expect(forecast.withHf(null).hasData, isFalse);
    });
  });

  group('PropagationForecast station-centered ionospheric probability', () {
    test('3M白天受D层吸收衰减强于夜间，21M存在近距越距盲区且支持全球多跳', () {
      final hf = HfNow(
        sfi: '165',
        aIndex: '6',
        kIndex: '2',
        xray: 'C1',
        sunspots: '110',
        solarWind: '380',
        geomag: 'QUIET',
        noise: 'S1',
        muf: '28',
        bands: const [
          HfBand(name: '80m-40m', day: 'Poor', night: 'Good'),
          HfBand(name: '17m-15m', day: 'Good', night: 'Poor'),
        ],
        updated: 'test',
      );
      final dayUtc = DateTime.utc(2026, 3, 20, 4);
      final nightUtc = DateTime.utc(2026, 3, 20, 16);

      final hf3m = PropagationForecast(
        hf: hf,
        bandName: '80m-40m',
        freqMhz: 3.50,
        originLat: 39.9,
        originLng: 116.4,
      );
      final dayDx3m = hf3m.sample(31.2, 121.5, dayUtc);
      final nightDx3m = hf3m.sample(31.2, 121.5, nightUtc);
      expect(nightDx3m.reachability, greaterThan(dayDx3m.reachability));

      final hf21m = PropagationForecast(
        hf: hf,
        bandName: '17m-15m',
        freqMhz: 21.10,
        originLat: 39.9,
        originLng: 116.4,
      );
      final skipZone = hf21m.sample(37.0, 116.4, dayUtc);
      final oneHop = hf21m.sample(22.3, 114.2, dayUtc);
      final globalDx = hf21m.sample(-33.9, 151.2, dayUtc);
      expect(oneHop.reachability, greaterThan(skipZone.reachability));
      expect(globalDx.distanceKm, greaterThan(8000.0));
      expect(globalDx.hops, greaterThanOrEqualTo(3));
      expect(globalDx.reachability, greaterThan(0.25));
    });
  });
}
