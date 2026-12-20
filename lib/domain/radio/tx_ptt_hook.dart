abstract interface class TxPttHook {
  Future<bool> beforeTx();
  Future<void> afterTx();
}
