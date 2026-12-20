import '../../domain/services/satellite_event_sink.dart';
import 'app_callbacks.dart';

class SatelliteEventSinkAdapter implements SatelliteEventSink {
  SatelliteEventSinkAdapter({
    required this.callbacks,
    required this.publishOnAir,
    required this.applySavedTheme,
    required this.updateNotification,
    required this.enterSatelliteMode,
  });

  final AppCallbacks callbacks;
  final bool Function() publishOnAir;
  final void Function() applySavedTheme;
  final void Function() updateNotification;
  final void Function() enterSatelliteMode;

  @override
  void onChanged() => callbacks.notify();

  @override
  void onPersist() => callbacks.persist();

  @override
  void onPublishOnAir() {
    publishOnAir();
  }

  @override
  void onApplySavedTheme() => applySavedTheme();

  @override
  void onUpdateNotification() => updateNotification();

  @override
  void onEnterSatelliteMode() => enterSatelliteMode();
}
