import 'models.dart';
import 'packet_store_base.dart';

/// Web / 无文件系统平台：不落盘，调用方会退回纯内存。
class NoopPacketStore implements PacketStore {
  @override
  bool get available => false;

  @override
  Future<void> init() async {}

  @override
  Future<void> insert(Packet packet) async {}

  @override
  Future<List<Packet>> recent({int limit = 300}) async => const [];

  @override
  Future<List<Packet>> between(DateTime from, DateTime to, {int limit = 5000}) async =>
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

PacketStore createPacketStore() => NoopPacketStore();
