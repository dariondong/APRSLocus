library;

bool isApkAsset(String name) => name.toLowerCase().endsWith('.apk');

Map<String, dynamic>? pickUpdateAsset(List<Map<String, dynamic>> assets) {
  for (final a in assets) {
    if (isApkAsset((a['name'] ?? '').toString())) return a;
  }
  return null;
}

Map<String, dynamic>? pickUpdateAssetFor(
  List<Map<String, dynamic>> assets,
  String? deviceAbi,
) {
  if (deviceAbi != null) {
    for (final a in assets) {
      final n = (a['name'] ?? '').toString();
      if (isApkAsset(n) && abiLabelOfAssetName(n) == deviceAbi) return a;
    }
  }
  for (final a in assets) {
    final n = (a['name'] ?? '').toString();
    if (isApkAsset(n) && abiLabelOfAssetName(n) == 'universal') return a;
  }
  return pickUpdateAsset(assets);
}

List<Map<String, dynamic>> apkAssetsOf(List<Map<String, dynamic>> assets) {
  final out = assets
      .where((a) => isApkAsset((a['name'] ?? '').toString()))
      .toList()
    ..sort((a, b) => (a['name'] ?? '').toString().compareTo(
          (b['name'] ?? '').toString(),
        ));
  return out;
}

String abiLabelOfAssetName(String name) {
  final n = name.toLowerCase();
  if (n.contains('_universal.apk')) return 'universal';
  for (final abi in const ['armeabi-v7a', 'x86_64', 'arm64-v8a']) {
    if (n.contains('_$abi.apk')) return abi;
  }
  return 'arm64-v8a';
}
