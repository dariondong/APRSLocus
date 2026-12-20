import '../../domain/services/cloud_sync_host.dart';
import '../../model/aprs_message.dart';
import 'app_callbacks.dart';

class CloudSyncHostAdapter implements CloudSyncHost {
  CloudSyncHostAdapter({
    required this.callbacks,
    required this.cloudSyncEnabled,
    required this.serverAddress,
    required this.port,
    required this.baseCall,
    required this.fullCall,
    required this.currentMessages,
    required this.saveMessagesNow,
  });

  final AppCallbacks callbacks;
  final bool Function() cloudSyncEnabled;
  final String Function() serverAddress;
  final int Function() port;
  final String Function() baseCall;
  final String Function() fullCall;
  final List<AprsMsg> Function() currentMessages;
  final Future<void> Function() saveMessagesNow;

  @override
  bool get cloudSyncOn => cloudSyncEnabled();

  @override
  String get server => serverAddress();

  @override
  int get httpPort => port();

  @override
  String get myBaseCall => baseCall();

  @override
  String get myFullCall => fullCall();

  @override
  List<AprsMsg> get messages => currentMessages();

  @override
  Future<void> saveMessages() => saveMessagesNow();

  @override
  void onPersist() => callbacks.persist();

  @override
  void onNotify() => callbacks.notify();
}
