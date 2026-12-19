import 'package:flutter/foundation.dart';

import 'ports/link_state.dart';
import 'ports/link_status_read.dart';

class LinkStatusHub implements LinkStatusRead {
  final Map<String, ValueListenable<LinkState>> _states = {};

  void register(String src, ValueListenable<LinkState> state) {
    _states[src] = state;
  }

  @override
  bool isUp(String src) =>
      _states[src]?.value == LinkState.connected;

  @override
  bool get anyLinkUp =>
      _states.values.any((s) => s.value == LinkState.connected);

  @override
  bool get rxActive => _states.values.any((s) => s.value == LinkState.connected);
}
