import '../contracts/station_dao.dart';
import 'noop_station_dao.dart'
    if (dart.library.io) 'sqlite_station_dao.dart' as impl;

StationDao createStationDao() => impl.createStationDao();
