import 'package:flutter/foundation.dart';

import '../../../domain/messaging/messaging_coordinator.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/group_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../../model/aprs_message.dart';
import '../../../model/chat_group.dart';
import '../../../model/station.dart';
import '../../../utils/coord_format.dart';
import '../../view_models/view_model.dart';

class MessagesState {
  final List<AprsMsg> messages;
  final List<ChatGroup> chatGroups;
  final List<Station> stations;
  final int stationsVersion;
  final String myFullCall;
  final String myCall;
  final double? myLat;
  final double? myLng;
  final String myGrid;
  final bool myPositionReportable;
  final CoordFormat coordFmt;
  final String dataSourceMsg;
  final int msgLenLimit;
  final int k10MessageByteLimit;
  final String txPathMsg;
  final bool msgLinkUp;
  final String msgSendCall;
  final int msgResendTimes;
  final List<String> quickTexts;
  final bool acceptOtherSsidMsgs;
  final bool usingRf;
  final bool connected;
  final String beaconAttachedDetail;
  final bool onAirOn;
  final String onAirFreq;
  final bool groupChatAllowed;
  final int messagesRevision;
  final String resendState;

  const MessagesState({
    this.messages = const <AprsMsg>[],
    this.chatGroups = const <ChatGroup>[],
    this.stations = const <Station>[],
    this.stationsVersion = 0,
    this.myFullCall = '',
    this.myCall = '',
    this.myLat,
    this.myLng,
    this.myGrid = '',
    this.myPositionReportable = false,
    this.coordFmt = CoordFormat.dec,
    this.dataSourceMsg = '',
    this.msgLenLimit = 0,
    this.k10MessageByteLimit = 0,
    this.txPathMsg = '',
    this.msgLinkUp = false,
    this.msgSendCall = '',
    this.msgResendTimes = 0,
    this.quickTexts = const <String>[],
    this.acceptOtherSsidMsgs = false,
    this.usingRf = false,
    this.connected = false,
    this.beaconAttachedDetail = '',
    this.onAirOn = false,
    this.onAirFreq = '',
    this.groupChatAllowed = false,
    this.messagesRevision = 0,
    this.resendState = '',
  });

  static const int kQuickTextMaxLen = MessagingCoordinator.kQuickTextMaxLen;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessagesState &&
          listEquals(other.messages, messages) &&
          listEquals(other.chatGroups, chatGroups) &&
          listEquals(other.stations, stations) &&
          other.stationsVersion == stationsVersion &&
          other.myFullCall == myFullCall &&
          other.myCall == myCall &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myGrid == myGrid &&
          other.myPositionReportable == myPositionReportable &&
          other.coordFmt == coordFmt &&
          other.dataSourceMsg == dataSourceMsg &&
          other.msgLenLimit == msgLenLimit &&
          other.k10MessageByteLimit == k10MessageByteLimit &&
          other.txPathMsg == txPathMsg &&
          other.msgLinkUp == msgLinkUp &&
          other.msgSendCall == msgSendCall &&
          other.msgResendTimes == msgResendTimes &&
          listEquals(other.quickTexts, quickTexts) &&
          other.acceptOtherSsidMsgs == acceptOtherSsidMsgs &&
          other.usingRf == usingRf &&
          other.connected == connected &&
          other.beaconAttachedDetail == beaconAttachedDetail &&
          other.onAirOn == onAirOn &&
          other.onAirFreq == onAirFreq &&
          other.groupChatAllowed == groupChatAllowed &&
          other.messagesRevision == messagesRevision &&
          other.resendState == resendState;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        Object.hashAll(messages),
        Object.hashAll(chatGroups),
        Object.hashAll(stations),
        stationsVersion,
        myFullCall,
        myCall,
        myLat,
        myLng,
        myGrid,
        myPositionReportable,
        coordFmt,
        dataSourceMsg,
        msgLenLimit,
        k10MessageByteLimit,
        txPathMsg,
        msgLinkUp,
        msgSendCall,
        msgResendTimes,
        Object.hashAll(quickTexts),
        acceptOtherSsidMsgs,
        usingRf,
        connected,
        beaconAttachedDetail,
        onAirOn,
        onAirFreq,
        groupChatAllowed,
        messagesRevision,
        resendState,
      ]);
}

class MessagesViewModel extends ViewModel<MessagesState> {
  MessagesViewModel({
    required MessageRepository messages,
    required GroupRepository groups,
    required StationStatsRepository stations,
    required StationDetailRepository detail,
    required IdentityRepository identity,
    required LocationRepository location,
    required BeaconRepository beacon,
    required K10UsageRepository k10Usage,
    required K10TxRepository k10Tx,
    required OnAirRepository onAir,
    required UiIntentRepository intent,
    required SystemUiRepository systemUi,
  })  : _messages = messages,
        _groups = groups,
        _stations = stations,
        _detail = detail,
        _identity = identity,
        _location = location,
        _beacon = beacon,
        _k10Usage = k10Usage,
        _k10Tx = k10Tx,
        _onAir = onAir,
        _intent = intent,
        _systemUi = systemUi,
        super(const MessagesState()) {
    for (final source in <Listenable>[
      messages,
      groups,
      stations,
      detail,
      location,
      beacon,
      k10Usage,
      k10Tx,
      onAir,
    ]) {
      if (_sources.any((s) => identical(s, source))) continue;
      _sources.add(source);
      source.addListener(_sync);
    }
    _sync();
  }

  final MessageRepository _messages;
  final GroupRepository _groups;
  final StationStatsRepository _stations;
  final StationDetailRepository _detail;
  final IdentityRepository _identity;
  final LocationRepository _location;
  final BeaconRepository _beacon;
  final K10UsageRepository _k10Usage;
  final K10TxRepository _k10Tx;
  final OnAirRepository _onAir;
  final UiIntentRepository _intent;
  final SystemUiRepository _systemUi;
  final List<Listenable> _sources = <Listenable>[];
  bool _disposed = false;

  String _partnersKey = '';
  List<String> _partnersCache = const <String>[];

  String get locale => _systemUi.locale;

  int _messagesRevision() {
    var h = 0;
    for (final m in _messages.messages) {
      h = Object.hash(h, identityHashCode(m), m.acked, m.tries, m.k10Tx);
    }
    return h;
  }

  String _resendState() {
    final b = StringBuffer();
    for (final m in _messages.messages) {
      if (!m.sent || m.groupId != null || m.id == null) continue;
      b
        ..write(m.id)
        ..write(':')
        ..write(_messages.msgResendInSec(m.id) ?? '')
        ..write(':')
        ..write(_messages.msgResendCounting(m) ? 1 : 0)
        ..write(_messages.msgResendGaveUp(m) ? 1 : 0)
        ..write(_messages.msgResendCancelled(m) ? 1 : 0)
        ..write(';');
    }
    return b.toString();
  }

  void _sync() {
    if (_disposed) return;
    final next = MessagesState(
      messages: List<AprsMsg>.unmodifiable(_messages.messages),
      chatGroups: List<ChatGroup>.unmodifiable(_groups.chatGroups),
      stations: List<Station>.unmodifiable(_stations.stations),
      stationsVersion: _stations.stationsVersion,
      myFullCall: _identity.myFullCall,
      myCall: _identity.myCall,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myGrid: _location.myGrid,
      myPositionReportable: _location.myPositionReportable,
      coordFmt: _detail.coordFmt,
      dataSourceMsg: _k10Usage.dataSourceMsg,
      msgLenLimit: _messages.msgLenLimit,
      k10MessageByteLimit: _messages.k10MessageByteLimit,
      txPathMsg: _messages.txPathMsg,
      msgLinkUp: _k10Usage.msgLinkUp,
      msgSendCall: _messages.msgSendCall,
      msgResendTimes: _messages.msgResendTimes,
      quickTexts: List<String>.unmodifiable(_messages.quickTexts),
      acceptOtherSsidMsgs: _messages.acceptOtherSsidMsgs,
      usingRf: _k10Tx.usingRf,
      connected: _beacon.connected,
      beaconAttachedDetail: _beacon.beaconAttachedDetail,
      onAirOn: _onAir.onAirOn,
      onAirFreq: _onAir.onAirFreq,
      groupChatAllowed: _groups.groupChatAllowed,
      messagesRevision: _messagesRevision(),
      resendState: _resendState(),
    );
    if (next == state) return;
    state = next;
  }

  List<String> partners() {
    final s = state;
    final key =
        '${s.messages.length}|${s.messages.isEmpty ? 0 : s.messages.first.time.millisecondsSinceEpoch}|${s.stationsVersion}|${s.chatGroups.length}';
    if (key == _partnersKey) return _partnersCache;
    _partnersKey = key;
    _partnersCache = List<String>.unmodifiable(
      MessagingCoordinator.partnersOf(
        s.messages,
        s.chatGroups,
        s.stations,
      ),
    );
    return _partnersCache;
  }

  bool isValidCallsign(String raw) => StationCoordinator.isValidCallsign(raw);

  int conversationUnread(String call) => _messages.conversationUnread(call);

  int groupUnreadCount(String groupId) => _groups.groupUnreadCount(groupId);

  MsgResend? msgResendOf(String? id) => _messages.msgResendOf(id);

  int? msgResendInSec(String? id) => _messages.msgResendInSec(id);

  bool msgResendCounting(AprsMsg m) => _messages.msgResendCounting(m);

  bool msgResendGaveUp(AprsMsg m) => _messages.msgResendGaveUp(m);

  bool msgResendCancelled(AprsMsg m) => _messages.msgResendCancelled(m);

  void setActiveConversation({String? call, String? groupId}) {
    _messages.setActiveConversation(call: call, groupId: groupId);
  }

  void markConversationRead(String call) {
    _messages.markConversationRead(call);
    _sync();
  }

  void markGroupRead(String groupId) {
    _groups.markGroupRead(groupId);
    _sync();
  }

  void setMsgSendAs(String? call) {
    _messages.setMsgSendAs(call);
    _sync();
  }

  void setAcceptOtherSsidMsgs(bool v) {
    _messages.setAcceptOtherSsidMsgs(v);
    _sync();
  }

  void toggleFavorite(String call) {
    _detail.toggleFavorite(call);
    _sync();
  }

  void focusOnMap(Station s) => _intent.focusOnMap(s);

  void requestSheetExpand() => _intent.requestSheetExpand();

  void openStrategyMap(String groupCall) => _intent.openStrategyMap(groupCall);

  BeaconSendResult sendBeacon() {
    final result = _beacon.sendBeacon();
    _sync();
    return result;
  }

  void addManualStation(String call) {
    _stations.addManualStation(call);
    _sync();
  }

  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    final ok = _messages.sendLocation(
      to,
      lat,
      lng,
      asStation: asStation,
    );
    _sync();
    return ok;
  }

  String? sendMessage(
    String to,
    String text, {
    String? sentAs,
    String? fromCall,
  }) {
    final error = _messages.sendMessage(
      to,
      text,
      sentAs: sentAs,
      fromCall: fromCall,
    );
    _sync();
    return error;
  }

  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    final r = _messages.sendGroupMessage(
      groupCall,
      text,
      groupId: groupId,
    );
    _sync();
    return r;
  }

  bool resendMessage(AprsMsg m) {
    final ok = _messages.resendMessage(m);
    _sync();
    return ok;
  }

  void cancelMsgResend(AprsMsg m) {
    _messages.cancelMsgResend(m);
    _sync();
  }

  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  }) {
    final ok = _onAir.applyQsy(
      freq,
      mode: mode,
      tone: tone,
      offset: offset,
    );
    _sync();
    return ok;
  }

  bool addQuickText(String raw) {
    final ok = _messages.addQuickText(raw);
    _sync();
    return ok;
  }

  bool removeQuickText(String t) {
    final ok = _messages.removeQuickText(t);
    _sync();
    return ok;
  }

  void deleteConversation(String call) {
    _messages.deleteConversation(call);
    _sync();
  }

  void deleteConversations(
    Iterable<String> calls,
    Iterable<String> groupIds,
  ) {
    _messages.deleteConversations(calls, groupIds);
    _sync();
  }

  void clearGroupConversation(String groupId) {
    _groups.clearGroupConversation(groupId);
    _sync();
  }

  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) {
    final g = _groups.createGroup(
      name,
      members,
      groupCall: groupCall,
      owner: owner,
    );
    _sync();
    return g;
  }

  void deleteGroup(String groupId) {
    _groups.deleteGroup(groupId);
    _sync();
  }

  void sendInvite(String groupCall, String memberCall, String groupName) {
    _groups.sendInvite(groupCall, memberCall, groupName);
    _sync();
  }

  void sendLeave(String ownerCall, String groupCall) {
    _groups.sendLeave(ownerCall, groupCall);
    _sync();
  }

  void saveGroupNow() => _groups.saveGroupNow();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    _sources.clear();
    super.dispose();
  }
}
