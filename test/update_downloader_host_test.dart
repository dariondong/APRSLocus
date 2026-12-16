import 'package:aprslocus/app/update_downloader_host.dart';
import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('AppUpdateDownloaderHost 映射 l10n 文案', () async {
    final st = await fresh();
    final host = AppUpdateDownloaderHost(st);
    final l = st.l10n;

    expect(host.connectingEllipsis, l.connectingEllipsis);
    expect(host.connectingEllipsis, isNotEmpty);
    expect(host.downloadHttpError(404), l.downloadHttpError(404));
    expect(host.downloadedBytes('1 KB', '2 KB'), l.downloadedBytes('1 KB', '2 KB'));
    expect(host.updatePkgSigBad, l.updatePkgSigBad);
    expect(host.updatePkgSigUnknown, l.updatePkgSigUnknown);
    expect(host.downloadComplete, l.downloadComplete);
    expect(host.downloadComplete, isNotEmpty);
    expect(host.downloadFailed, l.downloadFailed);
    expect(host.downloadCanceled, l.downloadCanceled);
    expect(host.downloadCanceled, isNotEmpty);
    expect(host.notifUpdateDownload('v1', '50'), l.notifUpdateDownload('v1', '50'));
    expect(host.notifUpdateFailed, l.notifUpdateFailed);
    expect(host.notifUpdateReady, l.notifUpdateReady);

    st.dispose();
  });

  test('AppUpdateDownloaderHost 读写通知附加文案', () async {
    final st = await fresh();
    final host = AppUpdateDownloaderHost(st);

    host.setNotifExtra('downloading 50%');
    expect(st.notifExtra, 'downloading 50%');
    expect(host.notifExtra, 'downloading 50%');

    host.setNotifExtra('');
    expect(st.notifExtra, isEmpty);
    expect(host.notifExtra, isEmpty);

    st.dispose();
  });

  test('AppUpdateDownloaderHost 记录更新安装包', () async {
    final st = await fresh();
    final host = AppUpdateDownloaderHost(st);

    host.rememberUpdatePackage(
      tag: 'v2.2.45',
      name: 'APRSLocus_2.2.45.apk',
      path: '/tmp/APRSLocus_2.2.45.apk',
      size: 12345,
      notes: ['fix one', 'fix two'],
    );

    expect(st.updatePkgTag, 'v2.2.45');
    expect(st.updatePkgName, 'APRSLocus_2.2.45.apk');
    expect(st.updatePkgPath, '/tmp/APRSLocus_2.2.45.apk');
    expect(st.updatePkgSize, 12345);
    expect(st.updatePkgNotes, ['fix one', 'fix two']);

    st.dispose();
  });
}
