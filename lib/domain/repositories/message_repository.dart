import 'package:flutter/foundation.dart';

import '../../model/aprs_message.dart';
import '../messaging/messaging_coordinator.dart';

abstract class MessageRepository implements Listenable {
  List<AprsMsg> get messages;
  int get msgLenLimit;
  int get k10MessageByteLimit;
  String get txPathMsg;
  String get msgSendCall;
  int get msgResendTimes;
  List<String> get quickTexts;
  bool get acceptOtherSsidMsgs;
  bool get msgResend;
  int get msgResendGapSec;
  int get unreadMessages;
  void clearUnread();
  void addNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  );
  void removeNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  );
  void setMsgResend(bool v);
  void setMsgResendGap(int sec);
  void setMsgResendTimes(int n);
  void clearMessages();
  String? sendMessage(String to, String text, {String? sentAs, String? fromCall});
  bool sendLocation(String to, double lat, double lng, {String? asStation});
  int sendGroupMessage(String groupCall, String text, {String? groupId});
  bool resendMessage(AprsMsg m);
  bool cancelMsgResend(AprsMsg m);
  MsgResend? msgResendOf(String? id);
  int? msgResendInSec(String? id);
  bool msgResendCounting(AprsMsg m);
  bool msgResendGaveUp(AprsMsg m);
  bool msgResendCancelled(AprsMsg m);
  void setMsgSendAs(String? call);
  void setAcceptOtherSsidMsgs(bool v);
  int conversationUnread(String call);
  void markConversationRead(String call);
  void deleteConversation(String call);
  void deleteConversations(Iterable<String> calls, Iterable<String> groupIds);
  void setActiveConversation({String? call, String? groupId});
  bool addQuickText(String raw);
  bool removeQuickText(String t);
}
