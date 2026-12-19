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

  bool get writable => version == '8.01.49' || version == 'K10V7';
  bool get supportsReboot => version == '8.01.49';
  bool get supportsTx => version == '8.01.49' && !usb;
  bool get supportsUsbChannels => version == '8.01.49' && usb;
}
