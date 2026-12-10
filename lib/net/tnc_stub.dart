import 'dart:typed_data';

import 'tnc_base.dart';

/// 占位实现（Web 等无匹配平台）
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

/// PKWDWPL 链路在无匹配平台上同样只返回「不支持」
TncTransport createPkwdwplTransport() => TncStub();

/// 盒子链路在无匹配平台上同样只返回「不支持」
TncTransport createBoxTransport() => TncStub();

/// K10 BLE（只读 APRS）在 Web / 无 dart:io 平台不可用。
TncTransport createK10Transport() => TncStub();

Future<List<TncDevice>> listK10Devices(TncTransport transport, {bool usbOnly = false}) =>
    transport.listDevices();

/// 外接 GPS 链路在无匹配平台上同样只返回「不支持」
TncTransport createGpsTransport() => TncStub();
