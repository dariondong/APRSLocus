import 'dart:typed_data';

import '../../../domain/radio/tnc/tnc_base.dart';

class TncStub implements TncTransport {
  List<int> Function()? _noop;

  @override
  bool get connected => false;

  @override
  Future<bool> get supported async => false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  @override
  Future<List<TncDevice>> listDevices() async => const [];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async => 'unsupported';

  @override
  Future<void> disconnect() async {}

  @override
  void send(Uint8List bytes) {
    _noop?.call();
  }
}

TncTransport createTncTransport() => TncStub();

TncTransport createPkwdwplTransport() => TncStub();

TncTransport createBoxTransport() => TncStub();

TncTransport createK10Transport() => TncStub();

Future<void> holdK10TransportForReconnect(
  TncTransport transport,
  bool hold,
) async {}

Future<List<TncDevice>> listK10Devices(TncTransport transport, {bool usbOnly = false}) =>
    transport.listDevices();

TncTransport createGpsTransport() => TncStub();
