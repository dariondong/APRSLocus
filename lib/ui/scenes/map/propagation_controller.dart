import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../../../domain/radio/path_loss_colormap.dart';
import '../../../domain/radio/path_loss_engine.dart';
import '../../../domain/radio/path_loss_grid.dart';
import '../../../domain/repositories/hf_repository.dart';
import '../../../domain/repositories/propagation_repository.dart';
import '../../../model/hf_state.dart';
import '../../../model/propagation_overlay_settings.dart';
import 'propagation_worker.dart';

sealed class PropagationState {
  const PropagationState();
}

final class PropagationIdle extends PropagationState {
  const PropagationIdle();
}

final class PropagationLoading extends PropagationState {
  const PropagationLoading({
    this.previousImage,
    this.previousBounds,
    this.previousContours = const [],
    this.previousTheme,
  });

  final ui.Image? previousImage;
  final GeoBounds? previousBounds;
  final List<ContourLayer> previousContours;
  final PropagationVisualTheme? previousTheme;
}

final class PropagationReady extends PropagationState {
  const PropagationReady({
    required this.grid,
    required this.image,
    required this.renderBounds,
    required this.contours,
    required this.theme,
    required this.atmosphere,
    required this.weatherWarning,
  });

  final PathLossGrid grid;
  final ui.Image image;
  final GeoBounds renderBounds;
  final List<ContourLayer> contours;
  final PropagationVisualTheme theme;
  final AtmosphereProfile atmosphere;
  final String? weatherWarning;
}

enum PropagationErrorKind {
  demOfflineMiss,
  demHttpError,
  demNetworkError,
  demDecodeError,
}

final class PropagationError extends PropagationState {
  const PropagationError({
    required this.kind,
    required this.detail,
  });

  final PropagationErrorKind kind;
  final String detail;
}

class PropagationController extends ChangeNotifier {
  PropagationController({
    required PropagationRepository repository,
    required HfRepository hfRepository,
  })  : _repo = repository,
        _hfRepo = hfRepository {
    _repo.addListener(_onRepoChanged);
  }

  final PropagationRepository _repo;
  final HfRepository _hfRepo;

  PropagationState _state = const PropagationIdle();
  int _forecastHour = 0;
  bool _playing = false;
  Timer? _playTimer;
  Timer? _recomputeDebounce;
  int _epoch = 0;
  int _recolorEpoch = 0;
  bool _disposed = false;
  bool _darkBasemap = false;

  double? _originLat;
  double? _originLng;
  double? _gpsAltitudeM;
  double? _demOriginElevationM;
  bool _offlineOnly = false;
  DemElevationGrid? _cachedDem;
  List<AtmosphereProfile> _hourlyProfiles = const [];
  String? _weatherWarning;
  PathLossGrid? _grid;
  ui.Image? _image;
  GeoBounds? _renderBounds;
  ui.Image? _previousImage;
  GeoBounds? _previousRenderBounds;
  int _imageGeneration = 0;
  List<ContourLayer> _contours = const [];
  PropagationVisualTheme? _renderedTheme;
  PointPropagationReadout? _inspectedPoint;
  bool _hfLoading = false;
  String? _hfError;

  PropagationOverlayConfig get config => _repo.config;
  PropagationState get state => _state;
  int get forecastHour => _forecastHour;
  bool get playing => _playing;
  bool get darkBasemap => _darkBasemap;
  PropagationVisualTheme get activeVisualTheme =>
      PropagationVisualTheme.forBasemap(darkBasemap: _darkBasemap);
  PointPropagationReadout? get inspectedPoint => _inspectedPoint;
  HfNow? get hfNow => _hfRepo.now;
  bool get hfLoading => _hfLoading;
  String? get hfError => _hfError;
  double? get originLat => _originLat;
  double? get originLng => _originLng;
  ui.Image? get previousImage => _previousImage;
  GeoBounds? get previousRenderBounds => _previousRenderBounds;
  int get imageGeneration => _imageGeneration;

  void clearPreviousImage() {
    _previousImage?.dispose();
    _previousImage = null;
    _previousRenderBounds = null;
  }
  double? get autoElevationM => _gpsAltitudeM ?? _demOriginElevationM;
  bool get autoElevationFromGps => _gpsAltitudeM != null;
  double? get effectiveStationElevationM =>
      config.stationElevationOverrideM ?? autoElevationM;
  int get maxForecastHour =>
      _hourlyProfiles.isEmpty ? 48 : math.min(48, _hourlyProfiles.length - 1);

  AtmosphereProfile? get currentAtmosphere {
    if (_hourlyProfiles.isEmpty) return null;
    final idx = _forecastHour.clamp(0, _hourlyProfiles.length - 1);
    return _hourlyProfiles[idx];
  }

  DateTime get selectedTimeUtc {
    final atmo = currentAtmosphere;
    if (atmo != null) return atmo.validTimeUtc;
    return DateTime.now().toUtc().add(Duration(hours: _forecastHour));
  }

  void updateConfig(PropagationOverlayConfig next) {
    _repo.updateConfig(next);
  }

  void setDarkBasemap(bool dark) {
    if (_darkBasemap == dark) return;
    _darkBasemap = dark;
    if (_grid != null && config.vhfEnabled) {
      unawaited(_recolorCurrentGrid());
    } else {
      notifyListeners();
    }
  }

  void setOrigin(
    double lat,
    double lng, {
    required bool offlineOnly,
    double? gpsAltitudeM,
  }) {
    final prevLat = _originLat;
    final prevLng = _originLng;
    final validAlt = gpsAltitudeM != null &&
            gpsAltitudeM.isFinite &&
            gpsAltitudeM >= -500.0 &&
            gpsAltitudeM <= 100000.0
        ? gpsAltitudeM
        : null;
    final altChanged = config.stationElevationOverrideM == null &&
        validAlt != null &&
        (_gpsAltitudeM == null || (_gpsAltitudeM! - validAlt).abs() > 15.0);
    final movedSignificantly = prevLat == null ||
        prevLng == null ||
        _approxDistanceKm(prevLat, prevLng, lat, lng) > 0.25;
    final offlineChanged = _offlineOnly != offlineOnly;
    _originLat = lat;
    _originLng = lng;
    _gpsAltitudeM = validAlt;
    _offlineOnly = offlineOnly;
    final needsInitial = _grid == null && _state is PropagationIdle;
    if (config.vhfEnabled &&
        (movedSignificantly ||
            needsInitial ||
            altChanged ||
            (offlineChanged && !offlineOnly))) {
      if (movedSignificantly) {
        _cachedDem = null;
        _demOriginElevationM = null;
        _hourlyProfiles = const [];
      }
      _scheduleRecompute(immediate: _grid == null);
    }
    if (config.hfEnabled && _hfRepo.now == null && !_hfLoading && _hfError == null) {
      unawaited(refreshHf());
    }
  }

  void setForecastHour(int hour) {
    final clamped = hour.clamp(0, maxForecastHour);
    if (clamped == _forecastHour) return;
    _forecastHour = clamped;
    notifyListeners();
    if (config.vhfEnabled) {
      _scheduleRecompute(immediate: false);
    }
  }

  void togglePlayback() {
    if (_playing) {
      _stopPlayback();
      return;
    }
    _playing = true;
    notifyListeners();
    _playTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (_disposed || !config.anyEnabled) {
        _stopPlayback();
        return;
      }
      final next = _forecastHour + 3;
      setForecastHour(next > maxForecastHour ? 0 : next);
    });
  }

  void _stopPlayback() {
    _playTimer?.cancel();
    _playTimer = null;
    if (_playing) {
      _playing = false;
      notifyListeners();
    }
  }

  void inspectAt(double lat, double lng) {
    final grid = _grid;
    if (grid == null || !config.vhfEnabled) {
      if (_inspectedPoint != null) {
        _inspectedPoint = null;
        notifyListeners();
      }
      return;
    }
    _inspectedPoint = PathLossColormap.inspectPoint(
      grid: grid,
      rf: config.activeBandConfig,
      lat: lat,
      lng: lng,
    );
    notifyListeners();
  }

  void clearInspection() {
    if (_inspectedPoint == null) return;
    _inspectedPoint = null;
    notifyListeners();
  }

  Future<void> refreshHf({bool force = false}) async {
    if (_hfLoading) return;
    _hfLoading = true;
    _hfError = null;
    notifyListeners();
    try {
      await _hfRepo.load(force: force);
    } on Exception catch (e) {
      _hfError = e.toString();
    } finally {
      _hfLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> forceRefresh() async {
    _cachedDem = null;
    _demOriginElevationM = null;
    _hourlyProfiles = const [];
    if (config.vhfEnabled) {
      await _runRecompute();
    }
    if (config.hfEnabled) {
      await refreshHf(force: true);
    }
  }

  void _onRepoChanged() {
    if (_disposed) return;
    final cfg = config;
    if (!cfg.anyEnabled) {
      _stopPlayback();
      _inspectedPoint = null;
    }
    if (cfg.hfEnabled && _hfRepo.now == null && !_hfLoading && _hfError == null) {
      unawaited(refreshHf());
    }
    if (!cfg.vhfEnabled) {
      notifyListeners();
      return;
    }
    final grid = _grid;
    final rf = cfg.activeBandConfig;
    final targetElev = effectiveStationElevationM;
    final elevChanged = grid != null &&
        targetElev != null &&
        (grid.originElevationM - targetElev).abs() > 0.5;
    final needsHeavyRecompute = grid == null ||
        grid.freqMhz != rf.freqMhz ||
        grid.txHeightM != rf.txHeightM ||
        grid.rxHeightM != rf.rxHeightM ||
        grid.radiusKm != cfg.radiusKm ||
        grid.noiseEnv != rf.noiseEnv ||
        elevChanged;
    if (needsHeavyRecompute) {
      if (grid != null && grid.radiusKm != cfg.radiusKm) {
        _cachedDem = null;
      }
      _scheduleRecompute(immediate: grid == null);
    } else {
      unawaited(_recolorCurrentGrid());
    }
  }

  void _scheduleRecompute({required bool immediate}) {
    _recomputeDebounce?.cancel();
    if (immediate) {
      unawaited(_runRecompute());
      return;
    }
    _recomputeDebounce = Timer(const Duration(milliseconds: 220), () {
      if (!_disposed && config.vhfEnabled) {
        unawaited(_runRecompute());
      }
    });
  }

  Future<void> _runRecompute() async {
    final lat = _originLat;
    final lng = _originLng;
    if (lat == null || lng == null || !config.vhfEnabled) return;
    final ticket = ++_epoch;
    final cfg = config;
    final rf = cfg.activeBandConfig;

    _state = PropagationLoading(
      previousImage: _image,
      previousBounds: _renderBounds ?? _grid?.bounds,
      previousContours: _contours,
      previousTheme: _renderedTheme,
    );
    notifyListeners();

    final bounds = PathLossEngine.boundsForRadius(lat, lng, cfg.radiusKm);
    var dem = _cachedDem;
    if (dem == null || dem.bounds != bounds) {
      final demResult = await _repo.fetchDemGrid(
        bounds: bounds,
        offlineOnly: _offlineOnly,
      );
      if (_disposed || ticket != _epoch) return;
      switch (demResult) {
        case DemFetchHit(:final grid):
          dem = grid;
          _cachedDem = grid;
          _demOriginElevationM = grid.sample(lat, lng);
        case DemFetchOfflineMiss(:final tileCount):
          _state = PropagationError(
            kind: PropagationErrorKind.demOfflineMiss,
            detail: '$tileCount',
          );
          notifyListeners();
          return;
        case DemFetchHttpError(:final statusCode):
          _state = PropagationError(
            kind: PropagationErrorKind.demHttpError,
            detail: 'HTTP $statusCode',
          );
          notifyListeners();
          return;
        case DemFetchNetworkError(:final message):
          _state = PropagationError(
            kind: PropagationErrorKind.demNetworkError,
            detail: message,
          );
          notifyListeners();
          return;
        case DemFetchDecodeError(:final message):
          _state = PropagationError(
            kind: PropagationErrorKind.demDecodeError,
            detail: message,
          );
          notifyListeners();
          return;
      }
    } else {
      _demOriginElevationM ??= dem.sample(lat, lng);
    }

    if (_hourlyProfiles.isEmpty) {
      final weatherResult = await _repo.fetchHourlyAtmosphere(
        lat: lat,
        lng: lng,
        offlineOnly: _offlineOnly,
      );
      if (_disposed || ticket != _epoch) return;
      switch (weatherResult) {
        case WeatherFetchHit(:final hourlyProfiles):
          _hourlyProfiles = hourlyProfiles;
          _weatherWarning = null;
        case WeatherFetchOfflineMiss():
          _hourlyProfiles = const [];
          _weatherWarning = 'offline';
        case WeatherFetchHttpError(:final statusCode):
          _hourlyProfiles = const [];
          _weatherWarning = 'HTTP $statusCode';
        case WeatherFetchNetworkError(:final message):
          _hourlyProfiles = const [];
          _weatherWarning = message;
        case WeatherFetchParseError(:final message):
          _hourlyProfiles = const [];
          _weatherWarning = message;
      }
    }

    final atmosphere = currentAtmosphere ??
        AtmosphereProfile.standard(
          DateTime.now().toUtc().add(Duration(hours: _forecastHour)),
        );

    final elevOverride = cfg.stationElevationOverrideM ?? _gpsAltitudeM;

    final grid = await computePathLossGridAsync(
      originLat: lat,
      originLng: lng,
      freqMhz: rf.freqMhz,
      txHeightM: rf.txHeightM,
      rxHeightM: rf.rxHeightM,
      radiusKm: cfg.radiusKm,
      dem: dem,
      atmosphere: atmosphere,
      timePercent: cfg.timePercent,
      locationPercent: cfg.locationPercent,
      noiseEnv: rf.noiseEnv,
      originElevationOverrideM: elevOverride,
    );
    if (_disposed || ticket != _epoch) return;

    _grid = grid;
    await _recolorCurrentGrid(expectedTicket: ticket);
  }

  Future<void> _recolorCurrentGrid({int? expectedTicket}) async {
    final grid = _grid;
    if (grid == null || _disposed) return;
    final recolorTicket = ++_recolorEpoch;
    final cfg = config;
    final rf = cfg.activeBandConfig;
    final theme = activeVisualTheme;

    final rendered = PathLossColormap.renderSteppedCoverage(
      grid: grid,
      rf: rf,
      mode: cfg.mode,
      rxTiers: cfg.rxTiers,
      theme: theme,
    );

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rendered.rgba,
      rendered.width,
      rendered.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final nextImage = await completer.future;
    if (_disposed ||
        recolorTicket != _recolorEpoch ||
        (expectedTicket != null && expectedTicket != _epoch)) {
      nextImage.dispose();
      return;
    }

    final oldImage = _image;
    final oldBounds = _renderBounds;
    _previousImage?.dispose();
    _previousImage = oldImage;
    _previousRenderBounds = oldBounds;
    _image = nextImage;
    _renderBounds = rendered.bounds;
    _contours = rendered.contours;
    _renderedTheme = rendered.theme;
    _imageGeneration++;
    final prevInspect = _inspectedPoint;
    if (prevInspect != null) {
      _inspectedPoint = PathLossColormap.inspectPoint(
        grid: grid,
        rf: rf,
        lat: prevInspect.lat,
        lng: prevInspect.lng,
      );
    }
    _state = PropagationReady(
      grid: grid,
      image: nextImage,
      renderBounds: rendered.bounds,
      contours: rendered.contours,
      theme: rendered.theme,
      atmosphere: grid.atmosphere,
      weatherWarning: _weatherWarning,
    );
    notifyListeners();
  }

  static double _approxDistanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dy = (lat2 - lat1) * 111.32;
    final cosLat = math.max(0.15, math.cos(lat1 * math.pi / 180.0));
    final dx = (lng2 - lng1) * 111.32 * cosLat;
    return math.sqrt(dx * dx + dy * dy);
  }

  @override
  void dispose() {
    _disposed = true;
    _playTimer?.cancel();
    _recomputeDebounce?.cancel();
    _repo.removeListener(_onRepoChanged);
    _image?.dispose();
    _image = null;
    _previousImage?.dispose();
    _previousImage = null;
    _previousRenderBounds = null;
    super.dispose();
  }
}
