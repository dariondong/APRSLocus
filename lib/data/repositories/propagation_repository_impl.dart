import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';
import '../../domain/radio/path_loss_engine.dart';
import '../../domain/radio/path_loss_grid.dart';
import '../../domain/repositories/propagation_repository.dart';
import '../../model/propagation_overlay_settings.dart';
import '../cache/dem_tile_cache.dart';
import '../network/http_send.dart';

class _WeatherCacheEntry {
  const _WeatherCacheEntry({
    required this.fetchedAt,
    required this.profiles,
  });

  final DateTime fetchedAt;
  final List<AtmosphereProfile> profiles;
}

class PropagationRepositoryImpl extends ChangeNotifier
    implements PropagationRepository, PersistableSection {
  PropagationRepositoryImpl({
    DemTileCache? demCache,
    VoidCallback? onPersistRequested,
  })  : _demCache = demCache ?? DemTileCache(),
        _onPersistRequested = onPersistRequested;

  static const String prefKeyConfig = 'propOverlayConfig';
  static const List<int> _pressureLevelsHpa = [
    1000,
    975,
    950,
    925,
    900,
    850,
    700,
    600,
    500,
  ];
  static const Duration _weatherTtl = Duration(minutes: 60);

  final DemTileCache _demCache;
  final VoidCallback? _onPersistRequested;
  final Map<String, _WeatherCacheEntry> _weatherCache = {};

  PropagationOverlayConfig _config = PropagationOverlayConfig.defaults();

  @override
  PropagationOverlayConfig get config => _config;

  @override
  void updateConfig(PropagationOverlayConfig next) {
    _config = next;
    notifyListeners();
    _onPersistRequested?.call();
  }

  @override
  Set<String> get prefKeys => const {prefKeyConfig};

  @override
  Future<void> load(PrefReader prefs) async {
    final raw = prefs.getString(prefKeyConfig);
    if (raw == null || raw.isEmpty) {
      _config = PropagationOverlayConfig.defaults();
      return;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('propOverlayConfig must be a JSON object');
    }
    _config = PropagationOverlayConfig.fromJson(decoded);
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setString(prefKeyConfig, jsonEncode(_config.toJson()));
  }

  @override
  Future<void> resetToDefaults() async {
    _config = PropagationOverlayConfig.defaults();
    notifyListeners();
  }

  @override
  Future<DemFetchResult> fetchDemGrid({
    required GeoBounds bounds,
    required bool offlineOnly,
  }) async {
    final z = _chooseDemZoom(bounds);
    final n = 1 << z;
    final xMin = _lngToTileX(bounds.west, n);
    final xMax = _lngToTileX(bounds.east, n);
    final yMin = _latToTileY(bounds.north, n);
    final yMax = _latToTileY(bounds.south, n);

    final coords = <(int, int)>[];
    for (var ty = yMin; ty <= yMax; ty++) {
      for (var tx = xMin; tx <= xMax; tx++) {
        coords.add((tx, ty));
      }
    }

    final outcomes = await Future.wait(
      coords.map((c) => _loadSingleTile(z, c.$1, c.$2, offlineOnly)),
    );

    final tiles = <String, Float32List>{};
    var missingCount = 0;
    for (var i = 0; i < coords.length; i++) {
      final (tx, ty) = coords[i];
      final key = '$z/$tx/$ty';
      switch (outcomes[i]) {
        case _SingleTileHit(:final heights):
          tiles[key] = heights;
        case _SingleTileOfflineMiss():
          missingCount++;
        case _SingleTileError(:final error):
          return error;
      }
    }

    if (missingCount > 0) {
      return DemFetchOfflineMiss(missingCount);
    }

    const sampleCols = 400;
    const sampleRows = 400;
    final gridElev = Float32List(sampleCols * sampleRows);
    final xCount = xMax - xMin + 1;
    final yCount = yMax - yMin + 1;
    final mosaicW = xCount * 256;
    final mosaicH = yCount * 256;

    double sampleMosaic(int mx, int my) {
      final cx = mx.clamp(0, mosaicW - 1);
      final cy = my.clamp(0, mosaicH - 1);
      final tx = xMin + (cx >> 8);
      final ty = yMin + (cy >> 8);
      final px = cx & 0xFF;
      final py = cy & 0xFF;
      return tiles['$z/$tx/$ty']![(py << 8) + px];
    }

    for (var row = 0; row < sampleRows; row++) {
      final lat = bounds.north - (row / (sampleRows - 1)) * bounds.latSpan;
      final fyMosaic = (_latToTileYFloat(lat, n) - yMin) * 256.0 - 0.5;
      final my0 = fyMosaic.floor();
      final tyFrac = (fyMosaic - my0).clamp(0.0, 1.0);
      final rowOff = row * sampleCols;
      for (var col = 0; col < sampleCols; col++) {
        final lng = bounds.west + (col / (sampleCols - 1)) * bounds.lngSpan;
        final fxMosaic = (_lngToTileXFloat(lng, n) - xMin) * 256.0 - 0.5;
        final mx0 = fxMosaic.floor();
        final txFrac = (fxMosaic - mx0).clamp(0.0, 1.0);

        final h00 = sampleMosaic(mx0, my0);
        final h10 = sampleMosaic(mx0 + 1, my0);
        final h01 = sampleMosaic(mx0, my0 + 1);
        final h11 = sampleMosaic(mx0 + 1, my0 + 1);
        final top = h00 + (h10 - h00) * txFrac;
        final bot = h01 + (h11 - h01) * txFrac;
        gridElev[rowOff + col] = top + (bot - top) * tyFrac;
      }
    }

    return DemFetchHit(
      DemElevationGrid(
        bounds: bounds,
        cols: sampleCols,
        rows: sampleRows,
        elevationsM: gridElev,
      ),
    );
  }

  Future<_SingleTileOutcome> _loadSingleTile(
    int z,
    int tx,
    int ty,
    bool offlineOnly,
  ) async {
    final key = '$z/$tx/$ty';
    final cached = await _demCache.getDecodedTile(z, tx, ty);
    if (cached != null) {
      return _SingleTileHit(cached);
    }
    final diskPng = await _demCache.getRawPng(z, tx, ty);
    if (diskPng != null) {
      final decoded = await _decodeTerrariumPng(diskPng);
      return switch (decoded) {
        _TerrariumOk(:final heights) => () async {
            await _demCache.putTile(z, tx, ty, diskPng, heights);
            return _SingleTileHit(heights);
          }(),
        _TerrariumFail(:final reason) => Future.value(
            _SingleTileError(DemFetchDecodeError('$key: $reason')),
          ),
      };
    }
    if (offlineOnly) {
      return const _SingleTileOfflineMiss();
    }
    final url = _config.demUrlTemplate
        .replaceAll('{z}', '$z')
        .replaceAll('{x}', '$tx')
        .replaceAll('{y}', '$ty');
    final uri = Uri.parse(url);
    final fetchOutcome = await _fetchTileBytesWithRetry(uri);
    switch (fetchOutcome) {
      case _TileBytesOk(:final bytes):
        if (!DemTileCache.isValidPng(bytes)) {
          return _SingleTileError(
            DemFetchDecodeError('Invalid PNG header for $key'),
          );
        }
        final decoded = await _decodeTerrariumPng(bytes);
        switch (decoded) {
          case _TerrariumOk(:final heights):
            await _demCache.putTile(z, tx, ty, bytes, heights);
            return _SingleTileHit(heights);
          case _TerrariumFail(:final reason):
            return _SingleTileError(DemFetchDecodeError('$key: $reason'));
        }
      case _TileBytesHttp(:final statusCode):
        return _SingleTileError(DemFetchHttpError(statusCode, uri));
      case _TileBytesNet(:final message):
        return _SingleTileError(DemFetchNetworkError(message));
    }
  }

  @override
  Future<WeatherFetchResult> fetchHourlyAtmosphere({
    required double lat,
    required double lng,
    required bool offlineOnly,
  }) async {
    final key =
        '${(lat * 4).round() / 4}_${(lng * 4).round() / 4}';
    final cached = _weatherCache[key];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _weatherTtl) {
      return WeatherFetchHit(cached.profiles);
    }
    if (offlineOnly) {
      return const WeatherFetchOfflineMiss();
    }

    final hourlyVars = <String>[
      'temperature_2m',
      'relative_humidity_2m',
      'surface_pressure',
      for (final p in _pressureLevelsHpa) ...[
        'temperature_${p}hPa',
        'relative_humidity_${p}hPa',
        'geopotential_height_${p}hPa',
      ],
    ];
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(4),
      'longitude': lng.toStringAsFixed(4),
      'hourly': hourlyVars.join(','),
      'forecast_days': '3',
      'timezone': 'UTC',
      'models': 'best_match',
    });

    final String body;
    try {
      body = await httpSend(
        'GET',
        uri,
        timeout: const Duration(seconds: 15),
      );
    } on HttpStatusError catch (e) {
      return WeatherFetchHttpError(e.status);
    } on TimeoutException catch (e) {
      return WeatherFetchNetworkError(e.message ?? 'Open-Meteo timeout');
    } on Exception catch (e) {
      return WeatherFetchNetworkError(e.toString());
    }

    try {
      final root = jsonDecode(body);
      if (root is! Map<String, dynamic>) {
        return const WeatherFetchParseError('Root JSON is not an object');
      }
      final groundElevM = (root['elevation'] as num).toDouble();
      final hourly = root['hourly'] as Map<String, dynamic>;
      final times = (hourly['time'] as List<dynamic>).cast<String>();
      final t2m = hourly['temperature_2m'] as List<dynamic>;
      final rh2m = hourly['relative_humidity_2m'] as List<dynamic>;
      final sp = hourly['surface_pressure'] as List<dynamic>;

      final count = math.min(times.length, 49);
      if (count == 0) {
        return const WeatherFetchParseError('Empty hourly array');
      }

      final profiles = <AtmosphereProfile>[];
      for (var i = 0; i < count; i++) {
        final ts = DateTime.parse('${times[i]}Z').toUtc();
        final sTemp = (t2m[i] as num?)?.toDouble();
        final sRh = (rh2m[i] as num?)?.toDouble();
        final sPres = (sp[i] as num?)?.toDouble();
        if (sTemp == null || sRh == null || sPres == null) {
          return WeatherFetchParseError('Null surface weather at hour $i');
        }
        final upper = <PressureLevelSample>[];
        for (final p in _pressureLevelsHpa) {
          final pTemp =
              ((hourly['temperature_${p}hPa'] as List<dynamic>?))?[i] as num?;
          final pRh =
              ((hourly['relative_humidity_${p}hPa'] as List<dynamic>?))?[i]
                  as num?;
          final pZ =
              ((hourly['geopotential_height_${p}hPa'] as List<dynamic>?))?[i]
                  as num?;
          if (pTemp != null && pRh != null && pZ != null) {
            upper.add(
              PressureLevelSample(
                pressureHpa: p.toDouble(),
                geopotentialHeightM: pZ.toDouble(),
                temperatureC: pTemp.toDouble(),
                relativeHumidityPct: pRh.toDouble().clamp(0.0, 100.0).toDouble(),
              ),
            );
          }
        }
        profiles.add(
          PathLossEngine.computeAtmosphereProfile(
            validTimeUtc: ts,
            groundElevationM: groundElevM,
            surfacePressureHpa: sPres,
            surfaceTempC: sTemp,
            surfaceRhPct: sRh.clamp(0.0, 100.0).toDouble(),
            upperLevels: upper,
          ),
        );
      }

      _weatherCache[key] = _WeatherCacheEntry(
        fetchedAt: DateTime.now(),
        profiles: profiles,
      );
      return WeatherFetchHit(profiles);
    } on FormatException catch (e) {
      return WeatherFetchParseError(e.message);
    } on TypeError catch (e) {
      return WeatherFetchParseError(e.toString());
    } on RangeError catch (e) {
      return WeatherFetchParseError(e.toString());
    }
  }

  Future<_TileBytesOutcome> _fetchTileBytesWithRetry(Uri uri) async {
    _TileBytesOutcome? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final bytes = await httpGetBytes(
          uri,
          timeout: const Duration(seconds: 12),
        );
        return _TileBytesOk(bytes);
      } on HttpStatusError catch (e) {
        return _TileBytesHttp(e.status);
      } on TimeoutException catch (e) {
        lastError = _TileBytesNet(e.message ?? 'DEM fetch timeout');
      } on Exception catch (e) {
        lastError = _TileBytesNet(e.toString());
      }
    }
    return lastError!;
  }

  Future<_TerrariumDecodeResult> _decodeTerrariumPng(Uint8List pngBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(pngBytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      try {
        if (img.width != 256 || img.height != 256) {
          return _TerrariumFail('Unexpected DEM size ${img.width}x${img.height}');
        }
        final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null) {
          return const _TerrariumFail('DEM RGBA readback returned null');
        }
        final rgba = data.buffer.asUint8List();
        final out = Float32List(256 * 256);
        for (var i = 0; i < 256 * 256; i++) {
          final p = i * 4;
          final rawH = (rgba[p] * 256.0 + rgba[p + 1] + rgba[p + 2] / 256.0) -
              32768.0;
          out[i] = rawH < 0.0 ? 0.0 : rawH;
        }
        return _TerrariumOk(out);
      } finally {
        img.dispose();
        codec.dispose();
      }
    } on Exception catch (e) {
      return _TerrariumFail(e.toString());
    }
  }

  static int _chooseDemZoom(GeoBounds bounds) {
    for (var z = 11; z >= 1; z--) {
      final n = 1 << z;
      final xCount = _lngToTileX(bounds.east, n) - _lngToTileX(bounds.west, n) + 1;
      final yCount = _latToTileY(bounds.south, n) - _latToTileY(bounds.north, n) + 1;
      if (xCount * yCount <= 36) return z;
    }
    return 1;
  }

  static double _lngToTileXFloat(double lng, int n) =>
      ((lng + 180.0) / 360.0) * n;

  static int _lngToTileX(double lng, int n) =>
      _lngToTileXFloat(lng, n).floor().clamp(0, n - 1);

  static double _latToTileYFloat(double lat, int n) {
    final rad = lat * math.pi / 180.0;
    return (1.0 - math.log(math.tan(rad) + 1.0 / math.cos(rad)) / math.pi) /
        2.0 *
        n;
  }

  static int _latToTileY(double lat, int n) =>
      _latToTileYFloat(lat, n).floor().clamp(0, n - 1);
}

sealed class _SingleTileOutcome {
  const _SingleTileOutcome();
}

final class _SingleTileHit extends _SingleTileOutcome {
  const _SingleTileHit(this.heights);

  final Float32List heights;
}

final class _SingleTileOfflineMiss extends _SingleTileOutcome {
  const _SingleTileOfflineMiss();
}

final class _SingleTileError extends _SingleTileOutcome {
  const _SingleTileError(this.error);

  final DemFetchResult error;
}

sealed class _TileBytesOutcome {
  const _TileBytesOutcome();
}

final class _TileBytesOk extends _TileBytesOutcome {
  const _TileBytesOk(this.bytes);

  final Uint8List bytes;
}

final class _TileBytesHttp extends _TileBytesOutcome {
  const _TileBytesHttp(this.statusCode);

  final int statusCode;
}

final class _TileBytesNet extends _TileBytesOutcome {
  const _TileBytesNet(this.message);

  final String message;
}

sealed class _TerrariumDecodeResult {
  const _TerrariumDecodeResult();
}

final class _TerrariumOk extends _TerrariumDecodeResult {
  const _TerrariumOk(this.heights);

  final Float32List heights;
}

final class _TerrariumFail extends _TerrariumDecodeResult {
  const _TerrariumFail(this.reason);

  final String reason;
}
