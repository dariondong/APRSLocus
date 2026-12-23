import '../../model/track_log.dart';
import '../contracts/track_log_dao.dart';

class NoopTrackLogDao implements TrackLogDao {
  @override
  bool get available => false;

  @override
  Future<void> init() async {}

  @override
  void enqueuePoint(String day, TrackLogPoint point) {}

  @override
  Future<void> replaceDay(String day, List<TrackLogPoint> points) async {}

  @override
  Future<DayTrack?> loadDay(String day) async => null;

  @override
  Future<List<DayTrack>> loadAll() async => const [];

  @override
  Future<Set<String>> dayKeys() async => const {};

  @override
  Future<void> deleteDay(String day) async {}

  @override
  Future<void> flush() async {}

  @override
  Future<void> clear() async {}

  @override
  Future<void> close() async {}
}

TrackLogDao createTrackLogDao({String? path}) => NoopTrackLogDao();
