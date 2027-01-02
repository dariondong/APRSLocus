import 'dart:async';

import 'package:aprslocus/model/aprs_symbol_meta.dart';
import 'package:aprslocus/ui/theme/symbol_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AprsSym covers all 38 tables x 94 symbols including U/A', () {
    final tables = <String>[
      '/',
      r'\',
      for (var t = 0x30; t <= 0x39; t++) String.fromCharCode(t),
      for (var t = 0x41; t <= 0x5a; t++) String.fromCharCode(t),
    ];
    expect(tables, hasLength(38));

    var validCount = 0;
    for (final t in tables) {
      for (var c = 0x21; c <= 0x7e; c++) {
        final s = String.fromCharCode(c);
        expect(AprsSym.isValidSymbol(t, s), isTrue);
        final base = AprsSym.baseSlot(t, s);
        if (t == '/') {
          expect(base, inInclusiveRange(0, 93));
          expect(AprsSym.overlaySlot(t), -1);
        } else {
          expect(base, inInclusiveRange(94, 187));
          if (t == r'\') {
            expect(AprsSym.overlaySlot(t), -1);
          } else {
            expect(AprsSym.overlaySlot(t), inInclusiveRange(188, 223));
          }
        }
        validCount++;
      }
    }
    expect(validCount, 3572);
    expect(AprsSym.baseSlot('U', 'A'), 94 + (0x41 - 0x21));
    expect(AprsSym.overlaySlot('U'), 198 + (0x55 - 0x41));

    expect(AprsSym.baseSlot('', '>'), -1);
    expect(AprsSym.baseSlot('/', ''), -1);
    expect(AprsSym.baseSlot('a', '>'), -1);
    expect(AprsSym.baseSlot('/', ' '), -1);
    expect(AprsSym.overlaySlot(''), -1);
    expect(AprsSym.overlaySlot('z'), -1);
  });

  test('AprsSymbolImages decodes aprs_syms.webp to 416x364 atlas with valid rects', () async {
    final ready = Completer<void>();
    final initial = AprsSymbolImages.atlas(
      onReady: () {
        if (!ready.isCompleted) ready.complete();
      },
    );
    if (initial == null) {
      await ready.future.timeout(const Duration(seconds: 5));
    }
    final image = AprsSymbolImages.peekAtlas();
    expect(image, isNotNull);
    expect(image!.width, AprsSym.atlasWidth);
    expect(image.height, AprsSym.atlasHeight);

    for (var slot = 0; slot < AprsSym.slotCount; slot++) {
      final r = AprsSymbolImages.srcRect(slot);
      expect(r.width, AprsSym.cellSize.toDouble());
      expect(r.height, AprsSym.cellSize.toDouble());
      expect(r.left, greaterThanOrEqualTo(1.0));
      expect(r.top, greaterThanOrEqualTo(1.0));
      expect(r.right, lessThanOrEqualTo(image.width - 1.0));
      expect(r.bottom, lessThanOrEqualTo(image.height - 1.0));
    }
  });
}
