import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../model/device/nmea_gps_config.dart';
import '../../../../model/nmea_fix.dart';
import '../../tnc/tnc_base.dart';

abstract class NmeaGpsLinkContract implements Listenable {
  NmeaGpsConfig get config;

  TncDevice? get device;
  set device(TncDevice? value);

  List<TncDevice> get devices;

  bool get connecting;

  bool get connected;
  set connected(bool value);

  DateTime? get connectedAt;

  String get status;

  String get lastDetail;
  set lastDetail(String value);

  String get lastError;
  set lastError(String value);

  int get rxBytes;

  int get rxFrames;

  int get fixes;

  int get rejected;

  int get checksumMismatches;

  int get ignored;

  int get noFixYet;

  DateTime? get lastLineAt;

  DateTime? get lastFixAt;

  NmeaFix? get lastFix;

  int get frameOverflows;

  List<String> get log;

  void Function(NmeaFix fix)? get onFix;
  set onFix(void Function(NmeaFix fix)? value);

  void Function()? get onClosed;
  set onClosed(void Function()? value);

  void Function()? get onStateChanged;
  set onStateChanged(void Function()? value);

  Stream<NmeaFix> get fixesStream;

  Stream<void> get closedEvents;

  bool get up;

  bool get fresh;

  bool get silent;

  bool get waitingFix;

  int? get satellites;

  double? get hdop;

  double? get accuracyM;

  String get fixType;

  void heartbeat();

  List<String> get logs;

  Future<bool> supported();

  Future<bool> requestPermissions();

  Future<List<TncDevice>> scan();

  void bind(TncDevice? d);

  Future<bool> connect([TncDevice? d]);

  Future<void> disconnect({bool manual = true});

  Future<bool> restart();

  String? send(String raw);

  Future<void> load();

  Future<void> persistConfig();

  void dispose();
}
