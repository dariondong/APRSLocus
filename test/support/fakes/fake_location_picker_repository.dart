import 'package:aprslocus/domain/repositories/location_picker_repository.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter/foundation.dart';

class FakeLocationPickerRepository extends ChangeNotifier
    implements LocationPickerRepository {
  void publish() => notifyListeners();

  @override
  String mapType = 'gaode';

  @override
  String coordDatum = 'wgs84';

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool tileCacheOn = true;

  @override
  bool offlineOnly = false;

  @override
  List<Station> stations = const [];

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;
}
