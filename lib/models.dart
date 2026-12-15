import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';
import 'device/aprs_device.dart';

enum St { online, moving, stopped, emergency, offline }

class Station {
  final String call;
  String symbol;
  String symbolTable;
  final String alias;
  double lat, lng;
  double? alt;
  double? speed, course;
  String? comment;
  DateTime lastHeard;
  St status;
  List<TrackPt> track;
  String? wx;
  Map<String, String>? fmo;
  Map<String, String>? aprslocus;
  String? path;
  String? toCall;

  String? statusText;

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
  bool favorite;
  bool manual;

  bool remote;

  String? heardVia;
  List<TelemetryPt> telemetry;

  Station({
    required this.call,
    required this.symbol,
    this.symbolTable = '/',
    this.alias = '',
    required this.lat,
    required this.lng,
    this.alt,
    this.speed,
    this.course,
    this.comment,
    required this.lastHeard,
    this.status = St.online,
    this.track = const [],
    this.telemetry = const [],
    this.wx,
    this.fmo,
    this.aprslocus,
    this.path,
    this.toCall,
    this.statusText,
    this.favorite = false,
    this.manual = false,
    this.remote = false,
    this.heardVia,
  });

  String get lastSeen {
    final d = DateTime.now().difference(lastHeard);
    if (d.inSeconds < 60) return '${d.inSeconds}秒前';
    if (d.inMinutes < 60) return '${d.inMinutes}分前';
    if (d.inHours < 24) return '${d.inHours}小时前';
    if (d.inDays < 7) return '${d.inDays}天前';
    return '${lastHeard.year}-${lastHeard.month.toString().padLeft(2, '0')}';
  }

  static int onlineWindowSec = 300;

  St get effectiveStatus {
    final d = DateTime.now().difference(lastHeard);
    if (d.inSeconds >= onlineWindowSec) return St.offline;
    if (status == St.moving) return St.moving;
    if (status == St.stopped) return St.stopped;
    return St.online;
  }

  bool get isIss {
    final c = baseCall.toUpperCase();
    if (c == 'RS0ISS' || c == 'NA1SS' || c == 'OR4ISS') return true;
    return (comment ?? '').toUpperCase().contains('ARISS') ||
        alias.toUpperCase().contains('ARISS');
  }

  String get baseCall =>
      call.contains('-') ? call.substring(0, call.indexOf('-')) : call;

  String get speedStr =>
      speed != null ? '${speed!.toStringAsFixed(0)} km/h' : '--';
  String get altStr => alt != null ? '${alt!.toStringAsFixed(0)} m' : '--';
  String get posStr => '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  String get grid => maidenhead(lat, lng);
  IconData get icon => AprsSym.icon(symbol);
  String get typeName => AprsSym.name(symbol);
  Color get color => statusColor(status);

  static const aprslocusToCalls = {'APALOC', 'APRSLOCUS', 'APOLOCUS'};

  bool get isAprslocusStation =>
      aprslocusToCalls.contains((toCall ?? '').toUpperCase()) ||
      (aprslocus?.containsKey('软件') ?? false) ||
      (comment?.toLowerCase().contains('aprslocus') ?? false) ||
      call.toUpperCase().contains('APRSLOCUS');

  double distKm(double flat, double flng) => haversine(lat, lng, flat, flng);

  double bearingFrom(double flat, double flng) {
    final phi1 = flat * math.pi / 180;
    final phi2 = lat * math.pi / 180;
    final dLng = (lng - flng) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(phi2);
    final x =
        math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLng);
    final brg = math.atan2(y, x) * 180 / math.pi;
    return (brg + 360) % 360;
  }

  String bearingStr(double? flat, double? flng) {
    if (flat == null || flng == null) return '--';
    return '${bearingFrom(flat, flng).toStringAsFixed(0)}°';
  }

  TypeGroup get typeGroup {
    final hasFmoData = (fmo != null && fmo!.isNotEmpty);
    final isFmoSymbol =
        symbol == 'i' || (symbolTable == '\\' && symbol == 'I');
    if (hasFmoData || isFmoSymbol) return TypeGroup.fmo;
    switch (symbol) {
      case '>':
      case '<':
      case 'c':
      case 'k':
      case 'x':
        return TypeGroup.mobile;
      case '!':
      case '/':
      case '_':
        return TypeGroup.fixed;
      case 'R':
      case '#':
        return TypeGroup.infra;
      case 'W':
      case 'w':
        return TypeGroup.wx;
      default:
        return TypeGroup.other;
    }
  }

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

enum TypeGroup { mobile, fixed, infra, wx, fmo, other }

TypeGroup? typeGroupByName(String name) {
  for (final g in TypeGroup.values) {
    if (g.name == name) return g;
  }
  return null;
}

class StationFilter {
  final String status;
  final String type;
  final String app;
  final String dev;
  final String model;
  final bool favoriteOnly;

  const StationFilter({
    this.status = 'all',
    this.type = 'all',
    this.app = 'all',
    this.dev = 'all',
    this.model = 'all',
    this.favoriteOnly = false,
  });

  bool get isEmpty =>
      status == 'all' &&
      type == 'all' &&
      app == 'all' &&
      dev == 'all' &&
      model == 'all' &&
      !favoriteOnly;

  String get key =>
      '$status|$type|$app|$dev|$model|fav${favoriteOnly ? 1 : 0}';

  Map<String, dynamic> toJson() => {
        'status': status,
        'type': type,
        'app': app,
        'dev': dev,
        'model': model,
        'favoriteOnly': favoriteOnly,
      };

  static const List<String> statusValues = [
    'all',
    'online',
    'moving',
    'stopped',
    'iss',
  ];
  static const List<String> typeValues = [
    'all',
    'mobile',
    'fixed',
    'infra',
    'wx',
  ];
  static const List<String> appValues = ['all', 'aprslocus'];

  static StationFilter fromJson(Object? raw) {
    if (raw is! Map) return const StationFilter();
    String pick(String k, List<String> allowed) {
      final v = raw[k];
      return v is String && allowed.contains(v) ? v : 'all';
    }

    final fav = raw['favoriteOnly'];
    final dev = raw['dev'];
    final model = raw['model'];
    return StationFilter(
      status: pick('status', statusValues),
      type: pick('type', typeValues),
      app: pick('app', appValues),
      dev: dev is String ? dev : 'all',
      model: model is String ? model : 'all',
      favoriteOnly: fav is bool ? fav : false,
    );
  }

  StationFilter copyWith({
    String? status,
    String? type,
    String? app,
    String? dev,
    String? model,
    bool? favoriteOnly,
  }) =>
      StationFilter(
        status: status ?? this.status,
        type: type ?? this.type,
        app: app ?? this.app,
        dev: dev ?? this.dev,
        model: model ?? this.model,
        favoriteOnly: favoriteOnly ?? this.favoriteOnly,
      );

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
    if (dev != 'all' && s.deviceClassKey != dev) return false;
    if (model != 'all' && (s.deviceName ?? '') != model) return false;
    if (app == 'aprslocus' && !s.isAprslocusStation) return false;
    return true;
  }
}

class TrackPt {
  final double lat, lng;
  final DateTime time;
  const TrackPt(this.lat, this.lng, this.time);
}

class TelemetryPt {
  final DateTime time;
  final double? speed;
  final double? alt;
  const TelemetryPt(this.time, {this.speed, this.alt});
}

enum K10MessageTx { queued, accepted, unconfirmed }

class AprsMsg {
  final String from, to, text;
  final DateTime time;
  final bool sent;
  final String? id;
  final String? groupId;
  final bool system;
  bool acked;
  K10MessageTx? k10Tx;

  int tries;

  final String? sentAs;

  final String? type;

  final double? lat;
  final double? lng;

  final String? stationCall;

  bool get translated => sentAs != null && sentAs!.isNotEmpty && sentAs != text;

  AprsMsg(
    this.from,
    this.to,
    this.text,
    this.time, {
    this.sent = false,
    this.id,
    this.acked = false,
    this.k10Tx,
    this.tries = 0,
    this.groupId,
    this.system = false,
    this.sentAs,
    this.type,
    this.lat,
    this.lng,
    this.stationCall,
  });

  Map<String, dynamic> toJson() => {
    'from': from,
    'to': to,
    'text': text,
    'time': time.millisecondsSinceEpoch,
    'sent': sent,
    'id': id,
    'acked': acked,
    if (k10Tx != null) 'k10Tx': k10Tx!.name,
    if (tries > 0) 'tries': tries,
    if (groupId != null) 'groupId': groupId,
    if (system) 'system': system,
    if (sentAs != null) 'sentAs': sentAs,
    if (type != null) 'type': type,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (stationCall != null) 'stationCall': stationCall,
  };

  factory AprsMsg.fromJson(Map<String, dynamic> j) => AprsMsg(
    j['from'] as String,
    j['to'] as String,
    j['text'] as String,
    DateTime.fromMillisecondsSinceEpoch(j['time'] as int),
    sent: j['sent'] as bool? ?? false,
    id: j['id'] as String?,
    acked: j['acked'] as bool? ?? false,
    k10Tx: switch (j['k10Tx']) {
      'queued' || 'unconfirmed' => K10MessageTx.unconfirmed,
      'accepted' => K10MessageTx.accepted,
      _ => null,
    },
    tries: (j['tries'] as num?)?.toInt() ?? 0,
    groupId: j['groupId'] as String?,
    system: j['system'] as bool? ?? false,
    sentAs: j['sentAs'] as String?,
    type: j['type'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    stationCall: j['stationCall'] as String?,
  );
}

enum GroupMemberStatus { pending, joined, declined, left, timeout, blocked }

class ChatGroup {
  final String id;
  String name;
  final String groupCall;
  final String owner;
  final DateTime createdAt;

  final Map<String, GroupMemberStatus> memberStatus;

  final Set<String> activeMembers;

  final Set<String> blockedMembers;

  ChatGroup({
    required this.id,
    required this.name,
    required this.groupCall,
    required this.owner,
    DateTime? createdAt,
    Map<String, GroupMemberStatus>? memberStatus,
    Set<String>? activeMembers,
    Set<String>? blockedMembers,
  }) : createdAt = createdAt ?? DateTime.now(),
       memberStatus = memberStatus ?? {},
       activeMembers = activeMembers ?? {},
       blockedMembers = blockedMembers ?? {};

  Set<String> get allMemberCalls => {...memberStatus.keys, ...activeMembers};

  Set<String> get confirmedMembers => {
    ...memberStatus.entries
        .where(
          (e) =>
              e.value == GroupMemberStatus.joined ||
              e.value == GroupMemberStatus.pending,
        )
        .map((e) => e.key),
    ...activeMembers,
  };

  Set<String> get recipients => {
    ...memberStatus.entries
        .where((e) => e.value == GroupMemberStatus.joined)
        .map((e) => e.key),
    ...activeMembers,
  }.where((m) => !blockedMembers.contains(m)).toSet();

  bool isOwner(String call) => call.toUpperCase() == owner.toUpperCase();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'groupCall': groupCall,
    'owner': owner,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'memberStatus': memberStatus.map((k, v) => MapEntry(k, v.index)),
    'activeMembers': activeMembers.toList(),
    'blockedMembers': blockedMembers.toList(),
  };

  factory ChatGroup.fromJson(Map<String, dynamic> j) => ChatGroup(
    id: j['id'] as String,
    name: j['name'] as String,
    groupCall: j['groupCall'] as String,
    owner: j['owner'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(j['createdAt'] as int),
    memberStatus:
        (j['memberStatus'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, GroupMemberStatus.values[v as int]),
        ) ??
        {},
    activeMembers: Set<String>.from(j['activeMembers'] as List? ?? []),
    blockedMembers: Set<String>.from(j['blockedMembers'] as List? ?? []),
  );
}

class Packet {
  final String raw, src, dest, type;
  final DateTime time;
  final String? info;

  final String source;
  Packet(this.raw, this.src, this.dest, this.type, this.time,
      {this.info, this.source = 'local'});
}

enum LogLevel { debug, info, warn, error }

class LogEntry {
  final DateTime time;
  final LogLevel level;
  final String source;
  final String message;
  const LogEntry(this.time, this.level, this.source, this.message);
}

String logLevelName(LogLevel l) {
  switch (l) {
    case LogLevel.debug:
      return '调试';
    case LogLevel.info:
      return '信息';
    case LogLevel.warn:
      return '警告';
    case LogLevel.error:
      return '错误';
  }
}

Color logLevelColor(LogLevel l) {
  switch (l) {
    case LogLevel.debug:
      return C.grey;
    case LogLevel.info:
      return C.blue;
    case LogLevel.warn:
      return C.yellow;
    case LogLevel.error:
      return C.red;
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

class AprsSym {
  static const _map = <String, (IconData, String)>{
    '>': (Icons.directions_car_rounded, '汽车'),
    '!': (Icons.account_balance_rounded, '警局'),
    '"': (Icons.person_rounded, '人'),
    '#': (Icons.cast_connected_rounded, '数字中继'),
    '\$': (Icons.call_rounded, '电话'),
    '%': (Icons.router_rounded, 'DX 集群'),
    '&': (Icons.satellite_alt_rounded, 'HF 网关'),
    "'": (Icons.airplanemode_active_rounded, '小型飞机'),
    '(': (Icons.satellite_alt_rounded, '移动卫星'),
    ')': (Icons.accessible_rounded, '残障'),
    '*': (Icons.snowshoeing_rounded, '雪地摩托'),
    '+': (Icons.medical_services_rounded, '红十字'),
    ',': (Icons.volunteer_activism_rounded, '童子军'),
    '-': (Icons.home_rounded, '房屋'),
    '.': (Icons.close_rounded, '红叉'),
    '/': (Icons.circle_rounded, '红点'),
    ':': (Icons.local_fire_department_rounded, '火警'),
    ';': (Icons.park_rounded, '露营'),
    '<': (Icons.two_wheeler_rounded, '摩托'),
    '=': (Icons.train_rounded, '火车'),
    '?': (Icons.dns_rounded, '文件服务器'),
    '@': (Icons.cyclone_rounded, '飓风'),
    '[': (Icons.man_rounded, '人'),
    '\\': (Icons.change_history_rounded, 'DF 三角'),
    ']': (Icons.local_post_office_rounded, '邮局'),
    '^': (Icons.flight_rounded, '大型飞机'),
    '_': (Icons.cloud_rounded, '气象站'),
    '`': (Icons.satellite_alt_rounded, '卫星天线'),
    'a': (Icons.local_hospital_rounded, '救护车'),
    'b': (Icons.directions_bike_rounded, '自行车'),
    'c': (Icons.sports_esports_rounded, '指挥中心'),
    'd': (Icons.local_fire_department_rounded, '消防站'),
    'e': (Icons.pets_rounded, '骑马'),
    'f': (Icons.fire_truck_rounded, '消防车'),
    'g': (Icons.flight_rounded, '滑翔机'),
    'h': (Icons.local_hospital_rounded, '医院'),
    'i': (Icons.radio_rounded, 'FMO 台站'),
    'j': (Icons.directions_car_rounded, '吉普'),
    'k': (Icons.local_shipping_rounded, '卡车'),
    'l': (Icons.laptop_rounded, '笔记本'),
    'm': (Icons.cell_tower_rounded, 'Mic-E 中继'),
    'n': (Icons.track_changes_rounded, '节点'),
    'o': (Icons.apartment_rounded, '应急中心'),
    'p': (Icons.pets_rounded, '狗'),
    'q': (Icons.grid_4x4_rounded, '网格'),
    'r': (Icons.cell_tower_rounded, '中继塔'),
    's': (Icons.directions_boat_rounded, '船'),
    't': (Icons.local_shipping_rounded, '卡车停靠站'),
    'u': (Icons.local_shipping_rounded, '半挂车'),
    'v': (Icons.airport_shuttle_rounded, '面包车'),
    'w': (Icons.water_drop_rounded, '供水站'),
    'x': (Icons.terminal_rounded, 'X/Unix'),
    'y': (Icons.cell_tower_rounded, '八木天线屋'),
    'z': (Icons.emergency_rounded, '避难所'),
    'R': (Icons.airport_shuttle_rounded, '房车'),
    'W': (Icons.cloud_rounded, '气象台'),
    'O': (Icons.radio_rounded, '气球'),
    'U': (Icons.directions_bus_rounded, '公交'),
    'T': (Icons.videocam_rounded, 'SSTV'),
    'S': (Icons.rocket_launch_rounded, '航天飞机'),
    'P': (Icons.local_police_rounded, '警车'),
    'Y': (Icons.sailing_rounded, '帆船'),
  };

  static IconData icon(String sym) => _map[sym]?.$1 ?? Icons.place_rounded;
  static String name(String sym) => _map[sym]?.$2 ?? '未知($sym)';

  static bool isValidSymbol(String table, String sym) {
    if (table.isEmpty || sym.isEmpty) return false;
    final t = table.codeUnitAt(0);
    final c = sym.codeUnitAt(0);
    final okTable =
        t == 0x2f ||
        t == 0x5c ||
        (t >= 0x30 && t <= 0x39) ||
        (t >= 0x41 && t <= 0x5a);
    return okTable && c >= 0x21 && c <= 0x7e;
  }

  static String? iconAsset(String table, String sym) {
    if (!isValidSymbol(table, sym)) return null;
    final t = table.codeUnitAt(0);
    final c = sym.codeUnitAt(0);
    final name = '${t.toRadixString(16)}${c.toRadixString(16)}.png';
    return 'assets/aprs_syms/$name';
  }
}

String maidenhead(double lat, double lng, [int precision = 6]) {
  var lngW = lng;
  if (lngW < -180) lngW += 360;
  if (lngW > 180) lngW -= 360;
  final buf = StringBuffer();
  buf.writeCharCode(65 + ((lngW + 180) / 20).floor().clamp(0, 17));
  buf.writeCharCode(65 + ((lat + 90) / 10).floor().clamp(0, 17));
  if (precision >= 4) {
    buf.writeCharCode(48 + (((lngW + 180) % 20) / 2).floor());
    buf.writeCharCode(48 + ((lat + 90) % 10).floor());
  }
  if (precision >= 6) {
    buf.writeCharCode(97 + (((lngW + 180) % 2) * 12).floor());
    buf.writeCharCode(97 + (((lat + 90) % 1) * 24).floor());
  }
  if (precision >= 8) {
    buf.writeCharCode(48 + ((((lngW + 180) % (1 / 12)) * 240).floor() % 10));
    buf.writeCharCode(48 + ((((lat + 90) % (1 / 24)) * 480).floor() % 10));
  }
  return buf.toString();
}

double haversine(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _rad(double deg) => deg * math.pi / 180.0;
