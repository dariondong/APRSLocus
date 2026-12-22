import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/qrcode.dart';
import 'package:zxing_lib/zxing.dart';

Future<String> readMapQrImage(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final scale = math.min(
        1.0,
        2400 / math.max(descriptor.width, descriptor.height),
      );
      final codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (descriptor.width * scale).round()),
        targetHeight: math.max(1, (descriptor.height * scale).round()),
      );
      try {
        final frame = await codec.getNextFrame();
        final image = frame.image;
        try {
          final pixels = await image.toByteData();
          if (pixels == null) throw const FormatException();
          return await compute(_decodeQr, (
            pixels.buffer.asUint8List(
              pixels.offsetInBytes,
              pixels.lengthInBytes,
            ),
            image.width,
            image.height,
          ));
        } finally {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

String _decodeQr((Uint8List, int, int) input) {
  final (rgba, width, height) = input;
  final gray = Uint8List(width * height);
  for (var i = 0; i < gray.length; i++) {
    final offset = i * 4;
    gray[i] =
        RGBLuminanceSource.getLuminance(
          rgba[offset],
          rgba[offset + 1],
          rgba[offset + 2],
        ) +
        255 -
        rgba[offset + 3];
  }
  final source = RGBLuminanceSource.orig(width, height, gray);
  return QRCodeReader()
      .decode(
        BinaryBitmap(HybridBinarizer(source)),
        const DecodeHint(tryHarder: true),
      )
      .text;
}
