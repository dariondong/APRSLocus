import 'package:aprslocus/data/repositories/clock_mode_repository_impl.dart';
import 'package:aprslocus/model/clock_mode_config.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ClockModeRepositoryImpl 管理时钟配置与外部只读状态', () {
    var persisted = 0;
    final repo = ClockModeRepositoryImpl(
      packetsRx: () => 7,
      stations: () => const [],
      myFullCall: () => 'BV2AAA',
      myGrid: () => 'PL05',
      igateActive: () => true,
      onPersist: () => persisted++,
    );
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.clockMode, const ClockModeConfig());
    expect(repo.packetsRx, 7);
    expect(repo.myFullCall, 'BV2AAA');
    expect(repo.myGrid, 'PL05');
    expect(repo.igateActive, isTrue);
    expect(repo.stations, isEmpty);
    const next = ClockModeConfig(fontScale: 1.2);
    repo.setClockMode(next);
    expect(repo.clockMode, next);
    expect(persisted, 1);
    expect(notified, 1);
    repo.loadJson('{"layout":"hamclock","style":"darkSpace","scale":1.4}');
    expect(repo.clockMode.fontScale, 1.4);
    repo.loadJson(null);
    expect(repo.clockMode, const ClockModeConfig());
    repo.setClockMode(next);
    repo.reset();
    expect(repo.clockMode, const ClockModeConfig());
    repo.dispose();
  });
}
