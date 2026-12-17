import 'package:aprslocus/data/repositories/adif_export_repository_impl.dart';
import 'package:aprslocus/model/adif.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AdifExportRepositoryImpl 管理导出选项与持久化回调', () {
    var persisted = 0;
    final repo = AdifExportRepositoryImpl(
      messages: () => const [],
      chatGroups: () => const [],
      stations: () => const [],
      onPersist: () => persisted++,
    );
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.adifOptions.mode, 'PKT');
    expect(repo.adifOptions.subModeAprs, isTrue);
    expect(repo.messages, isEmpty);
    repo.setAdifOptions(const AdifOptions(
      mode: 'FT8',
      subModeAprs: false,
      band: '20m',
      freq: '14.074',
      stripSsid: true,
    ));
    expect(repo.adifOptions.mode, 'FT8');
    expect(repo.adifOptions.band, '20m');
    expect(repo.adifOptions.freq, '14.074');
    expect(repo.adifOptions.stripSsid, isTrue);
    expect(persisted, 1);
    expect(notified, 1);
    repo.loadMode('FM');
    repo.loadSubMode(true);
    repo.loadBand('2m');
    repo.loadFreq('145.5');
    repo.loadStripSsid(false);
    expect(repo.adifOptions.mode, 'FM');
    expect(repo.adifOptions.band, '2m');
    repo.reset();
    expect(repo.adifOptions.mode, 'PKT');
    expect(repo.adifOptions.band, isNull);
    repo.dispose();
  });
}
