class AprsDeviceInfo {
  final String toCall;
  final String vendor;
  final String model;

  final String cls;

  const AprsDeviceInfo({
    required this.toCall,
    required this.vendor,
    required this.model,
    required this.cls,
  });

  bool get isKnown {
    final v = vendor.toLowerCase();
    final m = model.toLowerCase();
    if (m.isEmpty) return false;
    if (m == 'unknown') return false;
    if (v == 'unknown' && m == 'experimental') return false;
    return true;
  }

  String get displayName {
    final v = vendor.trim();
    final m = model.trim();
    if (v.isEmpty) return m;
    if (m.isEmpty || v.toLowerCase() == m.toLowerCase()) return v;
    return '$v $m';
  }

  String get classKey => cls.isEmpty ? 'other' : cls;
}

class DeviceClassNames {
  static String labelOf(String cls, bool zh) {
    const zhMap = <String, String>{
      'wx': '气象站',
      'tracker': '跟踪器',
      'gadget': '小型设备',
      'rig': '车载电台',
      'ht': '手持电台',
      'app': '手机 App',
      'software': '桌面软件',
      'multiplatform': '多平台软件',
      'daemon': '后台软件',
      'service': '网络服务',
      'network': '网络硬件',
      'digi': '数字中继',
      'igate': '网关',
      'dstar': 'D-Star 电台',
      'satellite': '卫星台站',
      'other': '其它设备',
      'unknown': '未知设备',
    };
    const enMap = <String, String>{
      'wx': 'Weather',
      'tracker': 'Tracker',
      'gadget': 'Gadget',
      'rig': 'Rig',
      'ht': 'HT',
      'app': 'App',
      'software': 'Software',
      'multiplatform': 'Multi-platform',
      'daemon': 'Daemon',
      'service': 'Service',
      'network': 'Network',
      'digi': 'Digipeater',
      'igate': 'iGate',
      'dstar': 'D-Star',
      'satellite': 'Satellite',
      'other': 'Other',
      'unknown': 'Unknown',
    };
    final map = zh ? zhMap : enMap;
    return map[cls] ?? (zh ? '其它设备' : 'Other');
  }
}
