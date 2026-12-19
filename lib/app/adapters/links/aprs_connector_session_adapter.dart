import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/radio/aprs/aprs_link.dart';
import '../../../domain/radio/link/ports/link_event.dart';
import '../../../domain/radio/link/ports/link_session.dart';
import '../../../domain/radio/link/ports/link_state.dart';
import '../../../domain/radio/link/ports/line_sender.dart';

class AprsConnectorSessionAdapter implements LinkSession, LineSender {
  AprsConnectorSessionAdapter(this.link, this.id);

  final AprsConnector link;

  @override
  final String id;

  final ValueNotifier<LinkState> _state = ValueNotifier(LinkState.disconnected);
  final StreamController<LinkEvent> _events = StreamController.broadcast();
  final List<StreamSubscription> _subs = [];

  @override
  ValueListenable<LinkState> get state => _state;

  @override
  Stream<LinkEvent> get events => _events.stream;

  void bind() {
    _subs.add(link.lines.listen(
      (line) => _events.add(LinkLine(line, rf: false, source: id)),
    ));
    _subs.add(link.disconnectedEvents.listen((_) {
      _state.value = LinkState.disconnected;
      _events.add(LinkClosed(source: id));
    }));
  }

  @override
  Future<bool> connect() async {
    _state.value = LinkState.connecting;
    final ok = await link.connect();
    _state.value = ok ? LinkState.connected : LinkState.disconnected;
    return ok;
  }

  @override
  Future<void> disconnect({bool manual = true}) async {
    link.disconnect();
    _state.value = LinkState.disconnected;
  }

  @override
  String? sendLine(String raw) => link.send(raw) ? null : 'send-failed';

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    unawaited(_events.close());
    _state.dispose();
  }
}
