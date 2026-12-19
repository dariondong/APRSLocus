import '../../model/packet.dart';

abstract class PacketRepository {
  bool get available;

  Future<void> init();

  Future<void> insert(Packet packet);

  Future<List<Packet>> recent({int limit = 300});

  Future<List<Packet>> between(DateTime from, DateTime to, {int limit = 5000});

  Future<int> count();

  Future<void> clear();

  Future<void> prune({int keepDays = 30, int maxRows = 50000});

  Future<void> close();
}
