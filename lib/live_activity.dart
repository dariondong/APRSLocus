library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LiveActivity {
  LiveActivity._();

  static const MethodChannel _channel =
      MethodChannel('com.aprslocus/live_activity');

  static bool _asked = false;
  static bool _available = false;

  static bool _running = false;

  static String _lastKey = '';

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static Future<bool> available() async {
    if (!_supported) return false;
    if (_asked) return _available;
    _asked = true;
    try {
      _available = await _channel.invokeMethod<bool>('available') ?? false;
    } catch (_) {
      _available = false;
    }
    return _available;
  }

  static Future<void> update({
    required String call,
    required String line,
    String short = '',
    DateTime? endsAt,
  }) async {
    if (!_supported) return;
    if (!await available()) return;
    final endsMs = endsAt == null
        ? 0
        : (endsAt.millisecondsSinceEpoch ~/ 1000) * 1000;
    final key = '$call|$line|$short|$endsMs';
    if (_running && key == _lastKey) return;
    _lastKey = key;
    _running = true;
    try {
      await _channel.invokeMethod('update', {
        'call': call,
        'line': line,
        'short': short,
        'endsAtMs': endsMs,
      });
    } catch (_) {
      _running = false;
    }
  }

  static Future<void> end() async {
    if (!_supported || !_running) return;
    _running = false;
    _lastKey = '';
    try {
      await _channel.invokeMethod('end');
    } catch (_) {}
  }
}
