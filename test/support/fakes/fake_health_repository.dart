import 'package:aprslocus/data/network/garmin_track_service.dart';
import 'package:aprslocus/data/platform/ble_hr_service.dart';
import 'package:aprslocus/domain/repositories/health_repository.dart';
import 'package:flutter/foundation.dart';

class FakeHealthRepository extends ChangeNotifier implements HealthRepository {
  final List<String> calls = <String>[];
  bool garminResult = true;

  @override
  final BleHrService bleHr = BleHrService.instance;

  @override
  final GarminTrackService garmin = GarminTrackService.instance;

  @override
  bool garminOn = false;

  @override
  String garminUrl = '';

  @override
  void Function(String url)? onGarminShared;

  @override
  void Function()? onGarminShareNoLink;

  ({String? url, bool noLink})? pendingShareNotice;

  @override
  ({String? url, bool noLink})? consumeShareNotice() {
    final r = pendingShareNotice;
    pendingShareNotice = null;
    return r;
  }

  @override
  int? myHr;

  void publish() => notifyListeners();

  @override
  Future<bool> setGarminOn(bool v) async {
    calls.add('setGarminOn:$v');
    garminOn = garminResult && v;
    notifyListeners();
    return garminResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
