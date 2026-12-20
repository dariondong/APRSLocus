import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../model/device/box_config.dart';
import '../../tnc/tnc_base.dart';

abstract class BoxLinkContract implements Listenable {
  BoxConfig get config;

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

  Map<String, String> get cfg;

  DateTime? get cfgAt;

  int get cfgLines;

  int get txCount;

  int get beaconCount;

  int get rxMsgCount;

  int get ackCount;

  int get errCount;

  String get lastEvent;

  DateTime? get lastEventAt;

  int get rxLines;

  int get rxBytes;

  int get txCmds;

  DateTime? get lastRxAt;

  int get lineOverflows;

  List<String> get log;

  void Function()? get onClosed;
  set onClosed(void Function()? value);

  void Function()? get onStateChanged;
  set onStateChanged(void Function()? value);

  void Function(String kind, String text)? get onEvent;
  set onEvent(void Function(String kind, String text)? value);

  Stream<({String kind, String text})> get events;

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

  void handleLine(String line);

  bool send(String cmd);

  bool readCfg();

  bool setCfg(String key, String value);

  bool beacon();

  bool sendStatusPacket();

  bool reconnectNet();

  bool rebootBox();

  bool clearStations();

  bool selfTest();

  bool say(String text);

  bool feedPos({
    required double lat,
    required double lon,
    double? altM,
    double? speedMps,
    double? courseDeg,
  });

  bool clearPos();

  bool pushApp({
    required bool fix,
    required bool isUp,
    required int unread,
    double? speedKmh,
    double? courseDeg,
    double? altM,
  });

  bool pushTel({
    int? hr,
    int? bat,
    double? tripKm,
    double? odoKm,
    int? nextSec,
    int? ivalSec,
    int? steps,
    double? accM,
    bool? guard,
  });

  bool pushNear(List<BoxNearRow> rows);

  Future<void> load();

  Future<void> persistConfig();

  void dispose();
}
