import '../../domain/contracts/key_value_store.dart';
import '../../domain/services/coordinator_store.dart';

class CoordinatorStoreAdapter implements CoordinatorStore {
  const CoordinatorStoreAdapter(this._openStore);

  final Future<KeyValueStore?> Function() _openStore;

  @override
  Future<KeyValueStore?> openStore() => _openStore();
}
