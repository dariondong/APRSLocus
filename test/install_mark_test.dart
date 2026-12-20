import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aprslocus/model/install_mark.dart';
import 'package:aprslocus/app/app_container.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('安装标识的空中宣告', () {
    test('标记只取前 12 位十六进制，取不到就不报', () {
      expect(InstallMark.of('0123456789abcdef0123456789abcdef'),
          'ID:0123456789ab');
      expect(InstallMark.of(' 0123456789ABCDEF '), 'ID:0123456789ab');
      expect(InstallMark.of('abc'), 'ID:abc', reason: '短标识原样留着，不补零');
      expect(InstallMark.of(''), isNull);
      expect(InstallMark.of('   '), isNull);
      expect(InstallMark.of('zz-zz'), isNull, reason: '没有十六进制字符就不要报');
    });

    test('正文不超上限，超长时先砍基础文本、标记整段留着', () {
      final mark = InstallMark.of('0123456789abcdef0123456789abcdef')!;
      final text =
          InstallMark.text('APRSlocus CONNECT v2.2.9 Android', mark, max: 60);
      expect(text.length <= 60, isTrue);
      expect(text.endsWith(mark), isTrue);
      expect(text.startsWith('APRSlocus CONNECT'), isTrue);

      final long = InstallMark.text('x' * 200, mark, max: 60);
      expect(long.length <= 60, isTrue);
      expect(long.endsWith(mark), isTrue);

      final tight = InstallMark.text('abcdefghij', mark, max: mark.length);
      expect(tight, mark);
    });

    test('预览不记账：算得出正文，还没发出去就仍算没报过', () async {
      final st = TestAppContainer().container;
      final preview = await st.linkOrchestrator.installMarkPreview();
      expect(preview, isNotNull);
      expect(preview, startsWith('APRSlocus ID:'),
          reason: '注册帧的正文只有应用名与安装标识，不跟别的报文混在一起');
      expect(preview!.length <= AppContainer.statusMaxLen, isTrue);
      expect(st.identityRepository.installMarkSent, isFalse,
          reason: '连接失败的那一次不能把标识用掉，下次连上还要报');

      expect(await st.linkOrchestrator.installMarkPreview(), preview,
          reason: '同一个安装标识算出来是同一帧');

      expect(await st.linkOrchestrator.debugInstallMarkText(), preview);
      expect(st.identityRepository.installMarkSent, isTrue);
      expect(await st.linkOrchestrator.installMarkPreview(), isNull);
      st.dispose();
    });

    test('只报一次；恢复出厂后再报一次', () async {
      final st = TestAppContainer().container;
      final first = await st.linkOrchestrator.debugInstallMarkText();
      expect(first, isNotNull);
      expect(first!.contains('ID:'), isTrue);
      expect(first.length <= AppContainer.statusMaxLen, isTrue,
          reason: '状态信息字段按 APRS101 限 60 个字符');
      expect(st.identityRepository.installMarkSent, isTrue);

      expect(await st.linkOrchestrator.debugInstallMarkText(), isNull,
          reason: '只有装好后那一次发注册帧，之后上线不再发');

      await st.maintenanceService.factoryReset();
      expect(st.identityRepository.installMarkSent, isFalse);
      expect(await st.linkOrchestrator.debugInstallMarkText(), isNotNull);
      st.dispose();
    });
  });
}
