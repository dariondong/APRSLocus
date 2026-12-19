abstract interface class SourceReconcilePort {
  Future<void> reconcileSources();

  void refreshConnected();

  void disarmK10({bool restoreRoutes});

  void resetK10BeaconState();

  void resetK10WorkMode();
}
