import 'package:aprslocus/domain/repositories/tnc_device_repository.dart';
import 'package:flutter/foundation.dart';

class FakeTncDeviceRepository extends ChangeNotifier
    implements TncDeviceRepository {
  @override
  String txPath = 'APALOC,TCPIP*';

  void setTxPath(String value) {
    txPath = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
