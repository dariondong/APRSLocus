import 'package:flutter/foundation.dart';

abstract class DeviceStatusRepository implements Listenable {
  int get battery;
}
