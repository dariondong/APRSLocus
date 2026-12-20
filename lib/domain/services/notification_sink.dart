abstract interface class NotificationSink {
  void update(
    String text, {
    required bool live,
    required String short,
    required int countdown,
  });

  void updateLiveActivity({
    required String call,
    required String line,
    required String short,
    DateTime? endsAt,
  });

  void endLiveActivity();
}
