import '../../model/track_log.dart';

abstract class TrackLogDao {
  bool get available;

  Future<void> init();

  void enqueuePoint(String day, TrackLogPoint point);

  Future<void> replaceDay(String day, List<TrackLogPoint> points);

  Future<DayTrack?> loadDay(String day);

  Future<List<DayTrack>> loadAll();

  Future<Set<String>> dayKeys();

  Future<void> deleteDay(String day);

  Future<void> flush();

  Future<void> clear();

  Future<void> close();
}
