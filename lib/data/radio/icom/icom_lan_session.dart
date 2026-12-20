
library;

import 'dart:io';
import 'dart:typed_data';

export 'icom_lan_rx_session.dart';
export '../../../domain/radio/icom/icom_lan_rx_session_types.dart';
export '../../../domain/radio/icom/icom_lan_settings.dart';

import 'icom_lan_rx_session.dart';

class IcomLanDatagram {
  const IcomLanDatagram(this.data, this.address, this.port);

  final Uint8List data;
  final InternetAddress address;
  final int port;
}

abstract class IcomLanDatagramSocket {
  int get localPort;
  void Function(IcomLanDatagram datagram)? onDatagram;
  void Function(Object error)? onError;

  void send(Uint8List data, InternetAddress to, int port);
  void close();
}

typedef IcomLanSocketFactory = Future<IcomLanDatagramSocket> Function(
    int localPort);

typedef IcomLanSession = IcomLanRxSession;
