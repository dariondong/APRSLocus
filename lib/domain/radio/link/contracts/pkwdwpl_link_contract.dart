import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../model/device/pkwdwpl_config.dart';
import '../../tnc/tnc_base.dart';

abstract class PkwdwplLinkContract implements Listenable {
  PkwdwplConfig get config;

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
  set rxFrames(int value);

  int get rxBytes;

  DateTime? get lastRxAt;

  int get checksumMismatches;

  int get rejected;

  int get ignoredLines;

  int get frameOverflows;

  List<String> get log;

  void Function(PkwdwplFix fix)? get onFix;
  set onFix(void Function(PkwdwplFix fix)? value);

  void Function()? get onClosed;
  set onClosed(void Function()? value);

  void Function()? get onStateChanged;
  set onStateChanged(void Function()? value);

  Stream<PkwdwplFix> get fixesStream;

  Stream<void> get closedEvents;

  bool get up;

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
