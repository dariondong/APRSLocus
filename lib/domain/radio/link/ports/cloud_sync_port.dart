abstract interface class CloudSyncPort {
  bool get cloudSyncOn;

  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]);
}
