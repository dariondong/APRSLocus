import 'package:flutter/foundation.dart';

abstract class TickerRepository {
  ValueListenable<int> get tick;
}

class ValueTickerRepository implements TickerRepository {
  const ValueTickerRepository(this.tick);

  @override
  final ValueListenable<int> tick;
}
