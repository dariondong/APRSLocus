import '../../model/station.dart';

abstract class StationDirectory {
  List<Station> get stations;

  void bumpStationsVersion();

  void saveStations();
}
