import 'package:aprslocus/domain/repositories/k10_usage_repository.dart';
import 'package:flutter/foundation.dart';

class FakeK10UsageRepository extends ChangeNotifier
    implements K10UsageRepository {
  @override
  bool msgLinkUp = false;

  @override
  String dataSourceMsg = 'aprsis';

  void publish() => notifyListeners();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
