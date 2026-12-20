import '../../../../model/ssid_remote.dart';

abstract interface class MessagingLinkPort {
  (String, String?)? parseIncomingMessage(String src, String body);

  bool sendSsidCommand(String call, SsidCmd cmd);

  void flushPendingTx();

  void clearPendingTx();

  void stopAllMsgResend();
}
