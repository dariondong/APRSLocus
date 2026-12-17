import 'package:aprslocus/domain/repositories/device_status_repository.dart';
import 'package:flutter/foundation.dart';

class FakeDeviceStatusRepository extends ChangeNotifier
    implements DeviceStatusRepository {
  @override
  int battery = -1;

  void publish() => notifyListeners();
}
