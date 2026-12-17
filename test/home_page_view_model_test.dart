import 'dart:async';

import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/ui/scenes/home/home_page_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_audio_device_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_group_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_map_intent_repository.dart';
import 'support/fakes/fake_message_repository.dart';
import 'support/fakes/fake_notice_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = HomePageViewModel(
      mapIntent: mapIntent,
      messages: messages,
      groups: groups,
      health: health,
      notice: notice,
      features: features,
      stats: stats,
      aprsIs: aprsIs,
      linkSource: linkSource,
      deviceLinks: deviceLinks,
      audioDevice: audioDevice,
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
  final FakeAprsIsRepository aprsIs = FakeAprsIsRepository();
  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeDeviceLinksRepository deviceLinks = FakeDeviceLinksRepository();
  final FakeAudioDeviceRepository audioDevice = FakeAudioDeviceRepository();
  late final HomePageViewModel vm;
  late final StreamSubscription<HomePageEvent> sub;
  final List<HomePageEvent> events = <HomePageEvent>[];
  int notifications = 0;

  Future<void> dispose() async {
    await sub.cancel();
    vm.dispose();
  }
}

void main() {
  test('hydrates initial state and reacts to repository changes', () async {
    final h = _Harness(
      setup: (h) {
        h.mapIntent
          ..mapFocusSeq = 1
          ..pickSeq = 2
          ..strategyJumpSeq = 3
          ..tabJumpSeq = 4
          ..tabJumpIndex = 2;
        h.messages.unreadMessages = 5;
        h.notice.noticeBanner = true;
        h.features.weatherEnabled = true;
        h.stats
          ..online = 12
          ..moving = 3
          ..packetsRx = 99;
        h.aprsIs.aprs
          ..server = 'rotate.aprs2.net'
          ..port = 14580;
        h.linkSource
          ..connected = true
          ..passcodeInvalid = true
          ..usingTnc = true
          ..rxSourceLabel = 'TNC';
        h.deviceLinks.tnc.device =
            const TncDevice(id: 'bt1', name: 'UV-PRO');
        h.deviceLinks.audio.config.icomLan = const IcomLanConfig(
          host: '192.168.1.10',
          controlPort: 50001,
          username: 'u',
          password: 'p',
          model: WlanRadioModel.ic705,
        );
        h.audioDevice.audioDeviceOn = true;
      },
    );

    expect(h.vm.state.mapFocusSeq, 1);
    expect(h.vm.state.pickSeq, 2);
    expect(h.vm.state.strategyJumpSeq, 3);
    expect(h.vm.state.tabJumpSeq, 4);
    expect(h.vm.state.tabJumpIndex, 2);
    expect(h.vm.state.unreadMessages, 5);
    expect(h.vm.state.noticeBanner, isTrue);
    expect(h.vm.state.weatherEnabled, isTrue);
    expect(h.vm.state.online, 12);
    expect(h.vm.state.moving, 3);
    expect(h.vm.state.packetsRx, 99);
    expect(h.vm.state.connected, isTrue);
    expect(h.vm.state.passcodeInvalid, isTrue);
    expect(h.vm.state.connBannerOn, isTrue);
    expect(h.vm.state.tncDeviceLabel, 'UV-PRO · bt1');
    expect(h.vm.state.icomLanHost, '192.168.1.10');
    expect(h.vm.state.icomLanControlPort, 50001);
    expect(h.vm.state.icomLanModelId, 'IC-705');
    expect(h.vm.state.audioDeviceOn, isTrue);
    expect(h.vm.state.aprsServer, 'rotate.aprs2.net');
    expect(h.vm.state.aprsPort, 14580);

    h.linkSource.passcodeInvalid = false;
    h.linkSource.publish();
    expect(h.vm.state.passcodeInvalid, isFalse);
    expect(h.vm.state.connBannerOn, isFalse);
    expect(h.notifications, 1);

    h.linkSource.publish();
    expect(h.notifications, 1);

    h.stats.online = 15;
    h.stats.publish();
    expect(h.vm.state.online, 15);
    expect(h.notifications, 2);

    await h.dispose();
  });

  test('forwards actions and emits one-shot events', () async {
    final h = _Harness(
      setup: (h) {
        h.groups.chatGroups = [
          ChatGroup(
            id: 'g1',
            name: 'Trail Team',
            groupCall: 'GRP01',
            owner: 'BG7LZG-9',
          ),
        ];
        h.health.pendingShareNotice = (
          url: 'https://livetrack.garmin.com/session/1',
          noLink: false,
        );
      },
    );

    final pending = h.vm.consumeShareNotice();
    expect(pending?.url, 'https://livetrack.garmin.com/session/1');
    expect(pending?.noLink, isFalse);
    expect(h.vm.consumeShareNotice(), isNull);

    h.messages.unreadMessages = 3;
    h.vm.clearUnread();
    expect(h.messages.clearUnreadCalls, 1);
    expect(h.vm.state.unreadMessages, 0);

    h.vm.sendJoinConfirm('BG7LZG-9', 'GRP01');
    expect(h.groups.joinConfirms.length, 1);
    expect(h.groups.joinConfirms.single.ownerCall, 'BG7LZG-9');
    expect(h.groups.joinConfirms.single.groupCall, 'GRP01');

    await h.vm.toggleConnect();
    expect(h.linkSource.toggleCalls, 1);
    expect(h.vm.state.connected, isTrue);

    h.messages.emitNewMessage('BA1ABC-9', 'hello direct', null);
    h.messages.emitNewMessage('BA1ABC-9', 'hello group', 'g1');
    h.groups.onInviteReceived?.call('BA1ABC-1', 'GRP02', 'Rescue');
    h.groups.onGroupEvent?.call('GRP02', 'BA1ABC-1 加入了群聊');
    h.health.onGarminShared?.call('https://gar.mn/abc');
    h.health.onGarminShareNoLink?.call();

    await pumpEventQueue();

    expect(h.events.length, 6);
    final e0 = h.events[0] as HomePageIncomingMessageEvent;
    expect(e0.src, 'BA1ABC-9');
    expect(e0.text, 'hello direct');
    expect(e0.groupName, isNull);

    final e1 = h.events[1] as HomePageIncomingMessageEvent;
    expect(e1.groupName, 'Trail Team');

    final e2 = h.events[2] as HomePageInviteReceivedEvent;
    expect(e2.from, 'BA1ABC-1');
    expect(e2.groupCall, 'GRP02');
    expect(e2.groupName, 'Rescue');

    final e3 = h.events[3] as HomePageGroupEvent;
    expect(e3.groupCall, 'GRP02');
    expect(e3.event, 'BA1ABC-1 加入了群聊');

    final e4 = h.events[4] as HomePageGarminSharedEvent;
    expect(e4.url, 'https://gar.mn/abc');

    expect(h.events[5], isA<HomePageGarminShareNoLinkEvent>());

    await h.dispose();
  });

  test('dispose detaches listeners and clears owned callbacks', () async {
    final h = _Harness();
    await h.dispose();

    expect(h.groups.onInviteReceived, isNull);
    expect(h.groups.onGroupEvent, isNull);
    expect(h.health.onGarminShared, isNull);
    expect(h.health.onGarminShareNoLink, isNull);

    h.stats.online = 42;
    h.stats.publish();
    h.messages.emitNewMessage('BA1ABC', 'ignored', null);
    await pumpEventQueue();
    expect(h.notifications, 0);
    expect(h.events, isEmpty);
  });
}
