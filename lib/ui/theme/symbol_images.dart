import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show ChangeNotifier, Listenable, VoidCallback;
import 'package:flutter/services.dart' show rootBundle;

import '../../model/aprs_symbol_meta.dart';

class _SymbolImageUpdates extends ChangeNotifier {
  void notify() => notifyListeners();
}

class AprsSymbolImages {
  AprsSymbolImages._();

  static final _SymbolImageUpdates _updates = _SymbolImageUpdates();
  static Listenable get updates => _updates;

  static ui.Image? _atlas;
  static bool _loading = false;
  static final Set<VoidCallback> _pendingReady = <VoidCallback>{};

  static final List<ui.Rect> _srcRects = List<ui.Rect>.generate(
    AprsSym.slotCount,
    (int slot) {
      final col = slot % AprsSym.atlasCols;
      final row = slot ~/ AprsSym.atlasCols;
      return ui.Rect.fromLTWH(
        (col * AprsSym.cellStride + AprsSym.cellPadding).toDouble(),
        (row * AprsSym.cellStride + AprsSym.cellPadding).toDouble(),
        AprsSym.cellSize.toDouble(),
        AprsSym.cellSize.toDouble(),
      );
    },
    growable: false,
  );

  static ui.Image? peekAtlas() => _atlas;

  static ui.Image? atlas({VoidCallback? onReady}) {
    final hit = _atlas;
    if (hit != null) return hit;
    if (onReady != null) _pendingReady.add(onReady);
    if (!_loading) {
      _loading = true;
      _loadAtlas();
    }
    return null;
  }

  static Future<void> _loadAtlas() async {
    final data = await rootBundle.load(AprsSym.atlasAsset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    _atlas = frame.image;
    _loading = false;
    final callbacks = List<VoidCallback>.of(_pendingReady);
    _pendingReady.clear();
    _updates.notify();
    for (final cb in callbacks) {
      cb();
    }
  }

  static ui.Rect srcRect(int slot) => _srcRects[slot];

  static void draw(
    ui.Canvas canvas,
    ui.Image atlasImage,
    int baseSlot,
    int overlaySlot,
    ui.Rect dst,
    ui.Paint paint,
  ) {
    canvas.drawImageRect(atlasImage, _srcRects[baseSlot], dst, paint);
    if (overlaySlot >= 0) {
      canvas.drawImageRect(atlasImage, _srcRects[overlaySlot], dst, paint);
    }
  }

  static void warm({VoidCallback? onReady}) {
    atlas(onReady: onReady);
  }
}
