abstract class MessagingHost {
  bool get acnConnected;

  bool get canSaveMessages;

  String get msgLocation;

  bool isValidCallsign(String call);

  void onSsidActivate();

  void onSsidBeacon();

  void onSsidStop();
}
