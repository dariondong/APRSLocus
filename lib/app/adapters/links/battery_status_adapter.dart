import 'package:flutter/foundation.dart';

import '../../../domain/repositories/device_status_repository.dart';

class BatteryStatusAdapter extends ChangeNotifier
    implements DeviceStatusRepository {
  BatteryStatusAdapter(this.getBattery);

  final int Function() getBattery;

  @override
  int get battery => getBattery();
}
