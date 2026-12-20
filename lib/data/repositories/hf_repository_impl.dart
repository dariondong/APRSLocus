import 'package:flutter/foundation.dart';

import '../../domain/repositories/hf_repository.dart';
import '../../model/hf_state.dart';
import '../network/hf_service.dart';

class HfRepositoryImpl implements HfRepository {
  HfRepositoryImpl({HfCenter? center}) : _center = center ?? HfCenter.instance;

  final HfCenter _center;

  @override
  HfNow? get now => _center.now;

  @override
  ValueListenable<int> get version => _center.version;

  @override
  Future<void> load({bool force = false}) => _center.load(force: force);
}
