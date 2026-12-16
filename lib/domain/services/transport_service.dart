import '../../model/packet.dart';

abstract class TransportService {
  String get dataSourceMsg;

  String get txPathMsg;

  bool get msgLinkUp;

  bool get usingRfMsg;

  int get k10MessageByteLimit;

  int get tncMaxMsgLen;

  String? sendRawMsg(String raw, {void Function(bool)? onK10Result});

  void markTx();

  void bumpPacketsTx();

  void pushPacket(Packet packet);

  void bumpAchievement(String key);
}
