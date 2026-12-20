import 'package:flutter/foundation.dart';

import '../../device/device_sources.dart';
import 'ports/link_state.dart';
import 'ports/link_status_read.dart';

class LinkStatusHub implements LinkStatusRead {
  LinkStatusHub({
    bool Function()? isK10ReceivingAprs,
    Set<String> Function()? enabledSources,
  })  : _isK10ReceivingAprs = isK10ReceivingAprs,
        _enabledSources = enabledSources;

  final Map<String, ValueListenable<LinkState>> _states = {};
  final bool Function()? _isK10ReceivingAprs;
  final Set<String> Function()? _enabledSources;

  void register(String src, ValueListenable<LinkState> state) {
    _states[src] = state;
  }

  @override
  bool isUp(String src) => _states[src]?.value == LinkState.connected;

  @override
  bool get anyLinkUp =>
      _states.values.any((s) => s.value == LinkState.connected);

  bool _rxSourceUp(String src) {
    if (src == DeviceSources.k10) {
      final k10Rx = _isK10ReceivingAprs;
      return k10Rx != null ? k10Rx() : isUp(DeviceSources.k10);
    }
    return isUp(src);
  }

  @override
  bool get rxActive {
    final enabled = _enabledSources?.call();
    if (enabled == null) {
      return _states.keys.any(_rxSourceUp);
    }
    return _rxSourceUp(DeviceSources.k10) || enabled.any(_rxSourceUp);
  }
}
