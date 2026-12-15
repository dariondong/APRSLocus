library;

import 'package:flutter/material.dart';

bool get supportsFileIcons => false;

enum IconImportError { cancelled, unsupportedPlatform, badFormat, tooLarge, failed }

class IconImportResult {
  final String? ref;
  final String? name;
  final IconImportError? error;

  const IconImportResult.ok(String this.ref, this.name) : error = null;
  const IconImportResult.fail(IconImportError this.error)
      : ref = null,
        name = null;

  bool get isOk => ref != null;
}

const int kIconMaxBytes = 2 * 1024 * 1024;
const int kBackgroundMaxBytes = 8 * 1024 * 1024;
const String kIconDirName = 'theme_icons';
const String kBackgroundDirName = 'theme_backgrounds';

Future<IconImportResult> importPickedImage({
  required int maxBytes,
  required String dirName,
  required String prefix,
}) async =>
    const IconImportResult.fail(IconImportError.unsupportedPlatform);

Future<IconImportResult> importIconFromPicker() async =>
    const IconImportResult.fail(IconImportError.unsupportedPlatform);

Future<IconImportResult> importBackgroundFromPicker() async =>
    const IconImportResult.fail(IconImportError.unsupportedPlatform);

Future<String?> iconFilePath(String storedName) async => null;

Future<String?> resolveImageRef(String ref) async => null;

Future<String?> readImageBase64(String ref,
        {int maxBytes = kBackgroundMaxBytes}) async =>
    null;

Future<int> imageByteSize(String ref) async => 0;

Future<IconImageImportOutcome> storeEmbeddedImages(
  Map<String, String> base64ByName,
) async =>
    IconImageImportOutcome(
      remap: const {},
      skipped: base64ByName.length,
    );

class IconImageImportOutcome {
  final Map<String, String> remap;
  final int skipped;

  const IconImageImportOutcome({required this.remap, required this.skipped});

  bool get isEmpty => remap.isEmpty && skipped == 0;
}

Widget? buildFileImage(
  String ref, {
  double? size,
  BoxFit fit = BoxFit.contain,
  Widget Function()? fallback,
}) =>
    null;

Widget? buildBackgroundLayer(
  String ref, {
  required BoxFit fit,
  required bool tile,
  required Widget Function() fallback,
  Alignment alignment = Alignment.center,
  double scale = 1.0,
}) =>
    null;

Widget? buildFileIcon(
  String storedName, {
  required double size,
  required Widget Function() fallback,
}) =>
    null;

bool get iconStoreReady => true;

Future<void> warmImageStore() async {}
