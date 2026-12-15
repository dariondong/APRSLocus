Future<void> traySync({
  required String show,
  required String hide,
  required String quit,
  required bool closeToTray,
  required Future<void> Function() onQuit,
}) async {}

Future<void> trayTeardown() async {}
