import 'package:flutter/foundation.dart';

import '../../model/propagation_overlay_settings.dart';
import '../radio/path_loss_grid.dart';

sealed class DemFetchResult {
  const DemFetchResult();
}

final class DemFetchHit extends DemFetchResult {
  const DemFetchHit(this.grid);

  final DemElevationGrid grid;
}

final class DemFetchOfflineMiss extends DemFetchResult {
  const DemFetchOfflineMiss(this.tileCount);

  final int tileCount;
}

final class DemFetchHttpError extends DemFetchResult {
  const DemFetchHttpError(this.statusCode, this.uri);

  final int statusCode;
  final Uri uri;
}

final class DemFetchNetworkError extends DemFetchResult {
  const DemFetchNetworkError(this.message);

  final String message;
}

final class DemFetchDecodeError extends DemFetchResult {
  const DemFetchDecodeError(this.message);

  final String message;
}

sealed class WeatherFetchResult {
  const WeatherFetchResult();
}

final class WeatherFetchHit extends WeatherFetchResult {
  const WeatherFetchHit(this.hourlyProfiles);

  final List<AtmosphereProfile> hourlyProfiles;
}

final class WeatherFetchOfflineMiss extends WeatherFetchResult {
  const WeatherFetchOfflineMiss();
}

final class WeatherFetchHttpError extends WeatherFetchResult {
  const WeatherFetchHttpError(this.statusCode);

  final int statusCode;
}

final class WeatherFetchNetworkError extends WeatherFetchResult {
  const WeatherFetchNetworkError(this.message);

  final String message;
}

final class WeatherFetchParseError extends WeatherFetchResult {
  const WeatherFetchParseError(this.message);

  final String message;
}

abstract class PropagationRepository implements Listenable {
  PropagationOverlayConfig get config;

  void updateConfig(PropagationOverlayConfig next);

  Future<DemFetchResult> fetchDemGrid({
    required GeoBounds bounds,
    required bool offlineOnly,
  });

  Future<WeatherFetchResult> fetchHourlyAtmosphere({
    required double lat,
    required double lng,
    required bool offlineOnly,
  });
}
