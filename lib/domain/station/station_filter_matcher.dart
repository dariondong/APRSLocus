import '../../data/sources/device_registry.dart';
import '../../model/device/device_info.dart';
import '../../model/station.dart';
import '../../model/station_filter.dart';

String? _deviceNameOf(Station s) {
  final d = AprsDevice.instance.lookup(s.toCall);
  if (d == null || !d.isKnown) return null;
  return d.displayName;
}

String? _deviceClassKeyOf(Station s) =>
    AprsDevice.instance.lookup(s.toCall)?.classKey;

extension StationFilterMatcher on StationFilter {
  bool matches(Station s) {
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
    if (dev != 'all' && _deviceClassKeyOf(s) != dev) return false;
    if (model != 'all' && (_deviceNameOf(s) ?? '') != model) return false;
    if (app == 'aprslocus' && !s.isAprslocusStation) return false;
    return true;
  }
}
