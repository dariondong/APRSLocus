import '../../data/contracts/device_directory.dart';
import '../../model/station.dart';
import '../../model/station_filter.dart';

String? _deviceNameOf(Station s, DeviceDirectory dir) {
  final d = dir.lookup(s.toCall);
  if (d == null || !d.isKnown) return null;
  return d.displayName;
}

String? _deviceClassKeyOf(Station s, DeviceDirectory dir) =>
    dir.lookup(s.toCall)?.classKey;

extension StationFilterMatcher on StationFilter {
  bool matches(Station s, {DeviceDirectory? directory}) {
    final dir = directory ?? DeviceDirectoryRegistry.current;
    switch (status) {
      case 'online':
        if (s.effectiveStatus == St.offline) return false;
        break;
      case 'moving':
        if (s.effectiveStatus != St.moving) return false;
        break;
      case 'stopped':
        if (s.effectiveStatus != St.stopped) return false;
        break;
      case 'iss':
        if (!s.isIss) return false;
        break;
    }
    if (type != 'all') {
      final tg = s.typeGroup;
      final ok = (type == 'mobile' && tg == TypeGroup.mobile) ||
          (type == 'fixed' && tg == TypeGroup.fixed) ||
          (type == 'infra' && tg == TypeGroup.infra) ||
          (type == 'wx' && tg == TypeGroup.wx);
      if (!ok) return false;
    }
    if (favoriteOnly && !s.favorite) return false;
    if (dev != 'all' && _deviceClassKeyOf(s, dir) != dev) return false;
    if (model != 'all' && (_deviceNameOf(s, dir) ?? '') != model) return false;
    if (app == 'aprslocus' && !s.isAprslocusStation) return false;
    return true;
  }
}
