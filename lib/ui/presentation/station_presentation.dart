import 'package:flutter/material.dart';

import '../../data/sources/device_registry.dart';
import '../../model/device/device_info.dart';
import '../../model/station.dart';
import '../theme/theme.dart';
import 'symbol_presentation.dart';

extension StationPresentation on Station {
  AprsDeviceInfo? get device => AprsDevice.instance.lookup(toCall);

  String? get deviceName {
    final d = device;
    if (d == null || !d.isKnown) return null;
    return d.displayName;
  }

  String? get deviceClassKey => device?.classKey;

  String deviceClassLabel(BuildContext context) {
    final k = deviceClassKey;
    if (k == null) return '';
    final zh = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'zh') ==
        'zh';
    return DeviceClassNames.labelOf(k, zh);
  }

  IconData get icon => aprsSymIcon(symbol);

  String get typeName => aprsSymName(symbol);

  Color get color => statusColor(status);

  String get typeGroupName {
    switch (typeGroup) {
      case TypeGroup.mobile:
        return '移动';
      case TypeGroup.fixed:
        return '固定';
      case TypeGroup.infra:
        return '中继';
      case TypeGroup.wx:
        return '气象';
      case TypeGroup.fmo:
        return 'FMO';
      case TypeGroup.other:
        return '其他';
    }
  }
}

Color statusColor(St st) {
  switch (st) {
    case St.online:
      return C.green;
    case St.moving:
      return C.blue;
    case St.stopped:
      return C.yellow;
    case St.emergency:
      return C.red;
    case St.offline:
      return C.grey;
  }
}

String statusLabel(St st) {
  switch (st) {
    case St.online:
      return '在线';
    case St.moving:
      return '移动';
    case St.stopped:
      return '静止';
    case St.emergency:
      return '在线';
    case St.offline:
      return '离线';
  }
}
