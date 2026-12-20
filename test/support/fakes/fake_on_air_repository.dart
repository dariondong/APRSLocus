import 'package:aprslocus/domain/repositories/on_air_repository.dart';
import 'package:aprslocus/model/onair.dart';
import 'package:flutter/foundation.dart';

class FakeOnAirRepository extends ChangeNotifier implements OnAirRepository {
  void publish() => notifyListeners();

  @override
  bool onAirOn = false;

  @override
  String onAirFreq = '';

  @override
  String onAirMode = 'FM';

  @override
  String onAirExtra = '';

  @override
  int onAirTtlMinutes = 30;

  @override
  int onAirMaxKm = 0;

  @override
  bool onAirLegacyCompat = true;

  @override
  List<OnAirFriend> onAirFriends = const <OnAirFriend>[];

  @override
  bool onAirVisible = false;

  @override
  bool onAirServerUp = false;

  bool saveResult = true;
  int saveCalls = 0;
  String? lastFreq;
  String? lastMode;
  String? lastExtra;
  int setOnAirOnCalls = 0;
  int ttlCalls = 0;
  int maxKmCalls = 0;
  int legacyCalls = 0;

  @override
  OnAirInfo get onAirInfo =>
      OnAirInfo(freq: onAirFreq, mode: onAirMode, extra: onAirExtra);

  @override
  void setOnAirOn(bool v) {
    setOnAirOnCalls++;
    if (onAirOn == v) return;
    onAirOn = v;
    notifyListeners();
  }

  @override
  void setOnAirTtlMinutes(int v) {
    ttlCalls++;
    final n = v.clamp(1, 1440);
    if (onAirTtlMinutes == n) return;
    onAirTtlMinutes = n;
    notifyListeners();
  }

  @override
  void setOnAirMaxKm(int v) {
    maxKmCalls++;
    final n = v.clamp(0, 20000);
    if (onAirMaxKm == n) return;
    onAirMaxKm = n;
    notifyListeners();
  }

  @override
  void setOnAirLegacyCompat(bool v) {
    legacyCalls++;
    if (onAirLegacyCompat == v) return;
    onAirLegacyCompat = v;
    notifyListeners();
  }

  int applyQsyCalls = 0;
  bool applyQsyResult = true;

  @override
  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  }) {
    applyQsyCalls++;
    if (!applyQsyResult) return false;
    onAirFreq = freq;
    onAirMode = mode;
    onAirOn = true;
    notifyListeners();
    return true;
  }

  @override
  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) {
    saveCalls++;
    lastFreq = freq;
    lastMode = mode;
    lastExtra = extra;
    if (!saveResult) return false;
    onAirFreq = freq;
    onAirMode = mode;
    onAirExtra = extra;
    notifyListeners();
    return true;
  }
}
