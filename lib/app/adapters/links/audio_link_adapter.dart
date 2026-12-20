import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/devices/audio_link.dart';
import '../../../model/device/audio_config.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link/ports/audio_mode_port.dart';
import '../../../domain/radio/link/ports/frame_sender.dart';
import '../../../domain/radio/link/ports/link_event.dart';
import '../../../domain/radio/link/ports/link_session.dart';
import '../../../domain/radio/link/ports/link_state.dart';

class AudioLinkAdapter implements LinkSession, FrameSender, AudioModePort {
  AudioLinkAdapter(this.link);

  final AudioLink link;
  final ValueNotifier<LinkState> _state = ValueNotifier(LinkState.disconnected);
  final StreamController<LinkEvent> _events = StreamController.broadcast();
  final List<StreamSubscription> _subs = [];

  @override
  String get id => DeviceSources.audio;

  @override
  ValueListenable<LinkState> get state => _state;

  @override
  Stream<LinkEvent> get events => _events.stream;

  @override
  int get txFrames => link.txFrames;

  @override
  int get rxFrames => link.rxFrames;

  @override
  bool get icomLanSelected => link.config.source == AudioSource.icomLan;

  @override
  bool get deviceSelected => link.config.source == AudioSource.device;

  void bind() {
    _subs.add(link.rawAprsFrames.listen(
      (f) => _add(LinkFrame(f, source: id)),
    ));
    _subs.add(link.lines.listen(
      (line) => _add(LinkLine(line, rf: true, source: id)),
    ));
    _subs.add(link.sessionEndedEvents.listen(
      (_) => _add(LinkSessionEnded(source: id)),
    ));
    _subs.add(link.closedEvents.listen((_) {
      _state.value = LinkState.disconnected;
      _add(LinkClosed(source: id));
    }));
  }

  void _add(LinkEvent event) {
    if (!_events.isClosed) _events.add(event);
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
  String? sendFrame(
    String raw, {
    bool Function()? allowed,
    void Function(bool ok)? onResult,
  }) =>
      link.sendTnc2(raw);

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
