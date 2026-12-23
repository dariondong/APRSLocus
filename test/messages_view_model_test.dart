import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:aprslocus/domain/repositories/group_repository.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:aprslocus/domain/repositories/k10_usage_repository.dart';
import 'package:aprslocus/domain/repositories/location_repository.dart';
import 'package:aprslocus/domain/repositories/message_repository.dart';
import 'package:aprslocus/domain/repositories/on_air_repository.dart';
import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/domain/repositories/system_ui_repository.dart';
import 'package:aprslocus/domain/repositories/ui_intent_repository.dart';
import 'package:aprslocus/l10n/app_localizations_zh.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/messages/messages_view_model.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart' show beaconSendMessage;
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_group_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_k10_tx_repository.dart';
import 'support/fakes/fake_k10_usage_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_message_repository.dart';
import 'support/fakes/fake_on_air_repository.dart';
import 'support/fakes/fake_station_detail_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_system_ui_repository.dart';
import 'support/fakes/fake_ui_intent_repository.dart';

class _Deps {
  _Deps()
      : messages = FakeMessageRepository(),
        groups = FakeGroupRepository(),
        stations = FakeStationStatsRepository(),
        detail = FakeStationDetailRepository(),
        identity = FakeIdentityRepository(),
        location = FakeLocationRepository(),
        beacon = FakeBeaconRepository(),
        k10Usage = FakeK10UsageRepository(),
        k10Tx = FakeK10TxRepository(),
        onAir = FakeOnAirRepository(),
        intent = FakeUiIntentRepository(),
        systemUi = FakeSystemUiRepository();

  final FakeMessageRepository messages;
  final FakeGroupRepository groups;
  final FakeStationStatsRepository stations;
  final FakeStationDetailRepository detail;
  final FakeIdentityRepository identity;
  final FakeLocationRepository location;
  final FakeBeaconRepository beacon;
  final FakeK10UsageRepository k10Usage;
  final FakeK10TxRepository k10Tx;
  final FakeOnAirRepository onAir;
  final FakeUiIntentRepository intent;
  final FakeSystemUiRepository systemUi;

  MessagesViewModel build() => MessagesViewModel(
        messages: messages,
        groups: groups,
        stations: stations,
        detail: detail,
        identity: identity,
        location: location,
        beacon: beacon,
        k10Usage: k10Usage,
        k10Tx: k10Tx,
        onAir: onAir,
        intent: intent,
        systemUi: systemUi,
      );
}

Station _station(String call, {bool favorite = false}) => Station(
      call: call,
      symbol: '/',
      lat: 1,
      lng: 2,
      lastHeard: DateTime(2026),
      favorite: favorite,
    );

AprsMsg _msg(String from, String to, String text, {DateTime? time}) =>
    AprsMsg(from, to, text, time ?? DateTime(2026));

void main() {
  test('位置信标没有附加心率时只显示网格', () {
    final s = AppLocalizationsZh();
    const grid = 'AA00aa';
    expect(
      beaconSendMessage(
        s,
        const BeaconSendResult(BeaconSendStatus.submitted, grid: grid),
      ),
      s.positionBeacon(grid),
    );
    expect(
      beaconSendMessage(
        s,
        const BeaconSendResult(BeaconSendStatus.rejected),
      ),
      s.beaconSendRejected,
    );
  });

  test('初始同步暴露仓库快照', () {
    final d = _Deps();
    d.identity.myCall = 'BG7LZG';
    d.identity.myFullCall = 'BG7LZG-9';
    d.location.myHasFix = true;
    d.location.myLat = 22.5;
    d.location.myLng = 113.9;
    d.messages.messages = [_msg('N1ABC', 'BG7LZG-9', 'hi')];
    d.messages.quickTexts = ['73'];
    d.messages.acceptOtherSsidMsgs = true;
    d.groups.chatGroups = [
      ChatGroup(
        id: 'g1',
        name: 'team',
        groupCall: 'BG7LZG-9',
        owner: 'BG7LZG-9',
      ),
    ];
    d.stations.stations = [_station('N1ABC')];
    d.stations.stationsVersion = 3;
    d.detail.coordFmt = CoordFormat.dms;
    d.k10Usage.msgLinkUp = true;
    d.k10Usage.dataSourceMsg = 'k10';
    d.k10Tx.usingRf = true;
    d.beacon.connected = true;
    d.beacon.beaconAttachedDetail = 'WIDE1-1';
    d.onAir.onAirOn = true;
    d.onAir.onAirFreq = '145.500';
    d.systemUi.locale = 'zh';

    final vm = d.build();
    final st = vm.state;
    expect(st.messages.single.text, 'hi');
    expect(st.chatGroups.single.id, 'g1');
    expect(st.stations.single.call, 'N1ABC');
    expect(st.stationsVersion, 3);
    expect(st.myCall, 'BG7LZG');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.myLat, 22.5);
    expect(st.myLng, 113.9);
    expect(st.myGrid, 'OL63');
    expect(st.myPositionReportable, isFalse);
    expect(st.coordFmt, CoordFormat.dms);
    expect(st.quickTexts, ['73']);
    expect(st.acceptOtherSsidMsgs, isTrue);
    expect(st.dataSourceMsg, 'k10');
    expect(st.msgLinkUp, isTrue);
    expect(st.usingRf, isTrue);
    expect(st.connected, isTrue);
    expect(st.beaconAttachedDetail, 'WIDE1-1');
    expect(st.onAirOn, isTrue);
    expect(st.onAirFreq, '145.500');
    expect(st.groupChatAllowed, isTrue);
    expect(vm.locale, 'zh');
    vm.dispose();
  });

  test('仓库通知更新 State 且值未变不重复通知', () {
    final d = _Deps();
    final vm = d.build();
    var calls = 0;
    vm.addListener(() => calls++);

    d.messages.messages = [_msg('N1ABC', 'BG7LZG-9', 'one')];
    d.messages.publish();
    expect(calls, 1);
    expect(vm.state.messages.single.text, 'one');

    d.messages.publish();
    expect(calls, 1);

    d.groups.chatGroups = [
      ChatGroup(
        id: 'g1',
        name: 'team',
        groupCall: 'BG7LZG-9',
        owner: 'BG7LZG-9',
      ),
    ];
    d.groups.publish();
    expect(calls, 2);
    expect(vm.state.chatGroups.single.name, 'team');
    vm.dispose();
  });

  test('消息发送与重发委托到消息仓库', () {
    final d = _Deps();
    final vm = d.build();
    d.messages.sendMessageError = 'busy';

    expect(vm.sendMessage('N1ABC', 'hello', sentAs: 'hi'), 'busy');
    expect(d.messages.sentMessages.single.to, 'N1ABC');
    expect(d.messages.sentMessages.single.text, 'hello');
    expect(d.messages.sentMessages.single.sentAs, 'hi');

    vm.sendMessage('N1ABC', 'hello');
    expect(d.messages.sentMessages.length, 2);

    expect(vm.sendLocation('N1ABC', 22.5, 113.9, asStation: 'ME'), isTrue);
    expect(d.messages.sentLocations.single.asStation, 'ME');

    vm.sendGroupMessage('BG7LZG-9', 'group hi', groupId: 'g1');
    expect(d.messages.sentGroupMessages.single.groupId, 'g1');

    final m = _msg('BG7LZG-9', 'N1ABC', 'x');
    expect(vm.resendMessage(m), isTrue);
    vm.cancelMsgResend(m);
    expect(d.messages.resent.single, same(m));
    expect(d.messages.cancelled.single, same(m));

    vm.setMsgSendAs(null);
    vm.setActiveConversation(call: 'N1ABC');
    vm.markConversationRead('N1ABC');
    expect(d.messages.sendAsCalls.single, isNull);
    expect(d.messages.activeConversations.single.call, 'N1ABC');
    expect(d.messages.markedRead.single, 'N1ABC');
    vm.dispose();
  });

  test('群组、会话与快捷文本动作更新 State', () {
    final d = _Deps();
    final vm = d.build();
    final g = vm.createGroup('team', {'N1ABC', 'BG7LZG-9'});
    expect(g.name, 'team');
    expect(vm.state.chatGroups.single.id, g.id);

    vm.sendInvite(g.groupCall, 'N1ABC', g.name);
    expect(d.groups.invites.single.memberCall, 'N1ABC');
    vm.sendLeave('BG7LZG-9', g.groupCall);
    expect(d.groups.leaves.single.groupCall, g.groupCall);
    vm.saveGroupNow();
    expect(d.groups.saveCalls, 1);

    vm.deleteGroup(g.id);
    expect(vm.state.chatGroups, isEmpty);

    expect(vm.addQuickText('73'), isTrue);
    expect(vm.state.quickTexts, ['73']);
    expect(vm.removeQuickText('73'), isTrue);
    expect(vm.state.quickTexts, isEmpty);

    vm.setAcceptOtherSsidMsgs(true);
    expect(vm.state.acceptOtherSsidMsgs, isTrue);

    vm.addManualStation('N1ABC');
    expect(d.stations.manualStations.single, 'N1ABC');

    final group = ChatGroup(
      id: 'g1',
      name: 'team',
      groupCall: 'BG7LZG-9',
      owner: 'BG7LZG-9',
    );
    vm.clearGroupConversation(group.id);
    expect(d.groups.clearedGroups.single, group.id);
    vm.deleteConversation('N1ABC');
    expect(d.messages.deletedConversations.single, 'N1ABC');
    vm.markGroupRead(group.id);
    expect(d.groups.markedGroupRead.single, group.id);
    vm.deleteConversations(['N1ABC'], [group.id]);
    expect(d.messages.deletedBatches.single.calls.single, 'N1ABC');
    vm.dispose();
  });

  test('意图、收藏、发送信标与 QSY 委托对应仓库', () {
    final d = _Deps();
    final vm = d.build();
    final station = _station('N1ABC');

    vm.focusOnMap(station);
    vm.requestSheetExpand();
    vm.openStrategyMap('BG7LZG-9');
    expect(d.intent.focused.single, station);
    expect(d.intent.requestSheetExpandCalls, 1);
    expect(d.intent.strategyMaps.single, 'BG7LZG-9');

    vm.toggleFavorite('N1ABC');
    expect(d.detail.toggledFavorites.single, 'N1ABC');

    vm.sendBeacon();
    expect(d.beacon.sendBeaconCalls, 1);

    expect(vm.applyQsy('145.500', mode: 'FM', tone: '88.5'), isTrue);
    expect(d.onAir.applyQsyCalls, 1);
    expect(vm.state.onAirOn, isTrue);
    expect(vm.state.onAirFreq, '145.500');
    vm.dispose();
  });

  test('partners 派生列表并在消息变化后刷新', () {
    final d = _Deps();
    d.messages.messages = [_msg('N1ABC', 'BG7LZG-9', 'hi')];
    final vm = d.build();
    final first = vm.partners();
    expect(first, ['N1ABC']);
    expect(identical(first, vm.partners()), isTrue);

    d.messages.messages = [
      ...d.messages.messages,
      AprsMsg('BG7LZG-9', 'N2XYZ', 'yo', DateTime(2026), sent: true),
    ];
    d.messages.publish();
    expect(vm.partners(), containsAll(<String>['N1ABC', 'N2XYZ']));
    vm.dispose();
  });

  test('dispose 后移除监听且不再通知', () {
    final d = _Deps();
    final vm = d.build();
    var calls = 0;
    vm.addListener(() => calls++);
    final before = vm.state;

    vm.dispose();
    d.messages.messages = [_msg('N1ABC', 'BG7LZG-9', 'late')];
    d.messages.publish();
    d.groups.publish();
    d.stations.publish();
    d.location.publish();
    d.onAir.publish();
    expect(calls, 0);
    expect(identical(vm.state, before), isTrue);
  });
}
