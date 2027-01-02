import '../../domain/contracts/station_storage_repository.dart';
import '../../model/station.dart';
import '../contracts/station_dao.dart';

class StationStorageRepositoryImpl implements StationStorageRepository {
  StationStorageRepositoryImpl(this._dao);

  final StationDao _dao;

  @override
  bool get available => _dao.available;

  @override
  Future<void> init() => _dao.init();

  @override
  Future<List<Station>> loadAll() => _dao.loadAll();

  @override
  void enqueueUpsert(Station station) => _dao.enqueueUpsert(station);

  @override
  void enqueueDelete(String call) => _dao.enqueueDelete(call);

  @override
  void enqueueDeletes(Iterable<String> calls) => _dao.enqueueDeletes(calls);

  @override
  Future<void> replaceAll(List<Station> stations) => _dao.replaceAll(stations);

  @override
  Future<void> flush() => _dao.flush();

  @override
  Future<void> clear() => _dao.clear();

  @override
  Future<void> close() => _dao.close();
}
