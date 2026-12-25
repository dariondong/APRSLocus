import '../contracts/key_value_store.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/station.dart';

abstract class StationEventSink {
  void onChanged();

  void onPersist();

  void onLog(LogLevel level, String source, String message);

  void onNotifyRx();

  void noteSubscriptions(Packet packet);

  void bumpAchievement(String key, {int by = 1});

  void onStationAchievement(int count);

  void onRefreshFilter();

  void trimMyTrack(int max);

  void saveIgnoredStations(List<String> stations);

  Future<KeyValueStore?> openStore();

  Future<List<Station>> decodeStations(String json);

  Future<String> encodeStations(List<Map<String, Object?>> rows);

  bool get isDisposed;

  void onHeardObserved(String line, String call, String? source);

  Set<String> activeHeard();
}
