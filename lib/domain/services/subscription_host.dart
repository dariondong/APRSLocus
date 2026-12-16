abstract class SubscriptionHost {
  String get myFullCall;
  bool get disposed;
  bool get resetting;
  void persist();
  void notifyChanged();
  void notifyRx();
  Future<void> showSubscriptionNotification(String title, String text, String id);
  String notifyMore(String count);
  String notifyTitle(String value);
}
