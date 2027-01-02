import '../../model/station.dart';

abstract class StationStorageRepository {
  bool get available;

  Future<void> init();

  Future<List<Station>> loadAll();

  void enqueueUpsert(Station station);

  void enqueueDelete(String call);

  void enqueueDeletes(Iterable<String> calls);

  Future<void> replaceAll(List<Station> stations);

  Future<void> flush();

  Future<void> clear();

  Future<void> close();
}
