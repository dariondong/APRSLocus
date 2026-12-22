import '../../model/device/k10_aprs_config.dart';
import '../radio/k10/k10_aprs_tx.dart';
import '../radio/k10/k10_aprs_types.dart';
import 'k10_work_mode.dart';

enum K10BeaconSource {
  gps('0'),
  fixed('1'),
  phone('2');

  const K10BeaconSource(this.value);
  final String value;

  static K10BeaconSource? fromConfig(K10AprsConfig? config) => values
      .where((source) => source.value == config?.value(K10AprsField.source))
      .firstOrNull;
}

class K10SetupRequest {
  const K10SetupRequest(
    this.mode, {
    this.source = K10BeaconSource.gps,
    this.interval = '300',
    this.automatic = false,
    this.withIgate = false,
    this.call = '',
    this.ssid = '',
    this.latitude = '',
    this.longitude = '',
    this.altitude = '',
  });

  final K10WorkMode mode;
  final K10BeaconSource source;
  final String interval;
  final bool automatic;
  final bool withIgate;
  final String call;
  final String ssid;
  final String latitude;
  final String longitude;
  final String altitude;

  bool get readsRadio =>
      mode.appTransmits ||
      mode == K10WorkMode.radio ||
      mode == K10WorkMode.receiveGate;
  bool get needsPosition =>
      mode == K10WorkMode.appBeacon ||
      (mode == K10WorkMode.allFeatures && automatic) ||
      (mode == K10WorkMode.radio && source == K10BeaconSource.phone);
  bool get usesIgate => mode.isGate || (mode == K10WorkMode.allFeatures && withIgate);
  bool get twoWayIgate =>
      mode == K10WorkMode.twoWayGate || (mode == K10WorkMode.allFeatures && withIgate);

  K10SetupRadioChanges radioChanges(K10AprsConfig before) {
    final edits = <K10AprsField, String>{
      if (call.trim().isNotEmpty) K10AprsField.localCall: call,
      if (ssid.trim().isNotEmpty) K10AprsField.localSsid: ssid,
      if (mode.appTransmits) K10AprsField.interval: '0',
      if (mode.appTransmits && !K10AprsTx.validPreamble(before))
        K10AprsField.preamble: '300',
      if (mode.repliesToMessages) K10AprsField.autoReply: '0',
      if (mode == K10WorkMode.radio) ...{
        K10AprsField.source: source.value,
        K10AprsField.interval: interval,
        if (source == K10BeaconSource.fixed) ...{
          K10AprsField.latitude: latitude,
          K10AprsField.longitude: longitude,
          K10AprsField.altitude: altitude,
        },
      },
    };
    if (mode == K10WorkMode.radio &&
        (int.tryParse(interval.trim()) ?? 0) <= 0) {
      throw const K10AprsInputError(K10AprsField.interval);
    }
    final after = before.edit(edits);
    return K10SetupRadioChanges(
      after,
      Map.unmodifiable({
        for (final field in edits.keys)
          if (before.value(field) != after.value(field))
            field: after.value(field),
      }),
    );
  }
}

class K10SetupRadioChanges {
  const K10SetupRadioChanges(this.config, this.values);
  final K10AprsConfig config;
  final Map<K10AprsField, String> values;
}

enum K10SetupProblem {
  link,
  wrongTransport,
  busy,
  blocked,
  network,
  stale,
  firmware,
  position,
  duplicateBeacon,
  invalidValue,
  radioCall,
  header,
  consent,
  reconnect,
  restart,
  verify,
  cancelled,
  communication,
}

class K10SetupError implements Exception {
  const K10SetupError(this.problem, {this.field});
  final K10SetupProblem problem;
  final K10AprsField? field;
}

enum K10SetupStep {
  saving,
  restarting,
  reconnecting,
  verifying,
  syncingPosition,
  applying,
}

class K10SetupPlan {
  const K10SetupPlan({
    required this.request,
    required this.device,
    required this.connection,
    required this.appSettings,
    required this.otherRfSource,
    required this.replacesK10Roles,
    required this.snapshot,
    required this.changes,
    required this.requiresRestart,
  });

  final K10SetupRequest request;
  final Object device;
  final int connection;
  final Object appSettings;
  final String? otherRfSource;
  final bool replacesK10Roles;
  final K10AprsSnapshot? snapshot;
  final Map<K10AprsField, String> changes;
  final bool requiresRestart;
}
