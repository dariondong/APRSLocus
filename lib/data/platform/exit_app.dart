import 'exit_app_io.dart' if (dart.library.html) 'exit_app_web.dart' as impl;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show MethodChannel, SystemNavigator;

const _exitChannel = MethodChannel('com.aprslocus/exit');

bool get canShowExitButton {
  if (kIsWeb) return false;
  final t = defaultTargetPlatform;
  return t == TargetPlatform.android ||
      t == TargetPlatform.windows ||
      t == TargetPlatform.linux ||
      t == TargetPlatform.macOS;
}

Future<void> exitApplication() async {
  if (kIsWeb) return;
  final t = defaultTargetPlatform;
  if (t == TargetPlatform.android) {
    try {
      await _exitChannel.invokeMethod<void>('exitApp');
      return;
    } catch (_) {
    }
    await SystemNavigator.pop();
    return;
  }
  if (t == TargetPlatform.iOS) {
    await SystemNavigator.pop();
    return;
  }
  await impl.exitProcess();
}
