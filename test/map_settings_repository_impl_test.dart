import 'package:aprslocus/data/repositories/map_settings_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MapSettingsRepositoryImpl 管理地图与轨迹设置', () {
    final repo = MapSettingsRepositoryImpl();
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.mapType, 'gaode');
    expect(repo.tileCacheOn, isTrue);
    expect(repo.offlineOnly, isFalse);
    expect(repo.trackLogOn, isFalse);
    repo.setMapType('gaode_sat');
    repo.setTileCacheOn(false);
    repo.setOfflineOnly(true);
    repo.setTrackLogOn(true);
    expect(repo.mapType, 'gaode_sat');
    expect(repo.tileCacheOn, isFalse);
    expect(repo.offlineOnly, isTrue);
    expect(repo.trackLogOn, isTrue);
    expect(notified, 4);
    repo.setTrackLogOn(true);
    expect(notified, 4);
    repo.loadMapType('gaode');
    repo.loadTileCacheOn(true);
    repo.loadOfflineOnly(false);
    repo.loadTrackLogOn(false);
    expect(repo.mapType, 'gaode');
    expect(repo.tileCacheOn, isTrue);
    expect(repo.offlineOnly, isFalse);
    expect(repo.trackLogOn, isFalse);
    repo.setMapType('tianditu');
    repo.reset();
    expect(repo.mapType, 'gaode');
    repo.dispose();
  });
}
