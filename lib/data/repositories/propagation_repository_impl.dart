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

    final tiles = <String, Float32List>{};
    var missingCount = 0;

    for (var ty = yMin; ty <= yMax; ty++) {
      for (var tx = xMin; tx <= xMax; tx++) {
        final key = '$z/$tx/$ty';
        final cached = await _demCache.getDecodedTile(z, tx, ty);
        if (cached != null) {
          tiles[key] = cached;
          continue;
        }
        final diskPng = await _demCache.getRawPng(z, tx, ty);
        if (diskPng != null) {
          final decoded = await _decodeTerrariumPng(diskPng);
          switch (decoded) {
            case _TerrariumOk(:final heights):
              await _demCache.putTile(z, tx, ty, diskPng, heights);
              tiles[key] = heights;
            case _TerrariumFail(:final reason):
              return DemFetchDecodeError('$key: $reason');
          }
          continue;
        }
        if (offlineOnly) {
          missingCount++;
          continue;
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
              return DemFetchDecodeError('Invalid PNG header for $key');
            }
            final decoded = await _decodeTerrariumPng(bytes);
            switch (decoded) {
              case _TerrariumOk(:final heights):
                await _demCache.putTile(z, tx, ty, bytes, heights);
                tiles[key] = heights;
              case _TerrariumFail(:final reason):
                return DemFetchDecodeError('$key: $reason');
            }
          case _TileBytesHttp(:final statusCode):
            return DemFetchHttpError(statusCode, uri);
          case _TileBytesNet(:final message):
            return DemFetchNetworkError(message);
        }
      }
    }

    if (missingCount > 0) {
      return DemFetchOfflineMiss(missingCount);
    }

    const sampleCols = 160;
    const sampleRows = 160;
    final gridElev = Float32List(sampleCols * sampleRows);
    for (var row = 0; row < sampleRows; row++) {
      final lat =
          bounds.north - (row / (sampleRows - 1)) * bounds.latSpan;
      final fyTile = _latToTileYFloat(lat, n);
      final ty = fyTile.floor().clamp(yMin, yMax);
      final py = ((fyTile - ty) * 256.0).floor().clamp(0, 255);
      for (var col = 0; col < sampleCols; col++) {
        final lng =
            bounds.west + (col / (sampleCols - 1)) * bounds.lngSpan;
        final fxTile = _lngToTileXFloat(lng, n);
        final tx = fxTile.floor().clamp(xMin, xMax);
        final px = ((fxTile - tx) * 256.0).floor().clamp(0, 255);
        final tile = tiles['$z/$tx/$ty']!;
        gridElev[row * sampleCols + col] = tile[py * 256 + px];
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
    final span = math.max(bounds.latSpan, bounds.lngSpan);
    if (span <= 0.8) return 10;
    if (span <= 2.2) return 9;
    return 8;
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
