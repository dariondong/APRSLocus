import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:aprslocus/domain/radio/link/ports/link_event.dart';
import 'package:aprslocus/domain/radio/link/ports/link_session.dart';
import 'package:aprslocus/domain/radio/link/ports/link_state.dart';

class FakeLinkSession implements LinkSession {
  FakeLinkSession(this.id);

  @override
  final String id;

  final ValueNotifier<LinkState> _state =
      ValueNotifier(LinkState.disconnected);
  final StreamController<LinkEvent> _events = StreamController.broadcast();

  bool connectResult = true;
  int connectCalls = 0;
  int disconnectCalls = 0;
  bool? lastDisconnectManual;

  @override
  ValueListenable<LinkState> get state => _state;

  @override
  Stream<LinkEvent> get events => _events.stream;

  void emit(LinkEvent event) => _events.add(event);

  void setState(LinkState value) => _state.value = value;

  @override
  Future<bool> connect() async {
    connectCalls++;
    _state.value = LinkState.connecting;
    _state.value = connectResult ? LinkState.connected : LinkState.disconnected;
    return connectResult;
  }

  @override
  Future<void> disconnect({bool manual = true}) async {
    disconnectCalls++;
    lastDisconnectManual = manual;
    _state.value = LinkState.disconnected;
  }

  @override
  void dispose() {
    _events.close();
    _state.dispose();
  }
}
