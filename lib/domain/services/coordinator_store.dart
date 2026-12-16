import '../../data/contracts/key_value_store.dart';

abstract class CoordinatorStore {
  Future<KeyValueStore?> openStore();
}
