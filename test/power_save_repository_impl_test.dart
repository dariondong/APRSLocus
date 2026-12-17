import 'package:aprslocus/data/repositories/power_save_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PowerSaveRepositoryImpl 管理省电开关并回调持久化与采样', () {
    var persisted = 0;
    final changed = <bool>[];
    final repo = PowerSaveRepositoryImpl(
      onPersist: () => persisted++,
      onPowerSaveChanged: changed.add,
    );
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.powerSave, isFalse);
    expect(repo.powerSaveNotice, isTrue);
    repo.setPowerSaveNotice(false);
    expect(repo.powerSaveNotice, isFalse);
    expect(persisted, 1);
    expect(notified, 1);
    repo.setPowerSaveNotice(false);
    expect(persisted, 1);
    repo.setPowerSave(true);
    expect(repo.powerSave, isTrue);
    expect(changed, [true]);
    expect(persisted, 2);
    expect(notified, 2);
    repo.setPowerSave(true);
    expect(changed, [true]);
    repo.loadPowerSave(false);
    repo.loadPowerSaveNotice(true);
    repo.reset();
    expect(repo.powerSave, isFalse);
    expect(repo.powerSaveNotice, isTrue);
    repo.dispose();
  });
}
