import '../../model/station.dart';
import '../contracts/station_dao.dart';

class NoopStationDao implements StationDao {
  @override
  bool get available => false;

  @override
  Future<void> init() async {}

  @override
  Future<List<Station>> loadAll() async => const [];

  @override
  void enqueueUpsert(Station station) {}

  @override
  void enqueueDelete(String call) {}

  @override
  void enqueueDeletes(Iterable<String> calls) {}

  @override
  Future<void> replaceAll(List<Station> stations) async {}

  @override
  Future<void> flush() async {}

  @override
  Future<void> clear() async {}

  @override
  Future<void> close() async {}
}

StationDao createStationDao() => NoopStationDao();
