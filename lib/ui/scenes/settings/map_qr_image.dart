import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/qrcode.dart';
import 'package:zxing_lib/zxing.dart';

XTypeGroup mapQrImageTypes(String label) => XTypeGroup(
  label: label,
  extensions: const ['png', 'jpg', 'jpeg'],
  mimeTypes: const ['image/png', 'image/jpeg'],
  uniformTypeIdentifiers: const ['public.png', 'public.jpeg'],
);

Future<String> readMapQrFile(XFile file) async {
  if (await file.length() > 16 * 1024 * 1024) throw const FormatException();
  return readMapQrImage(await file.readAsBytes());
}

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
  return _readQr(gray, width, height);
}

Future<String> readMapQrFrame(
  Uint8List bytes,
  int width,
  int height, {
  required int rowStride,
  required int pixelStride,
}) => compute(_decodeFrame, (bytes, width, height, rowStride, pixelStride));

String _decodeFrame((Uint8List, int, int, int, int) input) {
  final (bytes, width, height, rowStride, pixelStride) = input;
  final channel = pixelStride == 4 ? 1 : 0;
  if (width <= 0 ||
      height <= 0 ||
      pixelStride < 1 ||
      rowStride < (width - 1) * pixelStride + channel + 1 ||
      (height - 1) * rowStride + (width - 1) * pixelStride + channel >=
          bytes.length) {
    throw const FormatException();
  }
  final gray = Uint8List(width * height);
  for (var row = 0; row < height; row++) {
    final start = row * rowStride + channel;
    for (var col = 0; col < width; col++) {
      gray[row * width + col] = bytes[start + col * pixelStride];
    }
  }
  return _readQr(gray, width, height);
}

String _readQr(Uint8List gray, int width, int height) {
  final source = RGBLuminanceSource.orig(width, height, gray);
  return QRCodeReader()
      .decode(
        BinaryBitmap(HybridBinarizer(source)),
        const DecodeHint(tryHarder: true),
      )
      .text;
}
