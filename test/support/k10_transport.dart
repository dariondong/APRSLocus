import 'dart:typed_data';


import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/radio/afsk_codec.dart';

class K10TestTransport implements TncTransport {
  void Function(Uint8List bytes)? onSend;
  @override
  bool connected = false;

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
  Future<bool> get supported async => true;

  @override
  Future<List<TncDevice>> listDevices() async => const [
    TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'K10 PRO', kind: 'ble'),
  ];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async {
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async {
    connected = false;
  }

  @override
  void send(Uint8List bytes) => onSend?.call(bytes);
}

Uint8List wrapK10TestFrame(List<int> payload) {
  final crc = Hdlc.crc16X25(payload) ^ 0xFFFF;
  return Uint8List.fromList(<int>[
    0xAB,
    0xCD,
    payload.length & 0xFF,
    (payload.length >> 8) & 0xFF,
    ...payload,
    crc & 0xFF,
    (crc >> 8) & 0xFF,
    0xDC,
    0xBA,
  ]);
}

const k10TestRadio = TncDevice(
  id: 'AA:BB:CC:DD:EE:FF',
  name: 'K10 PRO',
  kind: 'ble',
);
