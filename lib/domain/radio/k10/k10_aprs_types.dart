import '../../../model/device/k10_aprs_config.dart';

enum K10AprsFailure implements Exception {
  disconnected,
  busy,
  timeout,
  transport,
  unsupported,
  protected,
  empty,
  emptyChannel,
  conflict,
  uncertain,
  txRejected,
  txUncertain,
  txCancelled,
  txInvalid,
}

enum K10TxPriority {
  ack,
  manual,
  message,
  digipeat,
  gateMessage,
  beacon,
  gatePosition,
}

final _k10FirmwareVersion = RegExp(r'^\s*[vV]?8\.(01|02)\.(\d+)');

bool k10FirmwareSupported(String version) {
  final match = _k10FirmwareVersion.firstMatch(version);
  if (match == null) return false;
  final patch = int.tryParse(match[2]!);
  return patch != null && (match[1] == '02' || patch >= 49);
}

bool k10SupportsAprsTxChannelAB(String version) {
  final match = _k10FirmwareVersion.firstMatch(version);
  if (match == null) return false;
  final patch = int.tryParse(match[2]!);
  return patch != null && patch >= (match[1] == '01' ? 53 : 18);
}

class K10AprsSnapshot {
  const K10AprsSnapshot({
    required String peer,
    required int generation,
    required this.version,
    required this.config,
    required this.usb,
  }) : _peer = peer,
       _generation = generation;

  final String _peer;
  final int _generation;
  final String version;
  final K10AprsConfig config;
  final bool usb;

  bool matchesSession(String? peer, int generation) =>
      _peer == peer && _generation == generation;

  bool get writable => k10FirmwareSupported(version);
  bool get supportsReboot => writable;
  bool get supportsTx => writable && !usb;
  bool get supportsUsbChannels => writable && usb;
  bool get supportsAprsTxChannelAB => k10SupportsAprsTxChannelAB(version);
}
