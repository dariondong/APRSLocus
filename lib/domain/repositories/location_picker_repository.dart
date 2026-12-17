import 'package:flutter/foundation.dart';
import '../../model/station.dart';
import '../../utils/coord_format.dart';

abstract class LocationPickerRepository implements Listenable {
  String get mapType;
  String get coordDatum;
  CoordFormat get coordFmt;
  bool get tileCacheOn;
  bool get offlineOnly;
  List<Station> get stations;
  bool get myHasFix;
  double? get myLat;
  double? get myLng;
}
