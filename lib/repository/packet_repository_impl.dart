import '../interface/dao/packet_dao.dart';
import '../interface/repository/packet_repository.dart';
import '../model/packet.dart';

class PacketRepositoryImpl implements PacketRepository {
  PacketRepositoryImpl(this._dao);

  final PacketDao _dao;

  @override
  bool get available => _dao.available;

  @override
  Future<void> init() => _dao.init();

  @override
  Future<void> insert(Packet packet) => _dao.insert(packet);

  @override
  Future<List<Packet>> recent({int limit = 300}) => _dao.recent(limit: limit);

  @override
  Future<List<Packet>> between(DateTime from, DateTime to,
          {int limit = 5000}) =>
      _dao.between(from, to, limit: limit);

  @override
  Future<int> count() => _dao.count();

  @override
  Future<void> clear() => _dao.clear();

  @override
  Future<void> prune({int keepDays = 30, int maxRows = 50000}) =>
      _dao.prune(keepDays: keepDays, maxRows: maxRows);

  @override
  Future<void> close() => _dao.close();
}
