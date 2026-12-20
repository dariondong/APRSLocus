import '../../domain/services/station_directory.dart';
import '../../model/station.dart';

class StationDirectoryAdapter implements StationDirectory {
  StationDirectoryAdapter({
    required this.stationList,
    required this.onBumpStationsVersion,
    required this.onSaveStations,
  });

  final List<Station> Function() stationList;
  final void Function() onBumpStationsVersion;
  final void Function() onSaveStations;

  @override
  List<Station> get stations => stationList();

  @override
  void bumpStationsVersion() => onBumpStationsVersion();

  @override
  void saveStations() => onSaveStations();
}
