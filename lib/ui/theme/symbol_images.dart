import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ChangeNotifier, Listenable, VoidCallback;
import 'package:flutter/services.dart' show rootBundle;

import '../../model/aprs_symbol_meta.dart';

class _SymbolImageUpdates extends ChangeNotifier {
  void notify() => notifyListeners();
}

class AprsSymbolImages {
  AprsSymbolImages._();

  static final _SymbolImageUpdates _updates = _SymbolImageUpdates();
  static Listenable get updates => _updates;

  static final Map<String, ui.Image> _cache = <String, ui.Image>{};
  static final Set<String> _loading = <String>{};

  static ui.Image? peek(String table, String symbol) {
    final path = AprsSym.iconAsset(table.isEmpty ? '/' : table, symbol);
    return path == null ? null : _cache[path];
  }

  static ui.Image? get(
    String table,
    String symbol, {
    VoidCallback? onReady,
  }) {
    final path = AprsSym.iconAsset(table.isEmpty ? '/' : table, symbol);
    if (path == null) return null;
    final hit = _cache[path];
    if (hit != null) return hit;
    if (_loading.add(path)) {
      rootBundle.load(path).then((data) async {
        final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        codec.dispose();
        _cache[path] = frame.image;
        _loading.remove(path);
        _updates.notify();
        onReady?.call();
      }).catchError((Object _) {
        _loading.remove(path);
        return null;
      });
    }
    return null;
  }

  static void warm(Iterable<(String, String)> symbols, {VoidCallback? onReady}) {
    for (final (table, sym) in symbols) {
      get(table, sym, onReady: onReady);
    }
  }
}
