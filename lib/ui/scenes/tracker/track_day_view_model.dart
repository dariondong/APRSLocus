import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../model/track_log.dart';
import '../../../utils/geo.dart';
import '../../view_models/view_model.dart';

class TrackDayState {
  final DayTrack day;
  final String mapType;
  final bool tileCacheOn;
  final bool offlineOnly;
  final bool playing;
  final double speed;
  final double progress;
  final bool follow;
  final bool chartOpen;
  final Set<String> visibleSeries;
  final Float64List animT;
  final Float64List cumKm;
  final double totalAnimSec;
  final int chartBucketCount;
  final Float64List? chartHr;
  final Float64List? chartSpd;
  final Float64List? chartDist;

  const TrackDayState({
    required this.day,
    this.mapType = 'gaode',
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.playing = false,
    this.speed = 1.0,
    this.progress = 0.0,
    this.follow = false,
    this.chartOpen = true,
    this.visibleSeries = const <String>{'hr', 'spd', 'dist'},
    required this.animT,
    required this.cumKm,
    this.totalAnimSec = 0.0,
    this.chartBucketCount = 0,
    this.chartHr,
    this.chartSpd,
    this.chartDist,
  });

  int get pointCount => day.points.length;

  bool get canPlay => pointCount >= 2;

  bool get hasEnoughCharts => chartBucketCount >= 2;

  bool get isDone => progress >= 1.0;

  Duration get baseDuration {
    final ms = (pointCount * 200).clamp(10000, 30000);
    return Duration(milliseconds: ms.toInt());
  }

  Duration get scaledDuration => Duration(
        microseconds: (baseDuration.inMicroseconds / speed).round(),
      );

  int get currentIndex {
    final n = pointCount;
    if (n < 2) return 0;
    if (totalAnimSec <= 0) {
      return ((progress * (n - 1)).round()).clamp(0, n - 1);
    }
    final t = progress * totalAnimSec;
    var lo = 0;
    var hi = n - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (animT[mid] <= t) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  int get chartCursor {
    if (chartBucketCount == 0 || pointCount == 0) return 0;
    return (((currentIndex + 0.5) * chartBucketCount / pointCount).floor())
        .clamp(0, chartBucketCount - 1);
  }

  double get totalDistanceKm =>
      cumKm.isEmpty ? 0.0 : cumKm[pointCount - 1];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackDayState &&
          identical(other.day, day) &&
          other.mapType == mapType &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.playing == playing &&
          other.speed == speed &&
          other.progress == progress &&
          other.follow == follow &&
          other.chartOpen == chartOpen &&
          setEquals(other.visibleSeries, visibleSeries) &&
          identical(other.animT, animT) &&
          identical(other.cumKm, cumKm) &&
          other.totalAnimSec == totalAnimSec &&
          other.chartBucketCount == chartBucketCount &&
          identical(other.chartHr, chartHr) &&
          identical(other.chartSpd, chartSpd) &&
          identical(other.chartDist, chartDist);

  @override
  int get hashCode => Object.hash(
        day,
        mapType,
        tileCacheOn,
        offlineOnly,
        playing,
        speed,
        progress,
        follow,
        chartOpen,
        Object.hashAll(visibleSeries),
        animT,
        cumKm,
        totalAnimSec,
        chartBucketCount,
        chartHr,
        chartSpd,
        chartDist,
      );
}

class TrackDayViewModel extends ViewModel<TrackDayState> {
  static const double _gapCapSec = 45;
  static const int _chartBuckets = 240;

  TrackDayViewModel({
    required this._settings,
    required DayTrack day,
  }) : super(_initialState(day)) {
    _settings.addListener(_sync);
    _sync();
  }

  final MapSettingsRepository _settings;
  bool _playing = false;
  double _speed = 1.0;
  double _progress = 0.0;
  bool _follow = false;
  bool _chartOpen = true;
  final Set<String> _series = <String>{'hr', 'spd', 'dist'};
  bool _disposed = false;

  static TrackDayState _initialState(DayTrack day) {
    final pts = day.points;
    final n = pts.length;
    final animT = Float64List(n);
    final cumKm = Float64List(n);
    var anim = 0.0;
    var km = 0.0;
    for (var i = 0; i < n; i++) {
      if (i > 0) {
        final dt = pts[i]
                .time
                .difference(pts[i - 1].time)
                .inMilliseconds
                .abs() /
            1000.0;
        anim += dt > _gapCapSec ? _gapCapSec : dt;
        km += haversine(
          pts[i - 1].lat,
          pts[i - 1].lng,
          pts[i].lat,
          pts[i].lng,
        );
      }
      animT[i] = anim;
      cumKm[i] = km;
    }

    var chartCount = 0;
    Float64List? cHr;
    Float64List? cSpd;
    Float64List? cDist;
    if (n >= 2) {
      final buckets = math.min(_chartBuckets, n);
      final rawHr = Float64List(buckets);
      final rawSpd = Float64List(buckets);
      final rawDist = Float64List(buckets);
      var hrLo = double.infinity;
      var hrHi = -double.infinity;
      var spHi = 0.0;
      final distTotal = cumKm[n - 1];
      for (var b = 0; b < buckets; b++) {
        final from = (b * n / buckets).floor();
        final to = math.min(n, ((b + 1) * n / buckets).ceil());
        var hrSum = 0;
        var hrN = 0;
        var spMax = 0.0;
        var lastKm = 0.0;
        for (var i = from; i < to; i++) {
          final h = pts[i].hr;
          if (h != null && h > 0) {
            hrSum += h;
            hrN++;
          }
          if (pts[i].speedKmh > spMax) spMax = pts[i].speedKmh;
          lastKm = cumKm[i];
        }
        final hrAvg = hrN == 0 ? double.nan : hrSum / hrN;
        rawHr[b] = hrAvg;
        rawSpd[b] = spMax;
        rawDist[b] = lastKm;
        if (hrN > 0) {
          if (hrAvg < hrLo) hrLo = hrAvg;
          if (hrAvg > hrHi) hrHi = hrAvg;
        }
        if (spMax > spHi) spHi = spMax;
      }
      chartCount = buckets;
      cHr = _normSeries(rawHr, hrLo, hrHi);
      cSpd = _normSeries(rawSpd, 0, spHi);
      cDist = _normSeries(rawDist, 0, distTotal);
    }

    return TrackDayState(
      day: day,
      animT: animT,
      cumKm: cumKm,
      totalAnimSec: anim,
      chartBucketCount: chartCount,
      chartHr: cHr,
      chartSpd: cSpd,
      chartDist: cDist,
    );
  }

  static Float64List _normSeries(Float64List v, double lo, double hi) {
    final out = Float64List(v.length);
    final span = hi - lo;
    for (var i = 0; i < v.length; i++) {
      final x = v[i];
      if (x.isNaN) {
        out[i] = double.nan;
        continue;
      }
      out[i] = span <= 0 ? 0.5 : ((x - lo) / span).clamp(0.0, 1.0);
    }
    return out;
  }

  void _sync() {
    if (_disposed) return;
    final next = TrackDayState(
      day: state.day,
      mapType: _settings.mapType,
      tileCacheOn: _settings.tileCacheOn,
      offlineOnly: _settings.offlineOnly,
      playing: _playing,
      speed: _speed,
      progress: _progress,
      follow: _follow,
      chartOpen: _chartOpen,
      visibleSeries: Set<String>.unmodifiable(_series),
      animT: state.animT,
      cumKm: state.cumKm,
      totalAnimSec: state.totalAnimSec,
      chartBucketCount: state.chartBucketCount,
      chartHr: state.chartHr,
      chartSpd: state.chartSpd,
      chartDist: state.chartDist,
    );
    if (next == state) return;
    state = next;
  }

  void setPlaying(bool playing) {
    if (_disposed || _playing == playing) return;
    _playing = playing;
    _sync();
  }

  void setSpeed(double speed) {
    if (_disposed || _speed == speed) return;
    _speed = speed;
    _sync();
  }

  void setProgress(double value) {
    if (_disposed) return;
    final clamped = value.clamp(0.0, 1.0);
    if (_progress == clamped) return;
    _progress = clamped;
    _sync();
  }

  void setFollow(bool follow) {
    if (_disposed || _follow == follow) return;
    _follow = follow;
    _sync();
  }

  void setChartOpen(bool open) {
    if (_disposed || _chartOpen == open) return;
    _chartOpen = open;
    _sync();
  }

  void toggleSeries(String key) {
    if (_disposed) return;
    if (!_series.remove(key)) {
      _series.add(key);
    }
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_sync);
    super.dispose();
  }
}
