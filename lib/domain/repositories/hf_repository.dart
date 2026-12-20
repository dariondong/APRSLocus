import 'package:flutter/foundation.dart';

import '../../model/hf_state.dart';

abstract class HfRepository {
  HfNow? get now;

  ValueListenable<int> get version;

  Future<void> load({bool force = false});
}
