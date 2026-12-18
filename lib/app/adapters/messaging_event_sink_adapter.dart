import '../../domain/services/messaging_event_sink.dart';
import '../../model/log_entry.dart';
import 'app_callbacks.dart';

class MessagingEventSinkAdapter implements MessagingEventSink {
  MessagingEventSinkAdapter({
    required this.callbacks,
    required this.newMessage,
  });

  final AppCallbacks callbacks;
  final void Function(String src, String text, String? groupId) newMessage;

  @override
  void onChanged() => callbacks.notify();

  @override
  void onPersist() => callbacks.persist();

  @override
  void onLog(LogLevel level, String source, String message) =>
      callbacks.log(level, source, message);

  @override
  void emitNewMessage(String src, String text, String? groupId) =>
      newMessage(src, text, groupId);
}
