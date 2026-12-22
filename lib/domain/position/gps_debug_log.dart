import 'package:flutter/foundation.dart';

class GpsDebugEntry {
  final DateTime time;
  final String message;

  const GpsDebugEntry(this.time, this.message);
}

class GpsDebugLog extends ChangeNotifier {
  GpsDebugLog._();

  static final GpsDebugLog instance = GpsDebugLog._();

  static const int maxEntries = 2000;

  final List<GpsDebugEntry> entries = [];
  int rawCount = 0;
  int acceptedCount = 0;
  int ignoredCount = 0;
  int trackCount = 0;

  bool get isEmpty => entries.isEmpty;

  void add(
    String message, {
    bool raw = false,
    bool accepted = false,
    bool ignored = false,
    bool track = false,
  }) {
    entries.insert(0, GpsDebugEntry(DateTime.now(), message));
    if (entries.length > maxEntries) entries.removeLast();
    if (raw) rawCount++;
    if (accepted) acceptedCount++;
    if (ignored) ignoredCount++;
    if (track) trackCount++;
    notifyListeners();
  }

  void clear() {
    entries.clear();
    rawCount = 0;
    acceptedCount = 0;
    ignoredCount = 0;
    trackCount = 0;
    notifyListeners();
  }
}
