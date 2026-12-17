import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:flutter/foundation.dart';

class FakeK10TxRepository extends ChangeNotifier implements K10TxRepository {
  @override
  bool usingRf = false;

  void setUsingRf(bool value) {
    usingRf = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
