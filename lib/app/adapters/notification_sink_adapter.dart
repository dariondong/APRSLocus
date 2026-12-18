import 'dart:async';

import '../../data/platform/live_activity.dart';
import '../../data/platform/location_service.dart';
import '../../domain/services/notification_sink.dart';

class NotificationSinkAdapter implements NotificationSink {
  NotificationSinkAdapter({required this.loc});

  final LocService Function() loc;

  @override
  void update(
    String text, {
    required bool live,
    required String short,
    required int countdown,
  }) {
    unawaited(
      loc().updateNotification(
        text,
        live: live,
        short: short,
        countdown: countdown,
      ),
    );
  }

  @override
  void updateLiveActivity({
    required String call,
    required String line,
    required String short,
    DateTime? endsAt,
  }) {
    unawaited(
      LiveActivity.update(
        call: call,
        line: line,
        short: short,
        endsAt: endsAt,
      ),
    );
  }

  @override
  void endLiveActivity() {
    unawaited(LiveActivity.end());
  }
}
