import 'package:flutter/foundation.dart';

import '../../domain/repositories/device_links_repository.dart';
import '../view_models/view_model.dart';

enum DeviceQuickChipKind { icomLan, audio, tnc, k10, pkwdwpl, nmeaGps, box }

class DeviceQuickChipItem {
  final DeviceQuickChipKind kind;
  final String? detail;

  const DeviceQuickChipItem({
    required this.kind,
    this.detail,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceQuickChipItem &&
          other.kind == kind &&
          other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);
}

class DeviceQuickChipState {
  final List<DeviceQuickChipItem> items;

  const DeviceQuickChipState({
    this.items = const <DeviceQuickChipItem>[],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceQuickChipState && listEquals(other.items, items);

  @override
  int get hashCode => Object.hashAll(items);
}

class DeviceQuickChipViewModel extends ViewModel<DeviceQuickChipState> {
  DeviceQuickChipViewModel({required DeviceLinksRepository links})
      : this._(links);

  DeviceQuickChipViewModel._(this._links)
      : super(const DeviceQuickChipState()) {
    _links.addListener(_sync);
    _sync();
  }

  final DeviceLinksRepository _links;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final out = <DeviceQuickChipItem>[];
    if (_links.icomLanOn && _links.audio.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.icomLan,
        detail: _links.audio.icomLanLink?.phaseLabel,
      ));
    } else if (_links.audioOn && _links.audio.connected) {
      out.add(const DeviceQuickChipItem(kind: DeviceQuickChipKind.audio));
    }
    if (_links.tncOn && _links.tnc.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.tnc,
        detail: _links.tnc.device?.label,
      ));
    }
    if (_links.k10On && _links.k10.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.k10,
        detail: _links.k10.device?.label,
      ));
    }
    if (_links.pkwdwplOn && _links.pkwdwpl.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.pkwdwpl,
        detail: _links.pkwdwpl.device?.label,
      ));
    }
    if (_links.nmeaGpsOn && _links.nmeaGps.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.nmeaGps,
        detail: _links.nmeaGps.device?.label,
      ));
    }
    if (_links.box.config.enabled && _links.box.connected) {
      out.add(DeviceQuickChipItem(
        kind: DeviceQuickChipKind.box,
        detail: _links.box.device?.name,
      ));
    }
    final next = DeviceQuickChipState(
      items: List<DeviceQuickChipItem>.unmodifiable(out),
    );
    if (next == state) return;
    state = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _links.removeListener(_sync);
    super.dispose();
  }
}
