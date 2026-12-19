import '../../../../model/packet.dart';

abstract interface class PacketJournalPort {
  void pushPacket(Packet packet);

  void bumpPacketsTx();

  void clearPackets();
}
