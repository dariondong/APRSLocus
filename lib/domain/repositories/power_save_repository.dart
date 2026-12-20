import 'package:flutter/foundation.dart';

abstract class PowerSaveRepository implements Listenable {
  bool get powerSave;
  bool get powerSaveNotice;
  void setPowerSaveNotice(bool v);
  void setPowerSave(bool v);
}
