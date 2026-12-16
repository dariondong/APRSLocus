import '../../model/log_entry.dart';

abstract class MessagingEventSink {
  void onChanged();

  void onPersist();

  void onLog(LogLevel level, String source, String message);

  void emitNewMessage(String src, String text, String? groupId);
}
