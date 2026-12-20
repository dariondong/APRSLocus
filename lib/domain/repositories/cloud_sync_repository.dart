import 'package:flutter/foundation.dart' show Listenable;

abstract class CloudSyncRepository implements Listenable {
  static const List<int> syncAutoChoices = [5, 15, 60];

  int get syncAutoMinutes;
  String get syncMode;
  String get syncAccount;
  String get syncToken;
  String get syncDeviceId;
  String get syncCall;
  bool get syncMessagesOn;
  bool get syncTracksOn;
  int get syncMsgAt;
  int get syncPullAt;
  int get syncTrackAt;
  String get syncBase;
  bool get syncReady;

  void setSyncMode(String v);
  void setSyncAutoMinutes(int v);
  void setSyncMessagesOn(bool v);
  void setSyncTracksOn(bool v);
  void setSyncAccount(String v);
  void setSyncPassword(String v);

  Future<String> syncLogin();
  Future<void> syncLogout();
  Future<Map<String, dynamic>> syncState();
  Future<String> syncNow();
  Future<String> syncUploadBackup(String text, String label);
  Future<List<Map<String, dynamic>>> syncListBackups();
  Future<String> syncDownloadBackup(String id);
  Future<void> syncDropDevice(String id);
  Future<String> syncClearCloud();
}
