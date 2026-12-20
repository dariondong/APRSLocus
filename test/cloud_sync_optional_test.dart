library;


import 'package:aprslocus/utils/features.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/model/cloud_sync.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppContainer> fresh() async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('云同步默认开着，模块 id 固定为 cloudSync', () async {
    final st = await fresh();
    expect(appFeatureById('cloudSync'), AppFeature.cloudSync);
    expect(st.linkOrchestrator.cloudSyncOn, isTrue);
  });

  test('关掉模块之后，手动同步一个请求也不发', () async {
    final st = await fresh();
    st.uiSettingsRepository.setFeature(AppFeature.cloudSync.id, false);
    expect(st.linkOrchestrator.cloudSyncOn, isFalse);
    expect(await st.cloudSyncService.syncNow(), 'disabled');
    expect(st.cloudSyncService.syncState(), throwsA(isA<SyncException>()));
    expect(await st.cloudSyncService.syncLogin(), 'disabled');
  });

  test('精简模式下一律算关掉', () async {
    final st = await fresh();
    st.uiSettingsRepository.setLiteMode(true);
    expect(st.linkOrchestrator.cloudSyncOn, isFalse);
    expect(await st.cloudSyncService.syncNow(), 'disabled');
  });

  test('同步内容：关掉消息就只走轨迹', () async {
    final st = await fresh();
    st.cloudSyncService.setSyncMessagesOn(false);
    expect(st.cloudSyncService.syncMessagesOn, isFalse);
    expect(await st.cloudSyncService.syncPushMessages(), '');
    expect(await st.cloudSyncService.syncPullMessages(), '');
    expect(st.cloudSyncService.syncTracksOn, isTrue);
  });

  test('同步内容：关掉轨迹就只走消息', () async {
    final st = await fresh();
    st.cloudSyncService.setSyncTracksOn(false);
    expect(st.cloudSyncService.syncTracksOn, isFalse);
    expect(await st.cloudSyncService.syncPushTracks(), '');
    expect(await st.cloudSyncService.syncPullTracks(), '');
  });

  test('自动间隔只认 5 / 15 / 60 分钟', () async {
    final st = await fresh();
    expect(st.cloudSyncService.syncAutoMinutes, 5);
    st.cloudSyncService.setSyncAutoMinutes(60);
    expect(st.cloudSyncService.syncAutoMinutes, 60);
    st.cloudSyncService.setSyncAutoMinutes(7);
    expect(st.cloudSyncService.syncAutoMinutes, 60, reason: '认不出的档位不该写进去');
  });
}
