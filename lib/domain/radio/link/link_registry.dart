import 'dart:async';

import 'link_status_hub.dart';
import 'ports/link_event.dart';
import 'ports/link_session.dart';
import 'ports/link_status_read.dart';

class LinkRegistry implements LinkStatusRead {
  LinkRegistry({LinkStatusHub? hub}) : hub = hub ?? LinkStatusHub();

  final LinkStatusHub hub;
  final Map<String, LinkSession> _sessions = {};
  final List<StreamSubscription<LinkEvent>> _subs = [];
  final StreamController<LinkEvent> _events = StreamController.broadcast();

  Stream<LinkEvent> get events => _events.stream;

  Iterable<String> get ids => _sessions.keys;

  LinkSession? operator [](String id) => _sessions[id];

  void register(LinkSession session) {
    _sessions[session.id] = session;
    hub.register(session.id, session.state);
    _subs.add(
      session.events.listen((event) {
        if (!_events.isClosed) _events.add(event);
      }),
    );
  }

  @override
  bool isUp(String src) => hub.isUp(src);

  @override
  bool get anyLinkUp => hub.anyLinkUp;

  @override
  bool get rxActive => hub.rxActive;

  Future<void> disconnectAll({bool manual = true}) async {
    for (final session in _sessions.values) {
      await session.disconnect(manual: manual);
    }
  }

  void dispose() {
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    _subs.clear();
    for (final session in _sessions.values) {
      session.dispose();
    }
    _sessions.clear();
    unawaited(_events.close());
  }
}
