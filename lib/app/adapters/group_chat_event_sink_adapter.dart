import 'dart:async';

import '../../domain/services/group_chat_event_sink.dart';
import '../../model/log_entry.dart';
import 'app_callbacks.dart';

class GroupChatEventSinkAdapter implements GroupChatEventSink {
  GroupChatEventSinkAdapter({
    required this.callbacks,
    required this.groupsChanged,
    required this.showNotification,
    required this.inviteReceived,
    required this.groupEvent,
  });

  final AppCallbacks callbacks;
  final void Function() groupsChanged;
  final Future<void> Function(String title, String body) showNotification;
  final void Function(String from, String groupCall, String groupName)
  inviteReceived;
  final void Function(String groupCall, String event) groupEvent;

  @override
  void onChanged() => callbacks.notify();

  @override
  void onLog(LogLevel level, String source, String message) =>
      callbacks.log(level, source, message);

  @override
  void onGroupsChanged() => groupsChanged();

  @override
  void showGroupNotification(String title, String body) {
    unawaited(showNotification(title, body));
  }

  @override
  void onInviteReceived(String from, String groupCall, String groupName) =>
      inviteReceived(from, groupCall, groupName);

  @override
  void onGroupEvent(String groupCall, String event) =>
      groupEvent(groupCall, event);
}
