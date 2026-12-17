import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/link_source_repository.dart';
import 'package:aprslocus/domain/repositories/location_repository.dart';
import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:aprslocus/domain/repositories/message_repository.dart';
import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/domain/repositories/system_ui_repository.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/tracker/tracker_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_message_repository.dart';
import 'support/fakes/fake_station_detail_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_system_ui_repository.dart';

class _Deps {
  _Deps()
      : messages = FakeMessageRepository(),
        identity = FakeIdentityRepository(),
        location = FakeLocationRepository(),
        detail = FakeStationDetailRepository(),
        stats = FakeStationStatsRepository(),
        mapSettings = FakeMapSettingsRepository(),
        link = FakeLinkSourceRepository(),
        systemUi = FakeSystemUiRepository();

  final FakeMessageRepository messages;
  final FakeIdentityRepository identity;
  final FakeLocationRepository location;
  final FakeStationDetailRepository detail;
  final FakeStationStatsRepository stats;
  final FakeMapSettingsRepository mapSettings;
  final FakeLinkSourceRepository link;
  final FakeSystemUiRepository systemUi;

  TrackerViewModel build() => TrackerViewModel(
        messages: messages,
        identity: identity,
        location: location,
        detail: detail,
        stats: stats,
        mapSettings: mapSettings,
        link: link,
        systemUi: systemUi,
      );
}

Station _station(String call) => Station(
      call: call,
      symbol: '/',
      lat: 22.5,
      lng: 113.9,
      lastHeard: DateTime(2026),
    );

void main() {
  test('初始同步暴露定位、台站、消息与链路快照', () {
    final d = _Deps();
    final me = _station('BG7LZG-9');
    d.identity.myFullCall = 'BG7LZG-9';
    d.location.myHasFix = true;
    d.location.myLat = 22.5;
    d.location.myLng = 113.9;
    d.detail.myStation = me;
    d.stats.stations = [_station('N1ABC')];
    d.stats.stationsVersion = 4;
    d.messages.messages = [
      AprsMsg('N1ABC', 'BG7LZG-9', 'hi', DateTime(2026)),
    ];
    d.mapSettings.mapType = 'amap';
    d.link.connected = true;

    final vm = d.build();
    final st = vm.state;
    expect(st.mapType, 'amap');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.myHasFix, isTrue);
    expect(st.myLat, 22.5);
    expect(st.myLng, 113.9);
    expect(st.myStation, same(me));
    expect(st.stations.single.call, 'N1ABC');
    expect(st.stationsVersion, 4);
    expect(st.messages.single.text, 'hi');
    expect(st.connected, isTrue);
    vm.dispose();
  });

  test('仓库通知更新 State 且值未变不重复通知', () {
    final d = _Deps();
    final vm = d.build();
    var calls = 0;
    vm.addListener(() => calls++);

    d.mapSettings.setMapType('tencent');
    expect(calls, 1);
    expect(vm.state.mapType, 'tencent');

    d.link.publish();
    expect(calls, 1);

    d.link.connected = true;
    d.link.publish();
    expect(calls, 2);
    expect(vm.state.connected, isTrue);

    d.stats.stations = [_station('N1ABC')];
    d.stats.stationsVersion = 5;
    d.stats.publish();
    expect(calls, 3);
    expect(vm.state.stations.single.call, 'N1ABC');
    vm.dispose();
  });

  test('私聊与群聊发送委托到消息仓库', () {
    final d = _Deps();
    final vm = d.build();
    d.messages.sendMessageError = 'not-connected';

    expect(vm.sendMessage('N1ABC', 'hello', sentAs: 'hi'), 'not-connected');
    expect(d.messages.sentMessages.single.to, 'N1ABC');
    expect(d.messages.sentMessages.single.text, 'hello');
    expect(d.messages.sentMessages.single.sentAs, 'hi');

    vm.sendGroupMessage('BG7LZG-9', 'group hi', groupId: 'g1');
    expect(d.messages.sentGroupMessages.single.groupCall, 'BG7LZG-9');
    expect(d.messages.sentGroupMessages.single.groupId, 'g1');
    vm.dispose();
  });

  test('横屏切换委托系统 UI 仓库', () async {
    final d = _Deps();
    final vm = d.build();
    await vm.unlockLandscape();
    expect(d.systemUi.unlockCalls, 1);
    await vm.restoreOrientation();
    expect(d.systemUi.restoreCalls, 1);
    vm.dispose();
  });

  test('dispose 后移除监听且不再通知', () {
    final d = _Deps();
    final vm = d.build();
    var calls = 0;
    vm.addListener(() => calls++);
    final before = vm.state;

    vm.dispose();
    d.mapSettings.setMapType('tencent');
    d.link.connected = true;
    d.link.publish();
    d.location.myHasFix = true;
    d.location.myLat = 1;
    d.location.myLng = 2;
    d.location.publish();
    d.stats.publish();
    d.messages.publish();
    expect(calls, 0);
    expect(identical(vm.state, before), isTrue);
  });
}
