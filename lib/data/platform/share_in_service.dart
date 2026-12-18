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
  bool _disposed = false;
  Future<void>? _disposeFuture;

  void Function(String text)? onShared;

  final StreamController<String> _sharedTextsController =
      StreamController<String>.broadcast();

  Stream<String> get sharedTexts => _sharedTextsController.stream;

  void _emitShared(String text) {
    onShared?.call(text);
    _sharedTextsController.add(text);
  }

  Future<void> ensureInit() async {
    if (_init) return;
    final pending = _disposeFuture;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {}
    }
    if (_init) return;
    _disposed = false;
    _init = true;
    if (!isAndroid) return;
    _sub ??= _ev.receiveBroadcastStream().listen((event) {
      if (_disposed) return;
      if (event is Map && event['type'] == 'shared') {
        final text = event['text'] as String?;
        if (text != null && text.isNotEmpty) _emitShared(text);
      }
    }, onError: (_) {});
    try {
      final text = await _ch.invokeMethod<String>('takePendingSharedText');
      if (!_disposed && text != null && text.isNotEmpty) {
        _emitShared(text);
      }
    } catch (_) {
    }
  }

  Future<void> dispose() {
    if (_disposed && _disposeFuture != null) return _disposeFuture!;
    final f = _disposeBody();
    _disposeFuture = f;
    return f.whenComplete(() {
      if (identical(_disposeFuture, f)) _disposeFuture = null;
    });
  }

  Future<void> _disposeBody() async {
    if (_disposed) return;
    _disposed = true;
    _init = false;
    onShared = null;
    final sub = _sub;
    _sub = null;
    try {
      await sub?.cancel();
    } catch (_) {}
  }
}
