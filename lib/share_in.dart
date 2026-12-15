import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

class ShareInService {
  ShareInService._();
  static final ShareInService instance = ShareInService._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/share_in');
  static const EventChannel _ev = EventChannel('com.aprslocus/share_in_events');

  bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  StreamSubscription? _sub;
  bool _init = false;

  void Function(String text)? onShared;

  Future<void> ensureInit() async {
    if (_init) return;
    _init = true;
    if (!isAndroid) return;
    _sub ??= _ev.receiveBroadcastStream().listen((event) {
      if (event is Map && event['type'] == 'shared') {
        final text = event['text'] as String?;
        if (text != null && text.isNotEmpty) onShared?.call(text);
      }
    }, onError: (_) {});
    try {
      final text = await _ch.invokeMethod<String>('takePendingSharedText');
      if (text != null && text.isNotEmpty) onShared?.call(text);
    } catch (_) {
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
    _init = false;
    onShared = null;
  }
}
