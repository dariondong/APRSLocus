import '../../model/log_entry.dart';

class AppCallbacks {
  const AppCallbacks({
    required this.notify,
    required this.notifyRx,
    required this.persist,
    required this.log,
  });

  final void Function() notify;
  final void Function() notifyRx;
  final void Function() persist;
  final void Function(LogLevel level, String source, String message) log;
}
