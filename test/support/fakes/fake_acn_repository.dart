import 'package:aprslocus/domain/repositories/acn_repository.dart';
import 'package:flutter/foundation.dart';

class FakeAcnRepository extends ChangeNotifier implements AcnRepository {
  final List<String> calls = <String>[];

  @override
  bool acnOn = false;

  @override
  bool acnConnected = false;

  @override
  int acnRx = 0;

  @override
  String acnServer = '';

  @override
  int acnPort = 0;

  void publish() => notifyListeners();

  @override
  void setAcnOn(bool v) {
    calls.add('setAcnOn:$v');
    acnOn = v;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
