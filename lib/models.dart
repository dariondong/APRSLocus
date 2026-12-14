import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';
import 'aprs_device.dart';

enum St { online, moving, stopped, emergency, offline }

class Station {
  final String call;
  String symbol;
  String symbolTable; // APRS 符号表字符（默认 '/'）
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
  Map<String, String>? aprslocus; // APRSlocus 专属信息（版本等）
  String? path; // 最近一次数据包的转发路径（如 WIDE1-1,WIDE2-1）
  String? toCall; // 目的呼号（APxxxx），官方 tocalls 设备识别的依据

  /// 最近一次**独立状态报文**（DTI `>`）的文本，不含开头那个 `>`。
  ///
  /// 与 [comment] 是两回事，必须分开存：
  ///   * [comment] 跟在**位置报文**里 —— 中继台常在那里写频点
  ///     （`70cm MMDVM Voice (DMR) 439.75500MHz -5.0000MHz`）；
  ///   * 这里是**独立一帧**的状态报文 —— 常写设备来源
  ///     （`Powered by W0CHP-PiStar-Dash`）。
  /// 两者来源不同、更新时机也不同，混进一个字段会互相覆盖。
  ///
  /// 此前这类文本**根本没有落点**：解析出来只进数据包页的原文，台站详情里看不到，
  /// 因为 Station 上没有对应字段。只有 APRSlocus 自己的状态包（取版本/平台）与
  /// 路径含 APFMO 的那种会被结构化提取，其余一律丢弃。
  String? statusText;

  /// 目的呼号对应的设备（未识别/未加载返回 null）
  AprsDeviceInfo? get device => AprsDevice.instance.lookup(toCall);

  /// 识别出的设备展示名（无有效识别时为 null）
  String? get deviceName {
    final d = device;
    if (d == null || !d.isKnown) return null;
    return d.displayName;
  }

  /// 设备类别 key（wx/tracker/rig/ht/app/software/igate/…，无类别归 other）
  String? get deviceClassKey => device?.classKey;

  /// 设备类别中文/英文展示名（跟随界面语言）
  String deviceClassLabel(BuildContext context) {
    final k = deviceClassKey;
    if (k == null) return '';
    final zh = (Localizations.maybeLocaleOf(context)?.languageCode ?? 'zh') ==
        'zh';
    return DeviceClassNames.labelOf(k, zh);
  }
  bool favorite;
  bool manual; // 手动添加的联系人

  /// 这条记录是**别的服务器替我们听到的**（目前只有 APRSNETCN 的 24 小时
  /// 台站接口）。不是本地链路的收包结果，所以：
  ///   * 不参与收包速率/过滤器的统计；
  ///   * 详情页标出来源，用户才知道「这个我没收到过」；
  ///   * 本地一旦真的收到同呼号报文，仍由 [_upsertStation] 正常更新它。
  bool remote;

  /// 最后一条报文从哪条链路进来，取 AppState 的 `src*` 常量：
  /// `aprsis` / `acn` / `tnc` / `audio` / `pkwdwpl`。
  ///
  /// 与 [remote] 是两件事：`remote` 是「我们根本没收到，是 24 小时台站接口
  /// 补进来的」，这里记的是收到它的那条链路。旧数据里没有这一项，为 null。
  String? heardVia;
  /// 速度/高度遥测历史（内存态，与 track 一致不持久化）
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

  /// 在线判定时长（秒）：最后上报距今 ≥ 该值即判为离线。
  ///
  /// 由 `AppState` 按用户设置写入（见 `setOnlineWindowMin`）。
  /// 这里用静态字段而不是构造参数，是因为 `effectiveStatus` 必须在
  /// **没有 BuildContext / AppState** 的场合也能正确判定——例如地图的
  /// CustomPainter 在逐点绘制时拿不到任何 widget 上下文。若改由调用方传参，
  /// 很容易漏传，出现「列表已显示离线、地图圆点还是在线」的不一致。
  static int onlineWindowSec = 300;

  /// 有效状态：在 [onlineWindowSec] 内上报过即为在线（保留移动/静止），否则离线。
  St get effectiveStatus {
    final d = DateTime.now().difference(lastHeard);
    if (d.inSeconds >= onlineWindowSec) return St.offline;
    // 窗口内：保留移动/静止；原本在线/其他归为在线
    if (status == St.moving) return St.moving;
    if (status == St.stopped) return St.stopped;
    return St.online;
  }

  /// 是否国际空间站（ISS / ARISS）台站。
  /// ISS 使用固定呼号：RS0ISS（俄罗斯段，最常见的 ISS 中继/信标）、
  /// NA1SS（美国段）、OR4ISS（ARISS 教育通联）。
  bool get isIss {
    final c = baseCall.toUpperCase();
    if (c == 'RS0ISS' || c == 'NA1SS' || c == 'OR4ISS') return true;
    // 部分网关以 ISS 字样转发（如 ISS-FAN / ARISS 对象台）
    return (comment ?? '').toUpperCase().contains('ARISS') ||
        alias.toUpperCase().contains('ARISS');
  }

  /// 基础呼号（去掉 -SSID 后缀）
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

  /// APRSlocus 本应用官方注册的 tocall（数据包路径首段）。
  /// 自 v1.6.80 起位置包备注里**不再包含** "APRSlocus"（版本号已移到状态包，
  /// 且备注默认留空），所以**不能只靠备注判定**，否则筛选/统计会全部落空。
  static const aprslocusToCalls = {'APALOC', 'APRSLOCUS', 'APOLOCUS'};

  /// 是否为 APRSlocus 同款软件台站。
  ///
  /// 判定信号（任一命中即可），按可靠性排序：
  ///  ① [toCall] —— 报文路径首段的官方标识（APALOC），最可靠，已持久化
  ///  ② [aprslocus] —— 状态包/位置包解析出的 APRSlocus 专属信息（已持久化）
  ///  ③ 备注/呼号关键字 —— 兼容旧版本报文
  bool get isAprslocusStation =>
      aprslocusToCalls.contains((toCall ?? '').toUpperCase()) ||
      (aprslocus?.containsKey('软件') ?? false) ||
      (comment?.toLowerCase().contains('aprslocus') ?? false) ||
      call.toUpperCase().contains('APRSLOCUS');

  /// 距离（公里）
  double distKm(double flat, double flng) => haversine(lat, lng, flat, flng);

  /// 从 (flat,flng) 看向本台的方位角（0-360°）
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

  /// 类型分组（用于筛选）——基于业务字段而非图标
  /// FMO：看已解析的 fmo 结构化字段（收包时按 APFMO/FMO-V4 等识别填充），
  /// 图标符号仅作展示；APRSlocus 同款走独立字段 + 独立过滤。
  TypeGroup get typeGroup {
    // 真正的 FMO：已解析出 FMO 结构化字段，或符号明确为 FMO（主表 i / 反斜杠表 I）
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

/// 名字 → 类型分组（偏好里的 `mapHiddenTypes` 存的是名字，认不出的旧名 / 脏值
/// 返回 null）。
///
/// 存名字而不是下标：下标会随枚举顺序变化而错位，改坏之后会静静地把
/// 「隐藏天气」变成「隐藏固定台站」。
TypeGroup? typeGroupByName(String name) {
  for (final g in TypeGroup.values) {
    if (g.name == name) return g;
  }
  return null;
}

/// 台站筛选条件（台站面板的 chips + 设备筛选）。
/// 由台站面板编辑；开启 [AppState.applyFilterToMap] 后同样作用于地图显示，
/// 两处共用 [matches] 同一套判定，避免行为不一致。
class StationFilter {
  final String status; // all | online | moving | stopped | iss
  final String type; // all | mobile | fixed | infra | wx
  final String app; // all | aprslocus
  final String dev; // all | 设备类别 key
  final String model; // all | 设备显示名
  /// 只看收藏台站（"我想盯着的那些人"）。与其它条件并列生效。
  final bool favoriteOnly;

  const StationFilter({
    this.status = 'all',
    this.type = 'all',
    this.app = 'all',
    this.dev = 'all',
    this.model = 'all',
    this.favoriteOnly = false,
  });

  /// 无任何生效筛选
  bool get isEmpty =>
      status == 'all' &&
      type == 'all' &&
      app == 'all' &&
      dev == 'all' &&
      model == 'all' &&
      !favoriteOnly;

  /// 缓存键：任一条件变化即失效
  String get key =>
      '$status|$type|$app|$dev|$model|fav${favoriteOnly ? 1 : 0}';

  /// 落盘用的键值（[fromJson] 读回）。字段名与构造参数同名，改名要两处一起改。
  Map<String, dynamic> toJson() => {
        'status': status,
        'type': type,
        'app': app,
        'dev': dev,
        'model': model,
        'favoriteOnly': favoriteOnly,
      };

  /// 各档的合法取值（读回时逐项校验，认不出的一律回落 `all`）。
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

  /// 从偏好里读回筛选条件：任何解析失败 / 脏值都回落成「无筛选」。
  ///
  /// 用户要求台站面板的筛选「记住」—— 它原来只活在面板的 State 里，关掉应用就
  /// 回到「全部」。脏值（手改偏好文件 / 旧版本写进去的东西）只回落一次，不抛异常，
  /// 也不能把面板做成第三种状态。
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

  /// 该台站是否命中当前筛选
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
    // 收藏：只看自己收藏过的（用户要求）
    if (favoriteOnly && !s.favorite) return false;
    if (dev != 'all' && s.deviceClassKey != dev) return false;
    if (model != 'all' && (s.deviceName ?? '') != model) return false;
    // 同款软件（APRSlocus）：复用 Station 上的单一判定，
    // 避免此处与 Station.isAprslocusStation 两套逻辑各自漂移
    // （v1.6.80 备注不再含 "APRSlocus" 后，此处曾因只查备注而完全失效）。
    if (app == 'aprslocus' && !s.isAprslocusStation) return false;
    return true;
  }
}

class TrackPt {
  final double lat, lng;
  final DateTime time;
  const TrackPt(this.lat, this.lng, this.time);
}

/// 台站遥测采样点：速度/高度历史（用于详情页变化图表）
class TelemetryPt {
  final DateTime time;
  final double? speed; // km/h
  final double? alt; // 米
  const TelemetryPt(this.time, {this.speed, this.alt});
}

enum K10MessageTx { queued, accepted, unconfirmed }

class AprsMsg {
  final String from, to, text;
  final DateTime time;
  final bool sent;
  final String? id;
  final String? groupId; // 群聊ID（可选）
  final bool system; // 系统消息（如"XX 已加入群聊"）
  bool acked;
  K10MessageTx? k10Tx;

  /// 已经重发过几次（仅「我发出的私聊」有意义，见 AppState 的消息重发）。
  ///
  /// 存下来而不是只记在内存里：重装 / 冷启之后气泡上那句
  /// 「已重发 2 次，未收到回执」还该在，否则用户会以为重发一次都没生效。
  int tries;

  /// **实际发到空中的文本**（仅在「发送前翻译」时与 [text] 不同）。
  ///
  /// 语义分工：[text] 是用户写的内容（聊天记录应按他的话显示），
  /// [sentAs] 是真正发出的报文内容。两者都留着 —— 只存一个都会丢信息：
  /// 只存译文则用户看不懂自己的聊天记录；只存原文则无法核对到底发出了什么。
  final String? sentAs;

  /// 系统消息子类型（可点击/可路由用）。目前有：
  ///   * `strategy`：「XX 共享了一个标点」这类提示，点一下能跳进策略地图；
  ///   * `location`：私聊里发/收的**位置点**消息，气泡可点，跳去主地图；
  /// 空串=普通系统消息。
  final String? type;

  /// 位置点消息的坐标（仅 [type] == `location` 时有值）。
  ///
  /// 为什么不塞进 [text] 再解析：`text` 是**给用户看的内容**，而位置点的
  /// 空中帧（`$M1 Q …`）是协议文本，直接显示等于把用户当调试器。两个字段各司
  /// 其职：`text` 存可读描述（如「位置点」），坐标存这里供气泡跳地图用。
  final double? lat;
  final double? lng;

  /// 分享的**台站呼号**（仅当这条位置点是「分享某个台站」、而非自由选点时非空）。
  ///
  /// 有值时气泡按「台站卡片」渲染、点按打开该台站面板；为空时按普通位置点渲染、
  /// 点按跳主地图。呼号随帧的标签字段一起走（见 `StrategyProto.encodeLocation`）。
  final String? stationCall;

  /// 是否译发过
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

/// 群成员状态
enum GroupMemberStatus { pending, joined, declined, left, timeout, blocked }

/// 群聊
class ChatGroup {
  final String id;
  String name;
  final String groupCall; // 群呼号，如 BG7LZQ-G1
  final String owner; // 群主呼号
  final DateTime createdAt;

  /// 期望成员：群主想邀请的人 → 各自状态
  final Map<String, GroupMemberStatus> memberStatus;

  /// 活跃成员：从群聊消息中自动提取（谁在群里发过消息）
  final Set<String> activeMembers;

  /// 屏蔽列表：群主不想看到的人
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

  /// 获取所有成员（含已加入、待确认、拒绝、离开等所有状态）
  /// 用于成员管理展示；聊天接收则用 recipients（排除 left/declined/blocked）
  Set<String> get allMemberCalls => {...memberStatus.keys, ...activeMembers};

  /// 获取所有已加入的成员（joined 或 active）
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

  /// 获取所有需要接收消息的成员（joined + active，排除 blocked/left/declined）
  Set<String> get recipients => {
    ...memberStatus.entries
        .where((e) => e.value == GroupMemberStatus.joined)
        .map((e) => e.key),
    ...activeMembers,
  }.where((m) => !blockedMembers.contains(m)).toSet();

  /// 是否是群主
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

  /// 数据包来源（哪条链路收到 / 发出去的）。
  ///
  /// 取值与 [AppState] 的 `src*` 常量一致（`aprsis` / `tnc` / `audio` /
  /// `pkwdwpl` / `box`），本机生成或手动注入的包用 `local`。
  ///
  /// 为什么要有：数据包页此前不区分来源，同一个台站既可能从 APRS-IS 来、
  /// 也可能从射频（TNC / 声卡）来 —— 排查「射频通不通 / 网关有没有转」
  /// 时，看不出这一条到底是从哪进来的，等于少了最关键的一条线索。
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
  // 中文含义与 APRS 官方符号表一致（主表 '/' 下）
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

  /// 判断 table+code 是否在官方 37 个符号表范围内（PNG 已全部下载）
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

  /// 返回 APRS 符号 PNG 的 asset 路径。
  /// 文件名格式 `<hex(表)><hex(码)>.png`，如 `2f21.png`（/ + !）、`4f23.png`（O + #）。
  /// 超出官方范围返回 null（调用方回退到 Material 图标）。
  static String? iconAsset(String table, String sym) {
    if (!isValidSymbol(table, sym)) return null;
    final t = table.codeUnitAt(0);
    final c = sym.codeUnitAt(0);
    final name = '${t.toRadixString(16)}${c.toRadixString(16)}.png';
    return 'assets/aprs_syms/$name';
  }
}

/// Maidenhead 网格定位（默认 6 位，支持 4/6/8 位）
String maidenhead(double lat, double lng, [int precision = 6]) {
  var lngW = lng;
  if (lngW < -180) lngW += 360;
  if (lngW > 180) lngW -= 360;
  final buf = StringBuffer();
  // Field：经度每 20°，纬度每 10°
  buf.writeCharCode(65 + ((lngW + 180) / 20).floor().clamp(0, 17));
  buf.writeCharCode(65 + ((lat + 90) / 10).floor().clamp(0, 17));
  if (precision >= 4) {
    // Square：Field 内经度每 2°、纬度每 1°
    buf.writeCharCode(48 + (((lngW + 180) % 20) / 2).floor());
    buf.writeCharCode(48 + ((lat + 90) % 10).floor());
  }
  if (precision >= 6) {
    // Subsquare：Square 内经度每 5′、纬度每 2.5′
    buf.writeCharCode(97 + (((lngW + 180) % 2) * 12).floor());
    buf.writeCharCode(97 + (((lat + 90) % 1) * 24).floor());
  }
  if (precision >= 8) {
    // Extended：Subsquare 内经度每 30″、纬度每 15″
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
