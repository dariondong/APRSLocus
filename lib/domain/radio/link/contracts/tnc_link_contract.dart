import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../model/device/tnc_config.dart';
import '../../tnc/tnc_base.dart';

abstract class TncLinkContract implements Listenable {
  TncConfig get config;

  TncDevice? get device;
  set device(TncDevice? value);

  List<TncDevice> get devices;

  bool get connecting;

  bool get connected;
  set connected(bool value);

  String get status;

  String get lastDetail;
  set lastDetail(String value);

  int get rxFrames;

  int get txFrames;

  int get rxBytes;

  int get txBytes;

  DateTime? get lastRxAt;

  DateTime? get lastTxAt;

  String get lastError;
  set lastError(String value);

  int get txErrors;

  String get lastTxError;

  int get txAckedBytes;

  DateTime? get lastTxAckAt;

  List<String> get log;

  void Function(String line)? get onLine;
  set onLine(void Function(String line)? value);

  void Function(List<int> frame)? get onRawAprsFrame;
  set onRawAprsFrame(void Function(List<int> frame)? value);

  void Function()? get onClosed;
  set onClosed(void Function()? value);

  void Function()? get onSessionEnded;
  set onSessionEnded(void Function()? value);

  void Function()? get onStateChanged;
  set onStateChanged(void Function()? value);

  Stream<String> get lines;

  Stream<List<int>> get rawAprsFrames;

  Stream<void> get closedEvents;

  Stream<void> get sessionEndedEvents;

  bool get up;

  bool get supportsTx;

  List<String> get logs;

  Future<bool> supported();

  Future<bool> requestPermissions();

  Future<List<TncDevice>> scan();

  void bind(TncDevice? d);

  Future<bool> connect([TncDevice? d]);

  Future<void> disconnect({bool manual = true});

  String? sendTnc2(String tnc2);

  String? sendAx25(List<int> frame);

  Future<int> sendInitString();

  Future<String?> txSelfTest(
    String fullCall,
    String path, {
    Duration settle = const Duration(milliseconds: 800),
  });

  void applyKiss();

  void sendKissCommand(int cmd, [int? value]);

  void kissReturn();

  Future<bool> restart();

  Future<void> load();

  Future<void> persistConfig();

  void dispose();
}
