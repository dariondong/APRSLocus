import 'package:aprslocus/domain/repositories/message_repository.dart';
import 'package:aprslocus/domain/messaging/messaging_coordinator.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:flutter/foundation.dart';

class FakeMessageRepository extends ChangeNotifier
    implements MessageRepository {
  void publish() => notifyListeners();

  @override
  List<AprsMsg> messages = [];

  @override
  int msgLenLimit = 0;

  @override
  int k10MessageByteLimit = 67;

  @override
  String txPathMsg = 'APALOC,TCPIP*';

  @override
  String msgSendCall = 'BG7LZG-9';

  @override
  int msgResendTimes = 3;

  @override
  List<String> quickTexts = [];

  @override
  bool acceptOtherSsidMsgs = false;

  @override
  bool msgResend = false;

  @override
  int msgResendGapSec = 30;

  @override
  int unreadMessages = 0;

  int clearUnreadCalls = 0;
  final List<void Function(String src, String text, String? groupId)>
      newMessageListeners = [];

  @override
  void clearUnread() {
    clearUnreadCalls++;
    unreadMessages = 0;
    notifyListeners();
  }

  @override
  void addNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    if (!newMessageListeners.contains(f)) newMessageListeners.add(f);
  }

  @override
  void removeNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    newMessageListeners.remove(f);
  }

  void emitNewMessage(String src, String text, String? groupId) {
    for (final f in List.of(newMessageListeners)) {
      f(src, text, groupId);
    }
  }

  int clearMessagesCalls = 0;

  @override
  void setMsgResend(bool v) {
    msgResend = v;
    notifyListeners();
  }

  @override
  void setMsgResendGap(int sec) {
    msgResendGapSec = sec;
    notifyListeners();
  }

  @override
  void setMsgResendTimes(int n) {
    msgResendTimes = n;
    notifyListeners();
  }

  @override
  void clearMessages() {
    clearMessagesCalls++;
    messages = [];
    notifyListeners();
  }

  final List<({String to, String text, String? sentAs})> sentMessages = [];
  final List<({String to, double lat, double lng, String? asStation})>
      sentLocations = [];
  final List<({String groupCall, String text, String? groupId})>
      sentGroupMessages = [];
  final List<AprsMsg> resent = [];
  final List<AprsMsg> cancelled = [];
  final Map<String, MsgResend> resendTasks = {};
  final List<String> revoked = [];
  final List<({String? call, String? groupId})> activeConversations = [];
  final List<String> markedRead = [];
  final List<String> deletedConversations = [];
  final List<({List<String> calls, List<String> groups})> deletedBatches = [];
  final List<String?> sendAsCalls = [];
  String? sendMessageError;
  bool sendLocationResult = true;

  @override
  String? sendMessage(
    String to,
    String text, {
    String? sentAs,
    String? fromCall,
  }) {
    sentMessages.add((to: to, text: text, sentAs: sentAs));
    return sendMessageError;
  }

  @override
  bool sendLocation(
    String to,
    double lat,
    double lng, {
    String? asStation,
  }) {
    sentLocations.add((to: to, lat: lat, lng: lng, asStation: asStation));
    return sendLocationResult;
  }

  @override
  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    sentGroupMessages.add(
      (groupCall: groupCall, text: text, groupId: groupId),
    );
    return 0;
  }

  @override
  bool resendMessage(AprsMsg m) {
    resent.add(m);
    return true;
  }

  @override
  bool cancelMsgResend(AprsMsg m) {
    cancelled.add(m);
    return true;
  }

  @override
  MsgResend? msgResendOf(String? id) => resendTasks[id];

  @override
  int? msgResendInSec(String? id) => null;

  @override
  bool msgResendCounting(AprsMsg m) => false;

  @override
  bool msgResendGaveUp(AprsMsg m) => false;

  @override
  bool msgResendCancelled(AprsMsg m) => false;

  @override
  void setMsgSendAs(String? call) {
    sendAsCalls.add(call);
    msgSendCall = call ?? '';
  }

  @override
  void setAcceptOtherSsidMsgs(bool v) {
    acceptOtherSsidMsgs = v;
    notifyListeners();
  }

  @override
  int conversationUnread(String call) => 0;

  @override
  void markConversationRead(String call) {
    markedRead.add(call);
  }

  @override
  void deleteConversation(String call) {
    deletedConversations.add(call);
  }

  @override
  void deleteConversations(
    Iterable<String> calls,
    Iterable<String> groupIds,
  ) {
    deletedBatches.add(
      (calls: calls.toList(), groups: groupIds.toList()),
    );
    notifyListeners();
  }

  @override
  void setActiveConversation({String? call, String? groupId}) {
    activeConversations.add((call: call, groupId: groupId));
  }

  @override
  bool addQuickText(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return false;
    quickTexts = [...quickTexts, t];
    notifyListeners();
    return true;
  }

  @override
  bool removeQuickText(String t) {
    if (!quickTexts.contains(t)) return false;
    quickTexts = quickTexts.where((e) => e != t).toList();
    notifyListeners();
    return true;
  }
}
