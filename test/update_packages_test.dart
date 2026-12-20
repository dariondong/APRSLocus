import 'package:aprslocus/model/update_packages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Map<String, dynamic>> githubOrder(String ver) => [
        {'name': 'APRSLocus_$ver.apk', 'size': 30 * 1024 * 1024},
        {'name': 'APRSLocus_${ver}_armeabi-v7a.apk', 'size': 29 * 1024 * 1024},
        {'name': 'APRSLocus_${ver}_universal.apk', 'size': 90 * 1024 * 1024},
        {'name': 'APRSLocus_${ver}_x86_64.apk', 'size': 31 * 1024 * 1024},
        {'name': 'APRSLocus_${ver}_unsigned.ipa', 'size': 15 * 1024 * 1024},
        {'name': 'APRSLocus_Setup_$ver.exe', 'size': 16 * 1024 * 1024},
      ];

  group('按本机架构自动挑包（用户不需要知道什么是 ABI）', () {
    test('三种架构各拿到自己的那个包', () {
      final assets = githubOrder('2.0.11');
      expect(pickUpdateAssetFor(assets, 'arm64-v8a')!['name'],
          'APRSLocus_2.0.11.apk');
      expect(pickUpdateAssetFor(assets, 'armeabi-v7a')!['name'],
          'APRSLocus_2.0.11_armeabi-v7a.apk');
      expect(pickUpdateAssetFor(assets, 'x86_64')!['name'],
          'APRSLocus_2.0.11_x86_64.apk');
    });

    test('认不出架构（桌面端 / Web / 没见过的 ABI）→ 用通用包', () {
      final assets = githubOrder('2.0.11');
      expect(pickUpdateAssetFor(assets, null)!['name'],
          'APRSLocus_2.0.11_universal.apk');
      expect(pickUpdateAssetFor(assets, 'armeabi')!['name'],
          'APRSLocus_2.0.11_universal.apk',
          reason: '没见过的标签不能让「挑不到包」，优先用多架构通用包');
    });

    test('没有 apk 时返回 null（拿不到安装包的版本）', () {
      final exeOnly = [
        {'name': 'APRSLocus_Setup_2.0.11.exe'},
        {'name': 'APRSLocus_2.0.11_unsigned.ipa'},
      ];
      expect(pickUpdateAssetFor(exeOnly, 'arm64-v8a'), isNull);
    });

    test('旧版本只有单包时，任何架构都回退到那个包（没有更好的选择）', () {
      final old = [
        {'name': 'APRSLocus_2.0.9.apk'},
        {'name': 'APRSLocus_2.0.9_unsigned.ipa'},
      ];
      for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64', null]) {
        expect(pickUpdateAssetFor(old, abi)!['name'], 'APRSLocus_2.0.9.apk',
            reason: 'abi=$abi');
      }
    });
  });

  group('兜底挑选（认不出架构时用；这条逻辑刻意不看 ABI）', () {
    test('取列表里第一个 .apk，不排序', () {
      expect(pickUpdateAsset(githubOrder('2.0.11'))!['name'],
          'APRSLocus_2.0.11.apk');
      final reversed = githubOrder('2.0.11').reversed.toList();
      expect(pickUpdateAsset(reversed)!['name'],
          'APRSLocus_2.0.11_x86_64.apk');
    });
  });

  group('架构标签与命名', () {
    test('三种后缀 + 「无后缀 ⇒ 64 位」兜底', () {
      expect(abiLabelOfAssetName('APRSLocus_2.0.11.apk'), 'arm64-v8a');
      expect(abiLabelOfAssetName('APRSLocus_2.0.11_armeabi-v7a.apk'),
          'armeabi-v7a');
      expect(abiLabelOfAssetName('APRSLocus_2.0.11_x86_64.apk'), 'x86_64');
      expect(abiLabelOfAssetName('APRSLocus_2.0.11_universal.apk'),
          'universal');
      expect(abiLabelOfAssetName('APRSlocus_2.0.11_ARM64-V8A.APK'),
          'arm64-v8a');
      expect(abiLabelOfAssetName('weird.apk'), 'arm64-v8a');
    });

    test('列表顺序 = 名字升序（兜底那条路依赖它）', () {
      final names =
          apkAssetsOf(githubOrder('2.0.11')).map((a) => a['name']).toList();
      expect(names, [
        'APRSLocus_2.0.11.apk',
        'APRSLocus_2.0.11_armeabi-v7a.apk',
        'APRSLocus_2.0.11_universal.apk',
        'APRSLocus_2.0.11_x86_64.apk',
      ]);
      expect(names.first,
          pickUpdateAsset(githubOrder('2.0.11'))!['name']);
    });

    test('isApkAsset 只认 .apk 结尾', () {
      expect(isApkAsset('a.APK'), isTrue);
      expect(isApkAsset('a.apk'), isTrue);
      expect(isApkAsset('a.apks'), isFalse);
      expect(isApkAsset('a.ipa'), isFalse);
      expect(isApkAsset(''), isFalse);
    });
  });
}
