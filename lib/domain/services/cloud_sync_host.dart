import '../../model/aprs_message.dart';

abstract class CloudSyncHost {
  bool get cloudSyncOn;
  String get server;
  int get httpPort;
  String get myBaseCall;
  String get myFullCall;
  List<AprsMsg> get messages;
  Future<void> saveMessages();
  void onPersist();
  void onNotify();
}
