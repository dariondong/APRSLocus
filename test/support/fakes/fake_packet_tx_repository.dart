import 'package:aprslocus/domain/repositories/packet_tx_repository.dart';
import 'package:flutter/foundation.dart';

class FakePacketTxRepository extends ChangeNotifier
    implements PacketTxRepository {
  final List<String> sent = [];
  final List<String> injected = [];
  int clearCalls = 0;

  @override
  int rfMaxFrame = 67;

  String? sendResult;
  String injectResult = '';

  @override
  String? sendPacket(String raw) {
    sent.add(raw);
    notifyListeners();
    return sendResult;
  }

  @override
  String injectRawPacket(String raw) {
    injected.add(raw);
    return injectResult;
  }

  @override
  void clearPackets() {
    clearCalls++;
    notifyListeners();
  }

  void setRfMaxFrame(int value) {
    rfMaxFrame = value;
    notifyListeners();
  }
}
