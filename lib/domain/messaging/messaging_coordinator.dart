import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../contracts/message_storage_repository.dart';
import '../contracts/persistable_section.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/ssid_remote.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../utils/aprs_format.dart';
import '../radio/rf_relay_controller.dart';
import '../repositories/identity_repository.dart';
import '../repositories/message_repository.dart';
import '../services/clock.dart';
import '../services/coordinator_store.dart';
import '../services/group_chat_port.dart';
import '../services/message_tx_port.dart';
import '../services/messaging_event_sink.dart';
import '../services/messaging_host.dart';
import '../services/station_directory.dart';
import '../services/strategy_port.dart';
import '../services/transport_service.dart';
import 'group_protocol.dart';
import 'aprs_ack.dart';
import 'strategy_codec.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

String _encodeMessagesJson(List<Map<String, dynamic>> rows) => jsonEncode(rows);

class MsgResend {
  MsgResend(this.id, this.raw, this.to, this.dueAt, {DateTime? startedAt})
    : startedAt = startedAt ?? DateTime.now();

  final String id;

  final String raw;

  final String to;

  DateTime dueAt;

  final DateTime startedAt;

  int tries = 0;
}

class MessagingCoordinator
    with ChangeNotifier
    implements
        MessageTxPort,
        MessageRepository,
        TimerService,
        PersistableSection {
  MessagingCoordinator({
    required IdentityRepository identity,
    required TransportService transport,
    required MessagingEventSink events,
    required MessagingHost host,
    required StationDirectory stations,
    required CoordinatorStore store,
    MessageStorageRepository? messageStorage,
    String? Function()? k10RadioCall,
    Clock? clock,
    TimerFactory? timers,
  }) : _identity = identity,
       _transport = transport,
       _events = events,
       _host = host,
       _stationDirectory = stations,
       _store = store,
       _messageStorage = messageStorage,
       _k10RadioCall = k10RadioCall,
       _clock = clock ?? const SystemClock(),
       _timers = timers ?? const SystemTimerFactory();

  final IdentityRepository _identity;
  final TransportService _transport;
  final String? Function()? _k10RadioCall;
  final MessagingEventSink _events;
  final MessagingHost _host;
  final StationDirectory _stationDirectory;
  final CoordinatorStore _store;
  final MessageStorageRepository? _messageStorage;
  String? messageStorageError;
  final Clock _clock;
  final TimerFactory _timers;
  TimerHandle? _resendTimer;
  bool _timersActive = false;
  late final GroupChatPort _groupChat;
  late final StrategyPort _strategy;

  void bindGroupChat(GroupChatPort port) {
    _groupChat = port;
  }

  void bindStrategy(StrategyPort port) {
    _strategy = port;
  }

  static const String _srcK10 = 'k10';
  static const int _maxMessages = 500;
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _ackSuffixRe = RegExp(r'^([A-Za-z0-9]{1,5})(_?)$');

  static const msgResendGapChoices = [15, 30, 60, 120];
  static const msgResendTimesChoices = [1, 2, 3, 5];
  static const int kQuickTextMax = 12;
  static const int kQuickTextMaxLen = 67;

  final List<AprsMsg> messages = [];
  List<String> quickTexts = <String>['73'];

  final Map<String, DateTime> _readAt = {};
  final Map<String, DateTime> _groupReadAt = {};
  final Map<String, DateTime> _seenProtoMsgs = {};
  String? _activeConvKey;
  int unreadMessages = 0;

  bool acceptOtherSsidMsgs = true;

  String? msgSendAs;

  bool msgResend = true;

  int msgResendGapSec = 30;

  int msgResendTimes = 2;

  final Map<String, MsgResend> _msgResend = {};

  final Set<String> _msgResendStopped = {};

  final List<String> _pendingTx = [];
  final List<void Function(String src, String text, String? groupId)>
  _newMessageListeners = [];
  bool _detached = false;

  void detach() {
    _detached = true;
    _timersActive = false;
    _cancelResendTimer();
    _newMessageListeners.clear();
  }

  void _cancelResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  DateTime _resendDeadline(MsgResend t) {
    final expireAt = t.startedAt.add(
      const Duration(minutes: 15, milliseconds: 1),
    );
    return t.dueAt.isBefore(expireAt) ? t.dueAt : expireAt;
  }

  void _rescheduleResendTimer() {
    _cancelResendTimer();
    if (!_timersActive || _detached || _msgResend.isEmpty) return;
    DateTime? earliest;
    for (final t in _msgResend.values) {
      final at = _resendDeadline(t);
      if (earliest == null || at.isBefore(earliest)) earliest = at;
    }
    if (earliest == null) return;
    var delay = earliest.difference(_clock.now());
    if (delay.isNegative) delay = Duration.zero;
    _resendTimer = _timers.once(delay, _onResendTimer);
  }

  void _onResendTimer() {
    _resendTimer = null;
    if (!_timersActive || _detached) return;
    tickMsgResend(_clock.now());
  }

  @override
  void startTimers() {
    _timersActive = true;
    _rescheduleResendTimer();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelResendTimer();
  }

  @override
  void resumeTimers() {
    _timersActive = true;
    _rescheduleResendTimer();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelResendTimer();
  }

  @override
  void dispose() {
    disposeTimers();
    super.dispose();
  }

  void _changed() {
    if (_detached) return;
    notifyListeners();
    _events.onChanged();
  }

  void _persist() {
    if (!_detached) _events.onPersist();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _events.onLog(level, source, message);
  }

  void _bump(String key) {
    if (!_detached) _transport.bumpAchievement(key);
  }

  void _push(Packet p) {
    if (!_detached) _transport.pushPacket(p);
  }

  void _emitMessage(String src, String text, String? groupId) {
    if (_detached) return;
    for (final f in List.of(_newMessageListeners)) {
      f(src, text, groupId);
    }
    _events.emitNewMessage(src, text, groupId);
  }

  @visibleForTesting
  void emitNewMessageForTest(String src, String text, String? groupId) =>
      _emitMessage(src, text, groupId);

  @override
  void addNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    if (!_newMessageListeners.contains(f)) _newMessageListeners.add(f);
  }

  @override
  void removeNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    _newMessageListeners.remove(f);
  }

  @override
  int get msgLenLimit => _transport.usingRfMsg ? _transport.tncMaxMsgLen : 0;

  @override
  int get k10MessageByteLimit => _transport.k10MessageByteLimit;

  @override
  String get txPathMsg => _transport.txPathMsg;

  @override
  int sendGroupMessage(String groupCall, String text, {String? groupId}) =>
      _groupChat.sendGroupMessage(groupCall, text, groupId: groupId);

  bool get _isK10Msg => _transport.dataSourceMsg == _srcK10;

  String get msgSendCall => _isK10Msg
      ? (_k10RadioCall?.call() ?? _identity.myFullCall)
      : (msgSendAs ?? _identity.myFullCall);

  static String normCall(String call) => call.trim().toUpperCase();

  static String convKeyOfMsg(AprsMsg m) =>
      m.groupId != null ? 'g:${m.groupId}' : 'c:${normCall(m.from)}';

  static String baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) {
    final s = <String>{};
    for (final m in messages) {
      if (m.groupId != null) continue;
      final isGroupCall = groups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroupCall) continue;
      s.add(m.sent ? m.to : m.from);
    }
    for (final st in stations) {
      if (st.favorite || st.manual) s.add(st.call);
    }
    return s.toList();
  }

  @override
  Set<String> get prefKeys => const {
    'acceptOtherSsidMsgs',
    'msgResend',
    'msgResendGapSec',
    'msgResendTimes',
    'quickTexts',
    'messages',
    'readAt',
    'groupReadAt',
  };

  bool get _useMessageDb =>
      _messageStorage != null && _messageStorage.available;

  void _persistInsertMessage(AprsMsg message) {
    if (_useMessageDb) {
      _messageStorage!.enqueueInsertMessage(message, maxMessages: _maxMessages);
    } else {
      saveMessages();
    }
  }

  void _persistUpdateMessage(AprsMsg message) {
    if (_useMessageDb) {
      _messageStorage!.enqueueUpdateMessage(message);
    } else {
      saveMessages();
    }
  }

  Future<void> clearMessageStorage() async {
    final storage = _messageStorage;
    if (storage != null && storage.available) {
      await storage.clearMessages();
    }
  }

  Future<void> syncMessagesToStorage() async {
    if (_useMessageDb) {
      await _messageStorage!.replaceMessages(List<AprsMsg>.of(messages));
    }
    await saveMessagesNow();
  }

  Future<void> restoreMessagesFromStore(PrefReader p) async {
    final storage = _messageStorage;
    if (storage != null && !storage.available) {
      try {
        await storage.init();
      } catch (e) {
        messageStorageError = '$e';
      }
    }
    _loadReadMaps(p);
    if (_useMessageDb) {
      final msgsJson = p.getString('messages');
      if (msgsJson != null && msgsJson.isNotEmpty) {
        if (_decodeMessagesJson(msgsJson)) {
          await storage!.replaceMessages(List<AprsMsg>.of(messages));
          final store = await _store.openStore();
          await store?.remove('messages');
        }
      } else {
        final stored = await storage!.loadMessages();
        messages
          ..clear()
          ..addAll(stored);
      }
      _recalcUnread();
      return;
    }
    loadMessages(p);
    _recalcUnread();
  }

  @override
  Future<void> load(PrefReader p) async {
    loadSettings(p);
    loadQuickTexts(p);
    final storage = _messageStorage;
    if (storage != null && !storage.available) {
      try {
        await storage.init();
      } catch (e) {
        messageStorageError = '$e';
      }
    }
    if (_useMessageDb) {
      _loadReadMaps(p);
      final stored = await storage!.loadMessages();
      if (stored.isNotEmpty) {
        messages
          ..clear()
          ..addAll(stored);
        if (p.containsKey('messages')) {
          final store = await _store.openStore();
          await store?.remove('messages');
        }
      } else {
        final msgsJson = p.getString('messages');
        if (msgsJson != null && msgsJson.isNotEmpty) {
          if (_decodeMessagesJson(msgsJson)) {
            await storage.replaceMessages(List<AprsMsg>.of(messages));
            final store = await _store.openStore();
            await store?.remove('messages');
          }
        }
      }
      _recalcUnread();
      return;
    }
    loadMessages(p);
    _recalcUnread();
  }

  void loadSettings(PrefReader p) {
    acceptOtherSsidMsgs =
        p.getBool('acceptOtherSsidMsgs') ?? acceptOtherSsidMsgs;
    msgResend = p.getBool('msgResend') ?? msgResend;
    msgResendGapSec = p.getInt('msgResendGapSec') ?? msgResendGapSec;
    if (!msgResendGapChoices.contains(msgResendGapSec)) msgResendGapSec = 30;
    msgResendTimes = p.getInt('msgResendTimes') ?? msgResendTimes;
    if (!msgResendTimesChoices.contains(msgResendTimes)) msgResendTimes = 2;
  }

  void loadQuickTexts(PrefReader p) {
    final quick = p.getStringList('quickTexts');
    if (quick != null) {
      final out = <String>[];
      for (final raw in quick) {
        final t = raw.trim();
        if (t.isEmpty) continue;
        final clipped = t.length > kQuickTextMaxLen
            ? t.substring(0, kQuickTextMaxLen)
            : t;
        if (out.contains(clipped)) continue;
        out.add(clipped);
        if (out.length >= kQuickTextMax) break;
      }
      quickTexts = out;
    }
  }

  bool _decodeMessagesJson(String msgsJson) {
    try {
      final list = jsonDecode(msgsJson) as List;
      final parsed = list
          .map((j) => AprsMsg.fromJson(j as Map<String, dynamic>))
          .toList();
      messages
        ..clear()
        ..addAll(parsed);
      return true;
    } catch (e) {
      messageStorageError = '$e';
      return false;
    }
  }

  void _loadReadMaps(PrefReader p) {
    final readJson = p.getString('readAt');
    if (readJson != null && readJson.isNotEmpty) {
      try {
        final map = jsonDecode(readJson) as Map<String, dynamic>;
        _readAt.clear();
        map.forEach((k, v) {
          _readAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
        });
      } catch (e) {
        messageStorageError = '$e';
      }
    }
    final groupReadJson = p.getString('groupReadAt');
    if (groupReadJson != null && groupReadJson.isNotEmpty) {
      try {
        final map = jsonDecode(groupReadJson) as Map<String, dynamic>;
        _groupReadAt.clear();
        map.forEach((k, v) {
          _groupReadAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
        });
      } catch (e) {
        messageStorageError = '$e';
      }
    }
  }

  void loadMessages(PrefReader p) {
    final msgsJson = p.getString('messages');
    if (msgsJson != null && msgsJson.isNotEmpty) {
      _decodeMessagesJson(msgsJson);
    }
    _loadReadMaps(p);
  }

  @override
  Future<void> save(PrefWriter p) async {
    await p.setBool('acceptOtherSsidMsgs', acceptOtherSsidMsgs);
    await p.setBool('msgResend', msgResend);
    await p.setInt('msgResendGapSec', msgResendGapSec);
    await p.setInt('msgResendTimes', msgResendTimes);
    await p.setStringList('quickTexts', quickTexts);
    if (_useMessageDb) {
      await _messageStorage!.flush();
      return;
    }
    final msgsJson = jsonEncode(messages.map((m) => m.toJson()).toList());
    await p.setString('messages', msgsJson);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    messages.clear();
    quickTexts = <String>['73'];
    acceptOtherSsidMsgs = true;
    msgResend = true;
    msgResendGapSec = 30;
    msgResendTimes = 2;
    _msgResend.clear();
    _msgResendStopped.clear();
    _rescheduleResendTimer();
    _seenProtoMsgs.clear();
    _readAt.clear();
    _groupReadAt.clear();
    unreadMessages = 0;
  }

  void clearLoadedContent() {
    messages.clear();
    _readAt.clear();
    _groupReadAt.clear();
  }

  void clearAllData() {
    messages.clear();
    _readAt.clear();
    _groupReadAt.clear();
    unreadMessages = 0;
  }

  void saveMessages() {
    unawaited(saveMessagesNow());
  }

  Future<void> saveMessagesNow() async {
    if (!_host.canSaveMessages) return;
    try {
      if (_useMessageDb) {
        await _messageStorage!.flush();
      }
      final store = await _store.openStore();
      if (_detached || store == null) return;
      if (!_useMessageDb) {
        final rows = messages.map((m) => m.toJson()).toList(growable: false);
        final json = await compute(_encodeMessagesJson, rows);
        await store.setString('messages', json);
        if (_detached) return;
      }
      final readJson = jsonEncode(
        _readAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await store.setString('readAt', readJson);
      if (_detached) return;
      final groupReadJson = jsonEncode(
        _groupReadAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await store.setString('groupReadAt', groupReadJson);
    } catch (e) {
      messageStorageError = '$e';
    }
  }

  Future<String?> encodeBackupMessages() async {
    if (!_useMessageDb || messages.isEmpty) return null;
    final rows = messages.map((m) => m.toJson()).toList(growable: false);
    return compute(_encodeMessagesJson, rows);
  }

  bool addQuickText(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return false;
    final clipped = t.length > kQuickTextMaxLen
        ? t.substring(0, kQuickTextMaxLen)
        : t;
    if (quickTexts.contains(clipped)) return false;
    if (quickTexts.length >= kQuickTextMax) return false;
    quickTexts.add(clipped);
    _persist();
    return true;
  }

  bool removeQuickText(String t) {
    if (!quickTexts.remove(t)) return false;
    _persist();
    return true;
  }

  void clearMessages() {
    messages.clear();
    unreadMessages = 0;
    _readAt.clear();
    if (_useMessageDb) {
      unawaited(_messageStorage!.clearMessages());
    }
    saveMessages();
    _changed();
  }

  void _clearContactFlags(Set<String> targets) {
    if (targets.isEmpty) return;
    var touched = false;
    for (final s in _stationDirectory.stations) {
      if (targets.contains(s.call.toUpperCase()) && (s.favorite || s.manual)) {
        s.favorite = false;
        s.manual = false;
        touched = true;
      }
    }
    if (touched) {
      if (!_detached) _stationDirectory.bumpStationsVersion();
      if (!_detached) _stationDirectory.saveStations();
    }
  }

  void deleteConversation(String call) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return;
    messages.removeWhere(
      (m) => m.from.toUpperCase() == target || m.to.toUpperCase() == target,
    );
    _readAt.remove(call);
    _readAt.remove(target);
    _clearContactFlags({target});
    _recalcUnread();
    if (_useMessageDb) {
      unawaited(_messageStorage!.replaceMessages(List<AprsMsg>.of(messages)));
    }
    saveMessages();
    _changed();
    _log(LogLevel.info, '消息', '已删除与 $target 的聊天记录');
  }

  void clearGroupConversation(String groupId) {
    if (groupId.isEmpty) return;
    messages.removeWhere((m) => m.groupId == groupId);
    _groupReadAt.remove(groupId);
    _recalcUnread();
    if (_useMessageDb) {
      unawaited(_messageStorage!.deleteGroupMessages(groupId));
    }
    saveMessages();
    _changed();
    _log(LogLevel.info, '消息', '已清空群聊聊天记录');
  }

  void deleteConversations(Iterable<String> calls, Iterable<String> groupIds) {
    final cs = calls
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final gs = groupIds.where((e) => e.isNotEmpty).toSet();
    if (cs.isEmpty && gs.isEmpty) return;
    messages.removeWhere((m) {
      if (m.groupId != null) return gs.contains(m.groupId);
      return cs.contains(m.from.toUpperCase()) ||
          cs.contains(m.to.toUpperCase());
    });
    _readAt.removeWhere((k, _) => cs.contains(k.toUpperCase()));
    for (final g in gs) {
      _groupReadAt.remove(g);
    }
    _clearContactFlags(cs);
    _recalcUnread();
    if (_useMessageDb) {
      unawaited(_messageStorage!.replaceMessages(List<AprsMsg>.of(messages)));
    }
    saveMessages();
    _changed();
    _log(LogLevel.info, '消息', '已删除 ${cs.length} 个单聊、${gs.length} 个群聊的聊天记录');
  }

  void setActiveConversation({String? call, String? groupId}) {
    final String? k;
    if (groupId != null) {
      k = 'g:$groupId';
    } else if (call != null && call.trim().isNotEmpty) {
      k = 'c:${normCall(call)}';
    } else {
      k = null;
    }
    if (k == _activeConvKey) return;
    _activeConvKey = k;
    _recalcUnread();
  }

  int conversationUnread(String call) {
    final key = normCall(call);
    final readAt = _readAt[key];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && m.groupId == null && normCall(m.from) == key) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markConversationRead(String call) {
    _readAt[normCall(call)] = DateTime.now();
    _recalcUnread();
    saveMessages();
  }

  int groupUnreadCount(String groupId) {
    final readAt = _groupReadAt[groupId];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && !m.system && m.groupId == groupId) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markGroupRead(String groupId) {
    _groupReadAt[groupId] = DateTime.now();
    _recalcUnread();
    saveMessages();
  }

  void recalcUnreadForTest() => _recalcUnread();

  void recalcUnread() => _recalcUnread();

  void _recalcUnread() {
    int n = 0;
    for (final m in messages) {
      if (m.sent || m.system) continue;
      if (_activeConvKey != null && convKeyOfMsg(m) == _activeConvKey) {
        continue;
      }
      final readAt = m.groupId != null
          ? _groupReadAt[m.groupId]
          : _readAt[normCall(m.from)];
      if (readAt == null || m.time.isAfter(readAt)) n++;
    }
    if (n != unreadMessages) {
      unreadMessages = n;
      _changed();
    }
  }

  void clearUnread() {
    if (unreadMessages == 0) return;
    final now = DateTime.now();
    for (final m in messages) {
      if (!m.sent) {
        if (m.groupId != null) {
          _groupReadAt[m.groupId!] = now;
        } else {
          _readAt[normCall(m.from)] = now;
        }
      }
    }
    unreadMessages = 0;
    _recalcUnread();
    _changed();
  }

  void removeContact(String call) {
    _stationDirectory.stations.removeWhere((s) => s.call == call);
    if (!_detached) _stationDirectory.bumpStationsVersion();
    if (!_detached) _stationDirectory.saveStations();
    _changed();
  }

  bool sendSsidCommand(String call, SsidCmd cmd) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!_transport.msgLinkUp) return false;
    final from = _isK10Msg ? _k10RadioCall?.call() : _identity.myFullCall;
    if (from == null || baseCall(from) != baseCall(_identity.myFullCall)) {
      return false;
    }
    if (sendMessage(target, ssidCmdText(cmd), fromCall: from) != null) {
      return false;
    }
    _log(LogLevel.info, '远程', '已向 $target 发送指令 ${ssidCmdCode(cmd)}');
    return true;
  }

  void applySsidCommand(SsidCmd cmd) {
    switch (cmd) {
      case SsidCmd.activate:
        if (!_detached) _host.onSsidActivate();
        _log(LogLevel.info, '远程', '收到激活指令');
      case SsidCmd.beacon:
        if (!_detached) _host.onSsidBeacon();
        _log(LogLevel.info, '远程', '收到发信标指令');
      case SsidCmd.stop:
        if (!_detached) _host.onSsidStop();
        _log(LogLevel.info, '远程', '收到停止上报指令');
    }
    _changed();
  }

  bool _maybeSsidCommand(String src, String text) {
    final cmd = parseSsidCommand(text);
    if (cmd == null) return false;
    final me = _identity.myFullCall.toUpperCase();
    final from = src.trim().toUpperCase();
    if (from == me) return false;
    if (baseCall(from) != baseCall(me)) {
      _log(LogLevel.warn, '远程', '忽略外人发来的指令：$from ${ssidCmdCode(cmd)}');
      return false;
    }
    applySsidCommand(cmd);
    return true;
  }

  void setAcceptOtherSsidMsgs(bool v) {
    if (acceptOtherSsidMsgs == v) return;
    acceptOtherSsidMsgs = v;
    _persist();
    _changed();
  }

  void setMsgSendAs(String? call) {
    final v = (call == null || call.trim().isEmpty)
        ? null
        : call.trim().toUpperCase();
    if (v == msgSendAs) return;
    msgSendAs = v;
    _changed();
  }

  void setMsgResend(bool v) {
    if (msgResend == v) return;
    msgResend = v;
    if (!v) {
      _msgResend.clear();
      _msgResendStopped.clear();
      _rescheduleResendTimer();
    }
    _persist();
    _changed();
  }

  void setMsgResendGap(int sec) {
    final v = msgResendGapChoices.contains(sec) ? sec : 30;
    if (msgResendGapSec == v) return;
    msgResendGapSec = v;
    _persist();
    _changed();
  }

  void setMsgResendTimes(int n) {
    final v = msgResendTimesChoices.contains(n) ? n : 2;
    if (msgResendTimes == v) return;
    msgResendTimes = v;
    _persist();
    _changed();
  }

  MsgResend? msgResendOf(String? id) => id == null ? null : _msgResend[id];

  int? msgResendInSec(String? id) {
    final t = msgResendOf(id);
    if (t == null) return null;
    final left = t.dueAt.difference(_clock.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  bool msgResendCounting(AprsMsg m) => msgResendOf(m.id) != null;

  bool cancelMsgResend(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return false;
    final had = _msgResend.remove(id) != null;
    _msgResendStopped.add(id);
    _rescheduleResendTimer();
    if (had) {
      _log(LogLevel.info, '消息', '取消发给 ${m.to} 的重发（编号 $id）');
    }
    _changed();
    return had;
  }

  bool msgResendCancelled(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.id != null &&
      _msgResendStopped.contains(m.id) &&
      _msgResend[m.id] == null;

  void _armMsgResend(String id, String raw, String to) {
    if (_isK10Msg || !msgResend) return;
    final now = _clock.now();
    _msgResendStopped.remove(id);
    _msgResend[id] = MsgResend(
      id,
      raw,
      to,
      now.add(Duration(seconds: msgResendGapSec)),
      startedAt: now,
    );
    _rescheduleResendTimer();
  }

  void _noteMsgTries(String id) {
    for (final m in messages) {
      if (m.id == id && m.sent) {
        m.tries += 1;
        _persistUpdateMessage(m);
        return;
      }
    }
  }

  void tickMsgResend(DateTime now) {
    if (_msgResend.isEmpty) {
      _rescheduleResendTimer();
      return;
    }
    var changed = false;
    var counting = false;
    for (final t in _msgResend.values.toList()) {
      if (now.difference(t.startedAt) > const Duration(minutes: 15)) {
        _msgResend.remove(t.id);
        _log(LogLevel.warn, '消息', '等了 15 分钟没能重发 ${t.to} 这一条，放弃（编号 ${t.id}）');
        changed = true;
        continue;
      }
      if (now.isBefore(t.dueAt)) {
        if (_transport.msgLinkUp) counting = true;
        continue;
      }
      if (t.tries >= msgResendTimes) {
        _msgResend.remove(t.id);
        _log(
          LogLevel.warn,
          '消息',
          '重发 ${t.tries} 次仍未收到 ${t.to} 的回执（编号 ${t.id}）',
        );
        changed = true;
        continue;
      }
      if (!_transport.msgLinkUp) {
        t.dueAt = now.add(const Duration(seconds: 2));
        continue;
      }
      _transport.sendRawMsg(t.raw);
      t.tries += 1;
      t.dueAt = now.add(Duration(seconds: msgResendGapSec));
      _noteMsgTries(t.id);
      _log(LogLevel.info, '消息', '${t.to} 没有回执，第 ${t.tries} 次重发（编号 ${t.id}）');
      changed = true;
      counting = true;
    }
    if (changed || counting) _changed();
    _rescheduleResendTimer();
  }

  bool msgResendGaveUp(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.tries > 0 &&
      _msgResend[m.id] == null;

  String? _frameFor(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return null;
    var text = m.sentAs ?? m.text;
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      final station = (m.stationCall ?? '').trim().toUpperCase();
      text = StrategyProto.encodeLocation(
        StrategyProto.makeId(
          m.k10Tx == null ? _identity.myCall : baseCall(m.from),
          0,
        ),
        m.lat!,
        m.lng!,
        label: station.isEmpty ? '' : 'S:$station',
      );
    }
    return AprsFmt.message(m.from, m.to, text, id, path: _transport.txPathMsg);
  }

  bool resendMessage(AprsMsg m) {
    if (!m.sent || m.acked || m.groupId != null) return false;
    if (!_transport.msgLinkUp) return false;
    final raw = _frameFor(m);
    if (raw == null) return false;
    if (_isK10Msg) {
      if (_transport.sendRawMsg(
            raw,
            onK10Result: (ok) => _noteK10MessageTx(m, ok),
          ) !=
          null) {
        return false;
      }
      m.k10Tx = K10MessageTx.queued;
      _persistUpdateMessage(m);
      _changed();
      return true;
    }
    if (m.k10Tx != null) return false;
    _transport.sendRawMsg(raw);
    m.tries = 0;
    _msgResendStopped.remove(m.id);
    if (msgResend && m.id != null) {
      final now = _clock.now();
      _msgResend[m.id!] = MsgResend(
        m.id!,
        raw,
        m.to,
        now.add(Duration(seconds: msgResendGapSec)),
        startedAt: now,
      );
      _rescheduleResendTimer();
    }
    _persistUpdateMessage(m);
    _log(LogLevel.info, '消息', '手动重发给 ${m.to}（编号 ${m.id}）');
    _changed();
    return true;
  }

  @override
  void noteK10MessageTx(AprsMsg message, bool accepted) =>
      _noteK10MessageTx(message, accepted);

  void _noteK10MessageTx(AprsMsg message, bool accepted) {
    message.k10Tx = accepted || message.acked
        ? K10MessageTx.accepted
        : K10MessageTx.unconfirmed;
    _persistUpdateMessage(message);
    _changed();
  }

  @override
  String? k10MessageId() => _k10MessageId();

  String? _k10MessageId() {
    const idSpace = 100000;
    final used = {
      for (final message in messages)
        if (message.sent && message.id != null) message.id!,
    };
    final start = DateTime.now().millisecondsSinceEpoch % idSpace;
    for (var offset = 0; offset < idSpace && offset <= used.length; offset++) {
      final id = ((start + offset) % idSpace).toString().padLeft(5, '0');
      if (!used.contains(id)) return id;
    }
    return null;
  }

  String? sendMessage(
    String to,
    String text, {
    String? sentAs,
    String? fromCall,
  }) {
    if (text.trim().isEmpty) return 'bad-format';
    for (final g in _groupChat.chatGroups) {
      if (g.groupCall.toUpperCase() == to.toUpperCase()) {
        return _groupChat.sendGroupMessage(g.groupCall, text, groupId: g.id) ==
                0
            ? 'send-failed'
            : null;
      }
    }
    final from = fromCall ?? msgSendCall;
    final wire = (sentAs ?? text).trim();
    final k10Queued = _isK10Msg;
    if (k10Queued) {
      to = to.trim().toUpperCase();
      if (!RfRelay.validCall(to) || wire.contains('{')) return 'bad-format';
      if (utf8.encode(wire).length > _transport.k10MessageByteLimit)
        return 'too-long';
    }
    if (_transport.usingRfMsg && wire.length > _transport.tncMaxMsgLen) {
      _log(
        LogLevel.warn,
        '消息',
        '射频模式下单条消息限 ${_transport.tncMaxMsgLen} 字符，已中止发送（${wire.length} 字符）',
      );
      _changed();
      return 'too-long';
    }
    final id = k10Queued ? _k10MessageId() : AprsFmt.randId();
    if (id == null) return 'busy';
    final raw = AprsFmt.message(from, to, wire, id, path: _transport.txPathMsg);
    final message = AprsMsg(
      from,
      to,
      text.trim(),
      DateTime.now(),
      sent: true,
      id: id,
      sentAs: sentAs == null ? null : wire,
      k10Tx: k10Queued ? K10MessageTx.queued : null,
    );
    if (k10Queued) {
      final error = _transport.sendRawMsg(
        raw,
        onK10Result: (accepted) {
          _noteK10MessageTx(message, accepted);
          if (accepted) _bump('sendMsg');
        },
      );
      if (error != null) return error;
    }
    messages.insert(0, message);
    _persistInsertMessage(message);
    if (k10Queued) {
      _changed();
      return null;
    }
    _transport.bumpPacketsTx();
    _bump('sendMsg');
    if (_transport.msgLinkUp) {
      _transport.sendRawMsg(raw);
      _transport.markTx();
      _armMsgResend(id, raw, to);
    }
    _log(LogLevel.info, '消息', '发送给 $to：$text');
    _push(
      Packet(
        raw,
        from,
        'APRS',
        'message',
        DateTime.now(),
        source: _transport.dataSourceMsg,
        info: '发给 $to：$text',
      ),
    );
    _changed();
    return null;
  }

  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    final target = to.trim().toUpperCase();
    final k10Queued = _isK10Msg;
    if (target.isEmpty || (k10Queued && !RfRelay.validCall(target))) {
      return false;
    }
    if (!StrategyProto.validLocation(
      StrategyFrame(op: 'Q', lat: lat, lng: lng),
    )) {
      _log(LogLevel.warn, '消息', '位置点坐标非法（$lat,$lng），已中止');
      return false;
    }
    final station = (asStation ?? '').trim().toUpperCase();
    final label = station.isEmpty ? '' : 'S:$station';
    final from = k10Queued ? msgSendCall : _identity.myFullCall;
    final frame = StrategyProto.encodeLocation(
      StrategyProto.makeId(k10Queued ? baseCall(from) : _identity.myCall, 0),
      lat,
      lng,
      label: label,
    );
    final id = k10Queued ? _k10MessageId() : AprsFmt.randId();
    if (id == null) return false;
    final raw = AprsFmt.message(
      from,
      target,
      frame,
      id,
      path: _transport.txPathMsg,
    );
    final message = AprsMsg(
      from,
      target,
      station.isEmpty ? _host.msgLocation : station,
      DateTime.now(),
      sent: true,
      id: id,
      type: 'location',
      lat: lat,
      lng: lng,
      stationCall: station.isEmpty ? null : station,
      k10Tx: k10Queued ? K10MessageTx.queued : null,
    );
    if (k10Queued &&
        _transport.sendRawMsg(
              raw,
              onK10Result: (accepted) {
                _noteK10MessageTx(message, accepted);
              },
            ) !=
            null) {
      return false;
    }
    messages.insert(0, message);
    if (messages.length > _maxMessages) messages.removeLast();
    _persistInsertMessage(message);
    if (!k10Queued) _transport.bumpPacketsTx();
    _bump('sendMsg');
    if (!k10Queued && _transport.msgLinkUp) {
      _transport.sendRawMsg(raw);
      _transport.markTx();
      _armMsgResend(id, raw, target);
    }
    _log(LogLevel.info, '消息', '发送位置点给 $target：$frame');
    if (!k10Queued) {
      _push(
        Packet(
          raw,
          _identity.myFullCall,
          'APRS',
          'message',
          DateTime.now(),
          source: _transport.dataSourceMsg,
          info: '发给 $target 位置点：$frame',
        ),
      );
    }
    _changed();
    return true;
  }

  void _ingestPrivateLocation(
    String src,
    StrategyFrame frame,
    String addressee,
  ) {
    final st = _stationFromLabel(frame.label);
    final msg = _host.msgLocation;
    final inserted = AprsMsg(
      src,
      addressee,
      st ?? msg,
      DateTime.now(),
      type: 'location',
      lat: frame.lat,
      lng: frame.lng,
      stationCall: st,
    );
    messages.insert(0, inserted);
    if (messages.length > _maxMessages) messages.removeLast();
    _recalcUnread();
    _persistInsertMessage(inserted);
    _bump('receiveMsg');
    _emitMessage(src, msg, null);
    _changed();
  }

  String? _stationFromLabel(String label) {
    final t = label.trim().toUpperCase();
    if (!t.startsWith('S:')) return null;
    final call = t.substring(2).trim();
    return _host.isValidCallsign(call) ? call : null;
  }

  (String, String?)? parseIncomingMessage(
    String src,
    String body, {
    String? radioCall,
    bool acceptK10Ack = false,
  }) {
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    final addressee = rest.substring(0, colon).trim();
    var text = rest.substring(colon + 1);
    String? ackId;
    final brace = text.indexOf('{');
    if (brace >= 0) {
      final suffix = text.substring(brace + 1);
      text = text.substring(0, brace).trim();
      final match = _ackSuffixRe.firstMatch(suffix);
      if (match != null && match.group(2)!.isEmpty) ackId = match.group(1);
    }
    text = text.trim();
    if (text.isEmpty) return null;
    final to = addressee.toUpperCase();
    final appCall = _identity.myFullCall.toUpperCase();
    final toApp = to == appCall;
    final toAppAlias =
        to.isNotEmpty &&
        acceptOtherSsidMsgs &&
        baseCall(to) == baseCall(appCall);
    final toRadio = to == radioCall;
    final ack = parseAprsAck(body);
    final ackedId = ack?.accepted == true ? ack!.id : null;
    final radioAck = !acceptK10Ack || ackedId == null
        ? null
        : messages
              .where((m) => m.matchesK10Ack(src, to, ackedId))
              .firstOrNull;
    String? groupId;
    if (!toApp && !toRadio && radioAck == null) {
      final group = _groupChat.chatGroups
          .where((g) => g.groupCall.toUpperCase() == to)
          .firstOrNull;
      groupId = group?.id;
      if (groupId == null && !toAppAlias) return null;
      if (group != null) {
        _log(LogLevel.debug, '消息', '匹配群聊: $addressee → ${group.name}');
      }
    }
    final isGroupMsg = groupId != null;
    final addressedToApp = toApp || toAppAlias || isGroupMsg;
    if (ackedId != null) {
      if (radioAck != null) {
        radioAck.acked = true;
        radioAck.k10Tx = K10MessageTx.accepted;
        _persistUpdateMessage(radioAck);
      } else if (addressedToApp) {
        for (final m in messages) {
          if (m.sent && m.k10Tx == null && m.id == ackedId) {
            m.acked = true;
            _persistUpdateMessage(m);
          }
        }
        _msgResend.remove(ackedId);
        _msgResendStopped.remove(ackedId);
        _rescheduleResendTimer();
        if (!_detached) _strategy.acknowledgeStrategy(ackedId, src);
      }
      _changed();
      return null;
    }
    if (addressedToApp) _maybeSsidCommand(src, text);
    final strat = StrategyProto.parse(text);
    if (strat != null) {
      final skey = 'S|${src.toUpperCase()}|${text.toUpperCase()}';
      final snow = DateTime.now();
      final sSeen = _seenProtoMsgs[skey];
      if (sSeen != null && snow.difference(sSeen).inSeconds < 120) return null;
      _seenProtoMsgs[skey] = snow;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      if (groupId != null) {
        if (strat.op != 'Q') {
          if (!_detached) _strategy.ingestStrategy(src, groupId, strat);
        }
        return null;
      }
      if (strat.op == 'Q') _ingestPrivateLocation(src, strat, addressee);
      return null;
    }
    final proto = addressedToApp ? GroupProto.parse(text) : null;
    if (proto != null) {
      final key = '${src.toUpperCase()}|${text.toUpperCase()}';
      final now = DateTime.now();
      final seen = _seenProtoMsgs[key];
      if (seen != null && now.difference(seen).inSeconds < 120) {
        return null;
      }
      _seenProtoMsgs[key] = now;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      final handled =
          !_detached && _groupChat.handleGroupProtocol(src, groupId, proto);
      if (handled) return null;
    }
    final msg = AprsMsg(
      src,
      isGroupMsg
          ? addressee
          : (addressee.isEmpty ? _identity.myFullCall : addressee),
      text,
      DateTime.now(),
      groupId: groupId,
    );
    if (_host.acnConnected) {
      final mk = 'MSG|${src.toUpperCase()}|${text.toUpperCase()}';
      final mn = DateTime.now();
      final ms = _seenProtoMsgs[mk];
      if (ms != null && mn.difference(ms).inSeconds < 20) return null;
      _seenProtoMsgs[mk] = mn;
      if (_seenProtoMsgs.length > 400) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
    }
    messages.insert(0, msg);
    if (messages.length > _maxMessages) messages.removeLast();
    if (groupId != null) {
      if (!_detached) _groupChat.noteGroupSender(groupId, src);
    }
    _recalcUnread();
    _persistInsertMessage(msg);
    _bump('receiveMsg');
    _emitMessage(src, text, groupId);
    return (text, ackId);
  }

  @override
  bool trySend(String raw) {
    if (_isK10Msg) {
      return _transport.sendRawMsg(raw) == null;
    }
    if (_transport.msgLinkUp) {
      _transport.sendRawMsg(raw);
      _transport.markTx();
      _transport.bumpPacketsTx();
    } else {
      _pendingTx.add(raw);
      _log(LogLevel.debug, '消息', '未连接，加入待发队列');
    }
    return true;
  }

  void flushPendingTx() {
    if (_pendingTx.isEmpty || _isK10Msg) return;
    final list = List<String>.from(_pendingTx);
    _pendingTx.clear();
    for (final raw in list) {
      _transport.sendRawMsg(raw);
      _transport.markTx();
      _transport.bumpPacketsTx();
    }
    _log(LogLevel.info, '消息', '补发 ${list.length} 条待发消息');
    _changed();
  }

  void clearPendingTx() {
    _pendingTx.clear();
  }

  void stopAllMsgResend() {
    _msgResendStopped.addAll(_msgResend.keys);
    _msgResend.clear();
    _rescheduleResendTimer();
  }

  void clearMsgResendState() {
    _msgResend.clear();
    _msgResendStopped.clear();
    _rescheduleResendTimer();
  }
}
