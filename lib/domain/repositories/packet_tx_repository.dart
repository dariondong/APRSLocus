import 'package:flutter/foundation.dart';

abstract class PacketTxRepository implements Listenable {
  int get rfMaxFrame;
  String? sendPacket(String raw);
  String injectRawPacket(String raw);
  void clearPackets();
}
