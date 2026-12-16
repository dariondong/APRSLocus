import '../../model/log_entry.dart';

abstract class GroupChatEventSink {
  void onChanged();

  void onLog(LogLevel level, String source, String message);

  void onGroupsChanged();

  void showGroupNotification(String title, String body);

  void onInviteReceived(String from, String groupCall, String groupName);

  void onGroupEvent(String groupCall, String event);
}
