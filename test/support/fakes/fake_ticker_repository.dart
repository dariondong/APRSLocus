import 'package:aprslocus/domain/repositories/ticker_repository.dart';
import 'package:flutter/foundation.dart';

class FakeTickerRepository extends ChangeNotifier implements TickerRepository {
  @override
  final ValueNotifier<int> tick = ValueNotifier<int>(0);

  @override
  void dispose() {
    tick.dispose();
    super.dispose();
  }
}
