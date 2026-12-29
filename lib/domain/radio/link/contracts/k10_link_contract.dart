import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../model/device/k10_aprs_config.dart';
import '../../../../model/device/k10_config.dart';
import '../../../../model/device/k10_history.dart';
import '../../k10/k10_aprs_cps_contract.dart';
import '../../k10/k10_aprs_tx.dart';
import '../../k10/k10_aprs_types.dart';
import '../../tnc/tnc_base.dart';

abstract class K10LinkContract implements Listenable {
  K10AprsCpsContract get aprsSettings;

  K10AprsFailure? get historyFailure;

  List<K10HistoryEntry> get history;

  bool get historyBusy;

  bool get automaticHistoryPaused;

  Future<void> loadHistory();

  Future<void> resetHistory();

  Future<void> syncHistory({K10HistoryRing? ring, Duration? recent});

  bool get autoBeaconEnabled;

  K10AprsSnapshot? get autoBeaconSnapshot;

  K10AprsFailure? get autoBeaconFailure;

  bool armAutoBeacon(K10AprsSnapshot snapshot, DateTime now);

  void stopAutoBeacon({K10AprsFailure? failure, bool manual = false});

  Future<void> tickAutoBeacon(
    DateTime now, {
    required int intervalSeconds,
    required bool Function() allowed,
    required bool Function() positionReady,
    required K10AprsPacket? Function(K10AprsConfig) packet,
    void Function(K10AprsPacket packet)? onSent,
  });

  Future<bool> followBeacon(
    K10AprsSnapshot snapshot,
    K10AprsPacket packet, {
    required bool Function() allowed,
  });

  K10Config get config;

  TncDevice? get device;
  set device(TncDevice? value);

  List<TncDevice> get devices;

  bool get connecting;

  bool get connected;
  set connected(bool value);

  String get status;

  String get lastDetail;
  set lastDetail(String value);

  String get lastError;
  set lastError(String value);

  int get rxFrames;

  int get rxNativeFrames;

  int get rxTextFrames;

  int get rxTruncatedFrames;

  int get rxBytes;

  DateTime? get lastRxAt;

  String? get lastLine;

  List<String> get log;

  void Function(String line)? get onLine;
  set onLine(void Function(String line)? value);

  void Function(String line)? get onTextLine;
  set onTextLine(void Function(String line)? value);

  void Function(List<int> frame)? get onRawAprsFrame;
  set onRawAprsFrame(void Function(List<int> frame)? value);

  void Function()? get onClosed;
  set onClosed(void Function()? value);

  void Function()? get onSessionEnded;
  set onSessionEnded(void Function()? value);

  void Function()? get onStateChanged;
  set onStateChanged(void Function()? value);

  Stream<String> get lines;

  Stream<String> get textLines;

  Stream<List<int>> get rawAprsFrames;

  Stream<void> get closedEvents;

  Stream<void> get sessionEndedEvents;

  bool get up;

  bool get usingUsb;

  bool get receivingAprs;

  List<String> get logs;

  Future<bool> supported();

  Future<bool> requestPermissions({bool forScan = false});

  Future<List<TncDevice>> scan({bool usbOnly = false});

  void bind(TncDevice? d);

  Future<bool> connect([TncDevice? d]);

  Future<void> disconnect({bool manual = true});

  Future<bool> restart();

  Future<void> rebootAfterAprsSave(K10AprsSnapshot snapshot);

  String? send(String raw);

  Future<void> load();

  Future<void> persistConfig();

  void dispose();
}
