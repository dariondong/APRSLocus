import 'dart:async';

import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/ui/scenes/home/home_shell_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_group_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_map_intent_repository.dart';
import 'support/fakes/fake_message_repository.dart';
import 'support/fakes/fake_notice_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = HomeShellViewModel(
      mapIntent: mapIntent,
      messages: messages,
      groups: groups,
      health: health,
      notice: notice,
      features: features,
      stats: stats,
      location: location,
      aprsIs: aprsIs,
      linkSource: linkSource,
      deviceLinks: deviceLinks,
    );
    vm.addListener(() => notifications++);
    sub = vm.events.listen(events.add);
  }

  final FakeMapIntentRepository mapIntent = FakeMapIntentRepository();
  final FakeMessageRepository messages = FakeMessageRepository();
  final FakeGroupRepository groups = FakeGroupRepository();
  final FakeHealthRepository health = FakeHealthRepository();
  final FakeNoticeRepository notice = FakeNoticeRepository();
  final FakeFeatureSettingsRepository features = FakeFeatureSettingsRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeAprsIsRepository aprsIs = FakeAprsIsRepository();
  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeDeviceLinksRepository deviceLinks = FakeDeviceLinksRepository();
  late final HomeShellViewModel vm;
  late final StreamSubscription<HomeShellEvent> sub;
  final List<HomeShellEvent> events = <HomeShellEvent>[];
  int notifications = 0;

  Future<void> dispose() async {
    await sub.cancel();
    vm.dispose();
  }
}

void main() {
  test('hydrates initial state and updates on repository changes', () async {
    final h = _Harness(
      setup: (h) {
        h.mapIntent
          ..mapFocusSeq = 2
          ..pickSeq = 3
          ..strategyJumpSeq = 4
          ..sheetExpandSeq = 5
          ..tabJumpSeq = 6
          ..tabJumpIndex = 1;
        h.messages.unreadMessages = 7;
        h.notice.noticeBanner = true;
        h.features.weatherEnabled = true;
        h.stats.online = 22;
        h.location.myHasFix = true;
        h.aprsIs.aprs
          ..server = 'china.aprs2.net'
          ..port = 14580
          ..passcode = '12345';
        h.linkSource
          ..connected = true
          ..readOnlyMode = true
          ..dataSource = DeviceSources.audio
          ..isIcomLanTx = true;
        h.deviceLinks.tnc.device =
            const TncDevice(id: 't1', name: 'KISS-TNC');
        h.deviceLinks.pkwdwpl.device =
            const TncDevice(id: 'p1', name: 'WPL-RX');
        h.deviceLinks.audio.config.icomLan = const IcomLanConfig(
          host: '10.0.0.5',
          controlPort: 50002,
          username: 'u',
          password: 'p',
          model: WlanRadioModel.ic705,
        );
      },
    );

    expect(h.vm.state.mapFocusSeq, 2);
    expect(h.vm.state.pickSeq, 3);
    expect(h.vm.state.strategyJumpSeq, 4);
    expect(h.vm.state.sheetExpandSeq, 5);
    expect(h.vm.state.tabJumpSeq, 6);
    expect(h.vm.state.tabJumpIndex, 1);
    expect(h.vm.state.unreadMessages, 7);
    expect(h.vm.state.noticeBanner, isTrue);
    expect(h.vm.state.weatherEnabled, isTrue);
    expect(h.vm.state.online, 22);
    expect(h.vm.state.myHasFix, isTrue);
    expect(h.vm.state.connected, isTrue);
    expect(h.vm.state.readOnlyMode, isTrue);
    expect(h.vm.state.dataSource, DeviceSources.audio);
    expect(h.vm.state.isIcomLanTx, isTrue);
    expect(h.vm.state.aprsServer, 'china.aprs2.net');
    expect(h.vm.state.aprsPasscode, '12345');
    expect(h.vm.state.tncDeviceLabel, 'KISS-TNC · t1');
    expect(h.vm.state.pkwdwplDeviceLabel, 'WPL-RX · p1');
    expect(h.vm.state.icomLanHost, '10.0.0.5');
    expect(h.vm.state.icomLanControlPort, 50002);
    expect(h.vm.state.icomLanModelId, 'IC-705');

    h.location.myHasFix = false;
    h.location.setMyPosition(39.9, 116.4);
    expect(h.vm.state.myHasFix, isTrue);

    h.linkSource.readOnlyMode = false;
    h.linkSource.publish();
    expect(h.vm.state.readOnlyMode, isFalse);
    expect(h.notifications, 1);

    h.linkSource.publish();
    expect(h.notifications, 1);

    await h.dispose();
  });

  test('forwards actions and emits message/garmin events', () async {
    final h = _Harness(
      setup: (h) {
        h.groups.chatGroups = [
          ChatGroup(
            id: 'g9',
            name: 'City Net',
            groupCall: 'GRP09',
            owner: 'BG7LZG-9',
          ),
        ];
        h.health.pendingShareNotice = (url: null, noLink: true);
      },
    );

    final pending = h.vm.consumeShareNotice();
    expect(pending?.noLink, isTrue);
    expect(h.vm.consumeShareNotice(), isNull);

    h.messages.unreadMessages = 2;
    h.vm.clearUnread();
    expect(h.messages.clearUnreadCalls, 1);

    await h.vm.toggleConnect();
    expect(h.linkSource.toggleCalls, 1);

    h.messages.emitNewMessage('BA2XYZ', 'ping', 'g9');
    h.health.onGarminShared?.call('https://livetrack.garmin.cn/s/2');
    h.health.onGarminShareNoLink?.call();

    await pumpEventQueue();

    expect(h.events.length, 3);
    final m = h.events[0] as HomeShellIncomingMessageEvent;
    expect(m.src, 'BA2XYZ');
    expect(m.text, 'ping');
    expect(m.groupName, 'City Net');

    final g = h.events[1] as HomeShellGarminSharedEvent;
    expect(g.url, 'https://livetrack.garmin.cn/s/2');

    expect(h.events[2], isA<HomeShellGarminShareNoLinkEvent>());

    await h.dispose();
  });

  test('dispose cleans listeners and callbacks', () async {
    final h = _Harness();
    await h.dispose();

    expect(h.health.onGarminShared, isNull);
    expect(h.health.onGarminShareNoLink, isNull);

    h.mapIntent.startPick();
    h.messages.emitNewMessage('BA2XYZ', 'after dispose', null);
    await pumpEventQueue();
    expect(h.notifications, 0);
    expect(h.events, isEmpty);
  });
}
