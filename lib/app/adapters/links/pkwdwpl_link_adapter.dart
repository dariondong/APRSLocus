import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/devices/pkwdwpl_link.dart';
import '../../../model/device/pkwdwpl_config.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link/ports/fix_source.dart';
import '../../../domain/radio/link/ports/link_event.dart';
import '../../../domain/radio/link/ports/link_session.dart';
import '../../../domain/radio/link/ports/link_state.dart';

class PkwdwplLinkAdapter implements LinkSession, FixSource<PkwdwplFix> {
  PkwdwplLinkAdapter(this.link);

  final PkwdwplLink link;
  final ValueNotifier<LinkState> _state = ValueNotifier(LinkState.disconnected);
  final StreamController<LinkEvent> _events = StreamController.broadcast();
  final StreamController<PkwdwplFix> _fixes = StreamController.broadcast();
  final List<StreamSubscription> _subs = [];

  @override
  String get id => DeviceSources.pkwdwpl;

  @override
  ValueListenable<LinkState> get state => _state;

  @override
  Stream<LinkEvent> get events => _events.stream;

  @override
  Stream<PkwdwplFix> get fixes => _fixes.stream;

  void bind() {
    _subs.add(link.fixesStream.listen((fix) {
      _fixes.add(fix);
      _events.add(LinkFix(fix));
    }));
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
    unawaited(_fixes.close());
    _state.dispose();
  }
}
