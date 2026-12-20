import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../../../model/device/audio_config.dart';
import '../../audio/audio_base.dart';
import '../../audio/audio_export_base.dart';
import '../../icom/icom_lan_base.dart';
import '../../tx_ptt_hook.dart';

abstract class AudioLinkContract implements Listenable {
  AudioConfig get config;
  set config(AudioConfig value);

  bool get connecting;

  bool get connected;
  set connected(bool value);

  String get status;

  String get lastDetail;
  set lastDetail(String value);

  String get lastError;
  set lastError(String value);

  String get backendName;

  bool get realtime;

  int get rxFrames;

  int get txFrames;

  int get rxBytes;

  int get txBytes;

  DateTime? get lastRxAt;

  DateTime? get lastTxAt;

  int get badFrames;

  int get droppedDuringTx;

  double get lastTxPeak;

  double get lastTxSeconds;

  int get lastTxPreamble;

  bool get lastTxClipped;

  int get txPeakPercent;

  List<String> get log;

  ValueNotifier<double> get levelNotifier;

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

  Future<bool> Function()? get onTxKey;
  set onTxKey(Future<bool> Function()? value);

  Future<void> Function()? get onTxUnkey;
  set onTxUnkey(Future<void> Function()? value);

  TxPttHook? get pttHook;
  set pttHook(TxPttHook? value);

  Stream<String> get lines;

  Stream<List<int>> get rawAprsFrames;

  Stream<void> get closedEvents;

  Stream<void> get sessionEndedEvents;

  bool get up;

  AudioTransport get transport;

  double get level;

  double get peak;

  bool get synced;

  bool get channelBusy;

  bool get transmitting;

  bool get playing;

  List<String> get logs;

  Future<bool> supported();

  Future<bool> requestPermissions();

  bool get usingIcomLan;

  IcomLanLink? get icomLanLink;

  Future<void> rebuildTransport();

  Future<bool> connect();

  Future<void> disconnect({bool manual = true});

  Future<bool> restart();

  Future<void> applyParams({bool restartIfConnected = true});

  void applyTxParams();

  String? sendTnc2(String tnc2);

  String? sendAx25(
    List<int> frame, {
    String? preview,
    bool Function()? allowed,
  });

  Future<void> stopTx();

  Future<void> dispose();

  Future<(List<String>, String?)> decodeWavFile(String path);

  Future<(List<String>, String?)> decodeWavBytes(Uint8List bytes);

  Future<(Uint8List?, String?)> encodeWavBytes(String tnc2);

  Future<AudioExportResult> exportWav(String tnc2, String filename);

  Future<String?> encodeWavFile(String path, String tnc2);

  Future<void> load();

  Future<void> save();
}
