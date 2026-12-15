import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'exit_app.dart' show exitApplication;


const String _iconWindows = 'assets/tray_icon.ico';
const String _iconOther = 'assets/tray_icon.png';

final _Tray _instance = _Tray();

bool get _onWindows => defaultTargetPlatform == TargetPlatform.windows;
bool get _onMacOS => defaultTargetPlatform == TargetPlatform.macOS;

class _Tray with TrayListener, WindowListener {
  bool _windowOk = false;

  bool _trayOk = false;

  bool _winListener = false;
  bool _trayListener = false;

  DateTime _retryAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool _prevent = false;

  bool _closeToTray = true;

  bool _quitting = false;

  String _menuSig = '';

  Future<void> Function()? _onQuit;

  Future<void> sync({
    required String show,
    required String hide,
    required String quit,
    required bool closeToTray,
    required Future<void> Function() onQuit,
  }) async {
    _onQuit = onQuit;
    _closeToTray = closeToTray;

    final now = DateTime.now();
    final due = !now.isBefore(_retryAt);

    if (!_windowOk && due) {
      try {
        await windowManager.ensureInitialized();
        if (!_winListener) {
          windowManager.addListener(this);
          _winListener = true;
        }
        _windowOk = true;
      } catch (_) {
        _windowOk = false;
      }
    }

    if (!_trayOk && due) await _createTray();

    if (!_trayOk || !_windowOk) {
      _retryAt = now.add(const Duration(seconds: 3));
    }

    await _rebuildMenu(show: show, hide: hide, quit: quit);
    await _applyPrevent();
  }

  Future<void> _createTray() async {
    try {
      if (!_trayListener) {
        trayManager.addListener(this);
        _trayListener = true;
      }
      await trayManager.setIcon(
        defaultTargetPlatform == TargetPlatform.windows
            ? _iconWindows
            : _iconOther,
        isTemplate: defaultTargetPlatform == TargetPlatform.macOS,
      );
      await trayManager.setToolTip('APRSlocus');
      _trayOk = true;
    } catch (_) {
      _trayOk = false;
    }
  }

  Future<void> _rebuildMenu({
    required String show,
    required String hide,
    required String quit,
  }) async {
    if (!_trayOk) return;
    final sig = '$show|$hide|$quit';
    if (sig == _menuSig) return;
    try {
      await trayManager.setContextMenu(Menu(items: [
        MenuItem(key: 'show', label: show),
        MenuItem(key: 'hide', label: hide),
        MenuItem.separator(),
        MenuItem(key: 'quit', label: quit),
      ]));
      _menuSig = sig;
    } catch (_) {
    }
  }

  Future<void> _applyPrevent() async {
    final want = _closeToTray && _trayOk && _windowOk && !_quitting;
    if (want == _prevent) return;
    try {
      await windowManager.setPreventClose(want);
      _prevent = want;
    } catch (_) {
      _prevent = false;
    }
  }

  Future<void> _showWindow() async {
    if (!_windowOk) return;
    try {
      await windowManager.show();
      await windowManager.focus();
    } catch (_) {}
  }

  Future<void> _hideWindow() async {
    if (!_windowOk) return;
    try {
      await windowManager.hide();
    } catch (_) {}
  }

  Future<void> _toggleWindow() async {
    if (!_windowOk || _quitting) return;
    try {
      final visible = await windowManager.isVisible();
      final minimized = visible ? await windowManager.isMinimized() : false;
      if (visible && !minimized) {
        await _hideWindow();
      } else {
        await _showWindow();
      }
    } catch (_) {}
  }

  Future<void> _quit() async {
    if (_quitting) return;
    _quitting = true;
    try {
      await windowManager.setPreventClose(false);
    } catch (_) {}
    _prevent = false;
    try {
      await trayManager.destroy();
    } catch (_) {}
    final cb = _onQuit;
    if (cb != null) {
      try {
        await cb();
        return;
      } catch (_) {
      }
    }
    await exitApplication();
  }

  @override
  void onTrayIconMouseDown() {
    if (_quitting || !_trayOk) return;
    if (_onWindows) {
      unawaited(_toggleWindow());
    } else if (_onMacOS) {
      unawaited(_popMenu());
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    if (_quitting || !_trayOk || !_onWindows) return;
    unawaited(_popMenu());
  }

  Future<void> _popMenu() async {
    try {
      // ignore: deprecated_member_use
      await trayManager.popUpContextMenu(bringAppToFront: true);
    } catch (_) {}
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        unawaited(_showWindow());
        break;
      case 'hide':
        unawaited(_hideWindow());
        break;
      case 'quit':
        unawaited(_quit());
        break;
    }
  }

  @override
  void onWindowClose() {
    if (_quitting || !_prevent) return;
    unawaited(_hideWindow());
  }
}

Future<void> traySync({
  required String show,
  required String hide,
  required String quit,
  required bool closeToTray,
  required Future<void> Function() onQuit,
}) =>
    _instance.sync(
      show: show,
      hide: hide,
      quit: quit,
      closeToTray: closeToTray,
      onQuit: onQuit,
    );
