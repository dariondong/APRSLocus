import 'package:aprslocus/domain/repositories/ic705_device_repository.dart';
import 'package:flutter/foundation.dart';

class FakeIc705DeviceRepository extends ChangeNotifier
    implements Ic705DeviceRepository {
  final List<String> calls = <String>[];

  @override
  bool isIcomLanTxMsg = false;

  void publish() => notifyListeners();

  @override
  Future<void> toggleIcomLan(bool on) async {
    calls.add('toggleIcomLan:$on');
    notifyListeners();
  }

  @override
  Future<void> setTxIcomLan({bool forMsg = false}) async {
    calls.add('setTxIcomLan:$forMsg');
    if (forMsg) isIcomLanTxMsg = true;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
