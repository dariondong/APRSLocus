import '../../interface/dao/packet_dao.dart';
import '../../model/packet.dart';

class NoopPacketDao implements PacketDao {
  @override
  bool get available => false;

  @override
  Future<void> init() async {}

  @override
  Future<void> insert(Packet packet) async {}

  @override
  Future<List<Packet>> recent({int limit = 300}) async => const [];

  @override
  Future<List<Packet>> between(DateTime from, DateTime to,
          {int limit = 5000}) async =>
      const [];

  @override
  Future<int> count() async => 0;

  @override
  Future<void> clear() async {}

  @override
  Future<void> prune({int keepDays = 30, int maxRows = 50000}) async {}

  @override
  Future<void> close() async {}
}

PacketDao createPacketDao() => NoopPacketDao();
