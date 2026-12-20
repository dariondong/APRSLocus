import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/devices/box_link.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link/ports/link_event.dart';
import '../../../domain/radio/link/ports/link_session.dart';
import '../../../domain/radio/link/ports/link_state.dart';

class BoxLinkAdapter implements LinkSession {
  BoxLinkAdapter(this.link);

  final BoxLink link;
  final ValueNotifier<LinkState> _state = ValueNotifier(LinkState.disconnected);
  final StreamController<LinkEvent> _events = StreamController.broadcast();
  final List<StreamSubscription> _subs = [];

  @override
  String get id => DeviceSources.box;

  @override
  ValueListenable<LinkState> get state => _state;

  @override
  Stream<LinkEvent> get events => _events.stream;

  void adopt(bool up) {
    _state.value = up ? LinkState.connected : LinkState.disconnected;
  }

  void bind() {
    _subs.add(link.closedEvents.listen((_) {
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
  Future<void> disconnect({bool manual = true}) =>
      link.disconnect(manual: manual);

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
