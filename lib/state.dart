import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform, compute;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'aprs_telemetry.dart';
import 'onair.dart';
import 'satellite.dart';
import 'install_mark.dart';
import 'cloud_sync.dart';
import 'coord_format.dart';
import 'update_channels.dart';
import 'features.dart';
import 'mock_data.dart';
import 'services.dart';
import 'aprs_parse.dart';
import 'aprs_device.dart';
import 'pos_quality.dart';
import 'track_log.dart';
import 'desktop_metrics.dart';
import 'ssid_remote.dart';
import 'subscriptions.dart';
import 'motion.dart';
import 'adif.dart';
import 'l10n/app_localizations.dart';
// 说明：AppLocalizationsZh / AppLocalizationsZhTw / AppLocalizationsEn 是 gen-l10n
// 生成在 app_localizations_zh.dart / app_localizations_en.dart 里的**具体实现类**，
// app_localizations.dart 只导出抽象基类。状态层（无 BuildContext）需要直接构造
// 具体实例，故必须显式 import 这两个生成文件，否则报 undefined_method。
import 'l10n/app_localizations_en.dart';
import 'l10n/app_localizations_es.dart';
import 'l10n/app_localizations_id.dart';
import 'l10n/app_localizations_ja.dart';
import 'l10n/app_localizations_zh.dart';
import 'net/aprs.dart';
import 'net/http_send.dart';
import 'net/rig_daemon.dart';
import 'net/rig_link.dart';
// TncDevice：设备接管判据（issue #42）要用它的 id / label，
// 与 net/rig_link.dart 同属传输层类型。
import 'net/tnc.dart';
import 'aprsnetcn.dart';
import 'audio.dart';
import 'box.dart';
import 'clock_mode_config.dart';
import 'gps_adaptive.dart';
import 'packet_store.dart';
import 'perf_guard.dart';
import 'k10.dart';
import 'k10_aprs_cps.dart';
import 'k10_aprs_settings.dart';
import 'k10_aprs_tx.dart';
import 'rf_relay.dart';
import 'kiss.dart' show Ax25;
import 'pkwdwpl.dart';
// ⚠ 外接 GPS 的定位类型（NmeaFix）**定义在 nmea.dart**，而 nmea_gps.dart
// 只是 import 它（Dart 的 import 不传递）。少了这一行，本机 `flutter analyze`
// 报 Type 'NmeaFix' not found —— 编译不过（CI 在 b500924 上就是这么红的）。
import 'nmea.dart';
import 'nmea_gps.dart';
import 'diag.dart';
import 'group_chat.dart';
import 'strategy_map.dart';
import 'igate.dart';
import 'consent.dart';
import 'live_activity.dart';
import 'terms_version.dart';
import 'tnc.dart';
import 'translate.dart';
import 'agent.dart';
import 'early_member.dart';
import 'achievements.dart';
import 'theme.dart';
import 'theme_store.dart';
import 'tile_cache.dart';
import 'ble_hr.dart';
import 'blacklist.dart';
import 'strong_notice.dart';
import 'min_version.dart';
import 'agent_allow.dart';
import 'garmin.dart';
import 'share_in.dart';
import 'turn_dot.dart';

/// 智能信标速度档：速度 ≥ [minSpeed] km/h 时启用。
/// 首档 minSpeed==0 为「静止/低速」档（兜底档，不可删除）；
/// symbol 为空串表示沿用「我的符号」（与发送时设备图标一致）。
class SmartBeaconTier {
  int minSpeed; // km/h，≥0，列表内升序，首档必须为 0
  int intervalSec; // 上报间隔（秒）
  String symbol; // APRS 符号码（空串 = 默认 mySymbol）

  /// **距离打点**：自上次上报以来移动超过该米数也上报一次（0 = 只用间隔）。
  ///
  /// 为什么要有它：定时上报有个先天缺口 —— 两点之间走了多远与「过了多久」无关。
  /// 堵车时 300s 一个点完全够（根本没动），而 60km/h 的国道上 60s 能走 1km，
  /// 中间那段路在 aprs.fi 上就是一条直线，拐弯全被抹平。
  /// 有了距离门限：**走得快就按距离补点**（拐弯不再被切角），
  /// **停下来就退回纯定时**（不白发报文，不占信道）。
  int minDistM;

  /// **转弯打点**：航向相对「上次上报时的航向」变化超过该角度（度）也上报一次。
  /// **逐档可自定义**（设置页里每一档都有这个输入框），0 = 关闭。
  ///
  /// 为什么还要它：距离与定时都答不了「这个弯该不该补一个点」。
  /// 盘山路上车速慢、距离门限很久才够，而连续发卡弯正是最该有轨迹的地方 ——
  /// 缺了转弯判据，地图上那一段就是一串被拉直的直线（看不出弯）。反过来，
  /// 直路巡航时航向不变，它一次都不会触发，不占信道。
  ///
  /// 取值范围 10°~180°（见 [_normalizeSmartTiers]）：小于 10° 落在 GPS 航向
  /// 自身的噪声里，会退化成「每个点都发」。
  int minTurnDeg;

  SmartBeaconTier({
    this.minSpeed = 0,
    this.intervalSec = 60,
    this.symbol = '',
    this.minDistM = 0,
    this.minTurnDeg = 0,
  });

  SmartBeaconTier copy() => SmartBeaconTier(
        minSpeed: minSpeed,
        intervalSec: intervalSec,
        symbol: symbol,
        minDistM: minDistM,
        minTurnDeg: minTurnDeg,
      );

  Map<String, dynamic> toJson() => {
        'minSpeed': minSpeed,
        'intervalSec': intervalSec,
        'symbol': symbol,
        'minDistM': minDistM,
        'minTurnDeg': minTurnDeg,
      };

  factory SmartBeaconTier.fromJson(Map<String, dynamic> j) => SmartBeaconTier(
        minSpeed: ((j['minSpeed'] as num?) ?? 0).toInt(),
        intervalSec: ((j['intervalSec'] as num?) ?? 60).toInt(),
        symbol: (j['symbol'] as String?) ?? '',
        minDistM: ((j['minDistM'] as num?) ?? 0).toInt(),
        minTurnDeg: ((j['minTurnDeg'] as num?) ?? 0).toInt(),
      );
}

/// 一条正在等回执的私聊（见 `AppState` 的消息重发）。
///
/// 存的是**当时那一帧的原文**（含它自己的 `{编号`）：重发必须用同一个编号，
/// 否则对方会当成新消息，射频上就是真重复了。
class MsgResend {
  MsgResend(this.id, this.raw, this.to, this.dueAt);

  /// 报文编号（`{XXXX`），也是这张表的键。
  final String id;

  /// 要重发的完整报文行（`SRC>DST:payload`，不含报头路径 —— 路径由
  /// `lineForLink` 按当前链路重算，换链路后依然是对的）。
  final String raw;

  /// 收件人，只用来写日志和气泡。
  final String to;

  /// 下一次重发的时刻。
  DateTime dueAt;

  /// 排上队的时刻：链路久久不回来时不能让任务永远挂着（见 `_tickMsgResend`）。
  final DateTime startedAt = DateTime.now();

  /// 已经重发过几次。
  int tries = 0;
}

/// 顶层外壳模式：1.0 经典 / 2.0 地图 / 精简 / APRS 卫星。
///
/// 四者**互斥**：`app.dart` 按它选一整套外壳，而不是在同一个外壳里叠开关。
enum AppMode { classic, sheet, lite, light, satellite }

/// K10 参与公共中继/网关还缺哪些条件（界面逐条显示）。
enum K10WorkMode { custom, radio, bluetoothTnc, offlineDigi, offlineAck, receiveGate, twoWayGate }

enum K10RfBlocker {
  mode,
  link,
  rfConsent,
  noSnapshot,
  firmware,
  stale,
  interval,
  call,
  uncertain,
}

class AppState extends ChangeNotifier {
  /// 应用版本（用于信标备注、APRSlocus 识别）
  static const appVersion = '2.2.45';
  // 我的电台
  String myCall = 'BV2AAA';

  String mySsid = '';

  /// 后缀的合法形状：1–2 位数字或大写字母。
  static final RegExp ssidPattern = RegExp(r'^[0-9A-Z]{1,2}$');

  /// 把用户输入规整成后缀：去空白、允许带前导 `-`、转大写。
  ///
  /// 空串（或只剩一个 `-`）返回 `''` = 不要后缀；形状不对返回 `null`，
  /// 由界面自己提示 —— 这里不抛异常，因为它接的是输入框内容。
  static String? normalizeSsid(String raw) {
    var v = raw.trim().toUpperCase();
    if (v.startsWith('-')) v = v.substring(1);
    // `0` 就是「不加后缀」：APRS 里 -0 与不带后缀是一回事，别让它变成一个
    // 看起来像有后缀、实际没有的值。
    if (v.isEmpty || v == '0') return '';
    if (!ssidPattern.hasMatch(v)) return null;
    return v;
  }

  /// 外部硬件/射频报文头里的目的呼号（ToCall）的形状：
  /// 1–6 位字母/数字，可带 `-0` … `-15` 的 SSID。
  static final RegExp toCallPattern =
      RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');

  /// 规整 ToCall：空输入回默认 [apalocToCall]；形状不对返回 null。
  static String? normalizeToCall(String raw) {
    final v = raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
    if (v.isEmpty) return apalocToCall;
    if (!toCallPattern.hasMatch(v)) return null;
    return v;
  }

  /// 设定后缀（会校验、落盘、通知）。形状不对返回 false，什么都不改。
  bool setSsid(String raw) {
    final v = normalizeSsid(raw);
    if (v == null) return false;
    if (v == mySsid) return true;
    mySsid = v;
    persist();
    _notify();
    return true;
  }

  String mySymbol = '>';
  // 备注默认**为空**（用户要求）：新装用户不会再被塞一段默认文字。
  // 历史版本曾默认 'APRSlocus 移动台'，老用户升级后由 _loadPrefs 迁移清零。
  String myComment = '';

  /// 历史版本的内置默认备注。升级时若仍是这个值（用户从未改过）则视为空。
  static const _legacyDefaultComment = 'APRSlocus 移动台';

  /// 独立状态报文（`>` 开头）的文本，随「发送」写进信息字段的方括号里。
  ///
  /// 为什么单独存一份而不是复用 [myComment]：两者是**两种不同的 APRS 报文**——
  /// 备注跟在**位置报文**里（会被 aprs.fi 当位置注释显示），状态报文是**独立一帧**
  /// （不含坐标，第三方地图显示为台站状态）。共用一份文本会让用户以为
  /// 「改了备注就连状态一起改了」，而实际两者互不影响。
  ///
  /// 留空表示不发自定义文本，改发内置的 `APRSlocus CONNECT vX.Y.Z 平台` 在线帧。
  String aprsStatusText = '';

  /// 状态报文的文本上限（字符，APRS101 规定状态信息字段最长 62 个字符）。
  /// 这里按 60 留 2 个字符余量，且截断在**发送时**做，输入框不硬拦。
  static const int statusMaxLen = 60;

  /// 装好后**第一次**连上 APRS 服务器时，状态报文里报过本机安装标识没有。
  ///
  /// 报的就是那一次：之后的每次上线、每帧保活都不再重复（用户 2026-11-13：
  /// 「当 aprslocus 第一次连接到 APRS 服务器广播自身安装标识」）。
  /// 它跟着**这一次安装**走：重装/清数据会重新变成 false（见 [factoryReset]），
  /// 而换手机恢复备份**不**带它 —— 新机是新的安装，该报自己那一条
  /// （见 tool/check_backup_keys.py 的 EXCLUDE）。
  bool installMarkSent = false;

  /// 在线判定时长（分钟）：台站最后上报距今超过该值即视为离线。
  /// 原先是写死的 5 分钟，现改为用户可配置（步进见设置页）。
  int onlineWindowMin = 5;

  /// 把在线判定时长同步到模型层（`Station.effectiveStatus` 读它）。
  /// 加载设置与用户修改时都要调用，否则地图圆点等无上下文处仍按旧窗口判定。
  void _applyOnlineWindow() {
    Station.onlineWindowSec = onlineWindowMin * 60;
  }

  void setOnlineWindowMin(int v) {
    onlineWindowMin = v.clamp(1, 240);
    _applyOnlineWindow();
    persist();
    _notify();
  }

  /// 完整呼号（含 SSID 后缀）
  String get myFullCall => mySsid.isEmpty ? myCall : '$myCall-$mySsid';

  /// 运行平台短名：用于 CONNECT 在线状态帧，便于在 APRS-IS 上区分端侧。
  /// Android / iOS 用系统名，Windows 简写 Win、macOS 简写 Mac。
  static String get platformTag {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Win';
      case TargetPlatform.macOS:
        return 'Mac';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  /// 收到新消息时的回调（src, text, groupId）。
  ///
  /// **多监听者**：顶部气泡通知（外壳）与「消息到达触发 AI 任务」（智能体聊天框）
  /// 都要用。早期是单槽 `onNewMessage = f`，谁最后赋值谁生效 —— 外壳一重建
  /// （换主题/换布局/换语言重挂）就把智能体注册的回调顶掉，于是
  /// 「新消息来了但 AI 任务不触发」静默发生（用户实测）。改成列表后互不干扰。
  final List<void Function(String src, String text, String? groupId)>
      _newMessageListeners = [];

  void addNewMessageListener(
          void Function(String src, String text, String? groupId) f) {
    if (!_newMessageListeners.contains(f)) _newMessageListeners.add(f);
  }

  void removeNewMessageListener(
          void Function(String src, String text, String? groupId) f) {
    _newMessageListeners.remove(f);
  }

  void _emitNewMessage(String src, String text, String? groupId) {
    // 先复制再遍历：监听者在回调里可能反注册（dispose），直接遍历会并发修改。
    for (final f in List.of(_newMessageListeners)) {
      f(src, text, groupId);
    }
  }

  /// 供测试驱动「新消息到达」事件（生产代码由收包路径调用 [_emitNewMessage]）。
  @visibleForTesting
  void emitNewMessageForTest(String src, String text, String? groupId) =>
      _emitNewMessage(src, text, groupId);

  /// 收到群聊邀请时回调（from, groupCall, groupName），用于弹窗确认
  void Function(String from, String groupCall, String groupName)?
  onInviteReceived;

  /// 收到群聊事件时回调（groupCall, event），用于通知群主
  void Function(String groupCall, String event)? onGroupEvent;

  // 我的位置
  bool myHasFix = false;

  /// 本轮的定位是不是**只是把上次保存的位置装回来**（尚未收到新的定位）。
  ///
  /// 为什么必须和 [myHasFix] 分开：系统（GPS 或网络定位）**每次启动都会把
  /// 上一次的位置默认交回来**，`_loadPrefs` 也会把磁盘上的 myLat/myLng 装回去 ——
  /// 于是「定位还没真正开启」时，[myHasFix] 就已经是 true、坐标还是旧的。
  /// 若拿它上报，就等于在没有任何新定位的情况下对外宣告一个错坐标。
  ///
  /// 所以只在**收到一次真实定位**（[_onFix] / 佳明点 / 手动选点）时才允许上报，
  /// 见 [myPositionReportable]。
  bool _pendingSavedPos = false;

  /// 位置是否可以**上报**（自动信标与手动「立即上报」都要过这一关）。
  ///
  /// ⚠ 不要写成 `myHasFix`：那一位含着「上次保存的位置」，用户报的
  /// 「定位没开却报出错误位置」正是拿它上报导致的。必须是**本轮重新拿到**的
  /// 定位才算数（用户要求：先重新获取到位置，位置报告才能开始）。
  ///
  /// 与 [myHasFix] 分开还带来一点好处：旧位置仍可**显示**（用户打开 App 想先看到
  /// 自己上次在哪），但**不发出去**。
  bool get myPositionReportable => myHasFix && !_pendingSavedPos;

  double? myLat, myLng, myAlt;
  double? mySpeed, myCourse;
  String locStatus = '未定位';

  double myAccuracy = 0;

  /// 当前这个定位**参与定轨的卫星数**（null = 正在供位的来源不提供这个值）。
  ///
  /// 两条来源都可能填：[LocService] 的事件（Android 侧读 `Location.extras` 、
  /// 机型缺这个字段时回退到 `GnssStatus`）与外接 GPS 模块的 GGA 语句
  /// （见 [_onNmeaGpsFix] → [_ingestExternalFix]）。
  /// 与 [myAccuracy] 不同的是：它**不参与任何取舍**（既不用来拦点、也不用来自适应
  /// 抽稀）—— 只用于 ① 信标里可选地带上 `SAT=nn`；② 设置页如实显示。
  /// null 与 0 必须区分：null 是「这个来源不说」，0 是「确实一颗星都没有」，
  /// 所以发信标时只发大于 0 的值。
  int? mySats;

  /// 当前这个定位是不是粗定位（网络/基站/被动）。
  ///
  /// 界面上要如实告知：粗点会把「我」放在几百米开外，不说清楚用户会以为
  /// GPS 坏了。切换/退出时靠 [_resetSelfFix] 复位。
  bool myFixCoarse = false;

  /// 蓝牙心率（bpm）：最近一次收到的读数（心率带通知 / 佳明点）。
  /// null = 还没有过读数（此时**不发** HR=，而不是发一个 0）。
  int? myHr;

  /// 最近一次定位的时刻（无论来源）。首次修复后一直为 null 表示从没定位过。
  /// 供智能体判断「坐标新不新鲜」——[myLat] 即使过期也会保留旧值（启动即回填缓存），
  /// 只看坐标无法区分「刚刚定位」和「拿着半小时前的旧点」。
  DateTime? myFixAt;

  /// 最近一次心率读数的时刻（null = 从没读到过）。心跳带断开时 [myHr] 会被清空，
  /// 但 [myHrAt] 保留最后时刻，供智能体判断读数是实时还是陈旧的。
  DateTime? myHrAt;

  /// 蓝牙心率带服务（扫描/连接/订阅标准心率服务 0x180D）。
  final BleHrService bleHr = BleHrService.instance;

  /// 佳明 LiveTrack 轨迹服务（抓公开分享页，把新点转换成本地定位）。
  final GarminTrackService garmin = GarminTrackService.instance;

  /// 「分享给 APRSlocus」入口（佳明 App 分享 LiveTrack 链接进来）。
  final ShareInService shareIn = ShareInService.instance;

  /// 记住的心率带（地址 + 名字）：只用于「上次那台」的一键重连；
  /// 开机不自动连 —— 蓝牙权限/设备不在身边时静默失败反而更让人困惑。
  String bleHrId = '';
  String bleHrName = '';

  /// 上一个佳明点：只用来算航向（佳明的点没有航向字段，见 [bearingDeg]）。
  GarminPoint? _lastGarminPoint;

  /// 外接 GPS 模块的上一帧：同样只用来算航向（模组只发 GGA/GLL 时没有航向
  /// 字段）。注：判「还新不新鲜」看链路自己的时间戳（见 [externalFixFresh]），
  /// 不用这一帧的时间。
  NmeaFix? _lastNmeaFix;

  /// 佳明 LiveTrack 的分享链接与开关状态。
  String garminUrl = '';
  bool garminOn = false;

  /// 收到「分享进来的佳明链接」时回调（外壳用来提示并把用户带到设置页）。
  void Function(String url)? onGarminShared;

  /// 分享内容里**没有**佳明链接时回调（外壳用来如实提示，而不是静默什么都不做）。
  void Function()? onGarminShareNoLink;

  /// 冷启动时外壳还没注册回调 —— 把「收到分享」这件事先存这里，等外壳 initState 取走。
  ///
  /// 必须是**存状态**而不是只调回调：`AppState` 在 `_AppState` 的字段初始化时就构造了
  /// （早于外壳 initState），而 `ensureInit()` 里那次 `takePendingSharedText` 的平台往返
  /// 可能比外壳注册回调**更早**返回 —— 那一瞬间回调还是 null，用户点完分享
  /// **界面上什么都不会发生**（用户实测报的「跳转之后还是没有反馈」）。
  String? _shareNotice;
  bool _shareNoticeNoLink = false;

  /// 外壳启动时取走待提示的分享事件（取走即清空，不会重复弹）。
  ({String? url, bool noLink})? consumeShareNotice() {
    if (_shareNotice == null && !_shareNoticeNoLink) return null;
    final r = (url: _shareNotice, noLink: _shareNoticeNoLink);
    _shareNotice = null;
    _shareNoticeNoLink = false;
    return r;
  }

  /// 把「收到分享」交给 UI：**有回调就立即用**，否则**存起来**等外壳来取。
  void _deliverShareNotice({String? url, bool noLink = false}) {
    if (noLink) {
      final cb = onGarminShareNoLink;
      if (cb != null) {
        cb();
        return;
      }
      _shareNoticeNoLink = true;
      return;
    }
    final cbu = onGarminShared;
    if (cbu != null) {
      cbu(url ?? '');
      return;
    }
    _shareNotice = url;
  }

  /// 佳明 LiveTrack 的新点 → 当作「自己」的一次定位。
  ///
  /// 为什么不让它走 _onFix：那条路径围着**手机定位**的一堆特性转（粗定位闸、
  /// 静止防抖滑窗、缓存点闸门、精度门限），而佳明点自带「手表测出来的
  /// 经纬度/速度/心率」，是另一类东西 —— 硬塞进去反而要层层特判。
  /// 这里只做三件必须做的事：更新位置、写轨迹（同一套抽稀）、跟随过滤中心。
  void _onGarminPoint(GarminPoint p) {
    if (_disposed) return;
    final prev = _lastGarminPoint;
    _lastGarminPoint = p;
    final first = _ingestExternalFix(
      p.lat,
      p.lng,
      status: '佳明 LiveTrack',
      altM: p.altM,
      speedKmh: p.speedMps == null ? null : p.speedMps! * 3.6,
      // 航向：佳明的点里没有这个字段，用**前后两点**算（见 bearingDeg 的注释）。
      // 没有上一个点（首个点）时不改 —— 保留手机 GPS 的最后已知航向，比瞎指北好。
      prevLat: prev?.lat,
      prevLng: prev?.lng,
      hr: p.hr,
      // 佳明页面不给精度 → 0 = 未知（不画精度圈）
      accuracyM: 0,
    );
    if (first) {
      _log(
        LogLevel.info,
        '佳明',
        'LiveTrack 首个点 ${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}',
      );
    }
  }

  /// 外接位置源（佳明 LiveTrack / 外接 GPS 模块）带来的一次定位 → 「我」的位置。
  ///
  /// 为什么两条源共用一个函数：它们要做的**是同一件事** —— 更新我的位置、
  /// 按速度抽稀写轨迹与历史台账、跟随过滤中心、跳变参照点跟着走；
  /// 差别只在两处：来源文案（[status]）与「这条源自带什么字段」
  /// （佳明带心率、外接 GPS 带航向/精度/海拔）。各写一份的结局已经见过：
  /// 同一个修复只会落在其中一半路径上（佳明接管期间里程/台账空白就是这么来的）。
  ///
  /// 返回**是不是本次进程的首个点**（调用方据此打自己的「首个点」日志）。
  bool _ingestExternalFix(
    double lat,
    double lng, {
    required String status,
    double? altM,
    double? speedKmh,
    double? courseDeg,
    double? prevLat,
    double? prevLng,
    int? hr,
    double accuracyM = 0,
    int? satellites,
  }) {
    final first = !myHasFix;
    myLat = lat;
    myLng = lng;
    myHasFix = true;
    myFixAt = DateTime.now();
    _pendingSavedPos = false; // 外部源给的是真实点，可以上报
    myFixCoarse = false; // 外部源不是粗定位
    myAccuracy = accuracyM;
    // 卫星数：这条源的定位自带的颗数（佳明不给这个字段 → null）。
    // **无条件赋值**而不是「有值才改」：「这个源不说」与「上一颗源说的」是两件事 ——
    // 留着上一个值会让信标里的 `SAT=nn` 变成一个没人再说得清来源的数字。
    mySats = satellites;
    if (altM != null) myAlt = altM;
    if (speedKmh != null) mySpeed = speedKmh;
    if (hr != null && hr > 0) {
      myHr = hr;
      myHrAt = DateTime.now();
      _checkHrAlarm();
    }
    _checkCrash();
    // 航向：本条没给就用**前后两点**算（佳明的点里没有航向字段；
    // 外接 GPS 模组只发 GGA/GLL 时也没有）。没有上一个点时不改 ——
    // 保留手机 GPS 的最后已知航向，比瞎指北好。
    final course = courseDeg ??
        (prevLat == null || prevLng == null
            ? null
            : bearingDeg(prevLat, prevLng, lat, lng));
    if (course != null) myCourse = course;
    // 转弯打点的航向样本（见 lib/turn_dot.dart）。外部源的点比手机 GPS 稀得多
    // （佳明十几秒到一分钟一个），而那道物理门的阈值是**按 dt 折算**的（40°/秒），
    // 所以这里可以放心直接喂：稀疏序列不会被误杀，只是也不受它保护。
    if ((mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
      _turnDot.onCourse(myCourse, DateTime.now());
    }
    // 跳变守卫的参照点也要跟着走：否则手机 GPS 接回来的那一刻会被误判成跳变
    _lastFixLat = lat;
    _lastFixLng = lng;
    _lastFixTime = DateTime.now();
    _hadLiveFix = true;
    // 轨迹：与 GPS 同一套「按速度自适应抽稀」，但不受静止防抖影响
    // （外面的点本身就是干净的；停着不动时手表/模块也会给点，画出来才对）。
    final speed = speedKmh ?? 0;
    final last = myTrack.isEmpty ? null : myTrack.last;
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracyM);
    final weakGate = weak && !beaconForceCoarse;
    var minDistM = PosQuality.trackMinDistM(speedKmh: speed);
    if (weakGate) {
      minDistM = math.max(minDistM, PosQuality.weakTrackMinDistM);
    }
    final movedM = last == null
        ? double.infinity
        : haversine(last.lat, last.lng, lat, lng) * 1000;
    final gapSec = last == null
        ? double.infinity
        : DateTime.now().difference(last.time).inSeconds.toDouble();
    // 弱信号时还要求「离上个点够久」，否则一秒一个点照样能把它堆成一坨
    final farEnough = weakGate
        ? (movedM > minDistM && gapSec >= PosQuality.weakTrackMinGapSec)
        : movedM > minDistM;
    final skipWeak = weakGate && accuracyM > PosQuality.weakSkipAccuracyM;
    if (!skipWeak && (last == null || farEnough)) {
      myTrack.add(TrackPt(lat, lng, DateTime.now()));
      if (myTrack.length > maxTrackPts) {
        myTrack.removeRange(0, myTrack.length - maxTrackPts);
      }
      // 历史台账（按天落盘）：GPS 那条路径写在同一个条件里，这里也必须写 ——
      // 不写的话「外部源接管期间」在历史记录里是**一段空白**（而手机 GPS 正好被
      // 让位，两边都不记，用户回头看会觉得那一段路凭空消失）。
      // 记录开关默认关（[trackLogOn]），与屏幕轨迹无关：屏幕上那条线照旧画。
      if (trackLogOn) {
        TrackLogStore.instance.record(
          lat: lat,
          lng: lng,
          speedKmh: speed,
          course: myCourse,
          alt: altM,
          accuracyM: accuracyM,
          // 轨迹点自带的心率（佳明有），没有就是当前心率带的值
          hr: myHr,
        );
      }
      // 接管期间的里程也要记，否则那段路在里程里是空白（与台账一致）
      if (last != null) _addMileage(movedM / 1000.0);
    }
    if (filterFollow) {
      filterLat = lat;
      filterLng = lng;
    }
    locStatus = status;
    _notify();
    _updateNotification();
    return first;
  }

  /// 收到分享进来的文本（佳明 App 的 LiveTrack 链接）。
  ///
  /// 不信任输入：整段分享文案里只有匹配 LiveTrack 链接的那部分才有意义
  /// （见 extractLiveTrackUrl），匹配不上就安静丢掉。
  void _onSharedIncoming(String text) {
    if (_disposed) return;
    final url = extractLiveTrackUrl(text);
    if (url == null) {
      final brief = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      _log(
        LogLevel.warn,
        '佳明',
        '分享内容里没有找到 LiveTrack 链接（前 120 字）：'
            '${brief.length > 120 ? '${brief.substring(0, 120)}…' : brief}',
      );
      _deliverShareNotice(noLink: true);
      _notify();
      return;
    }
    garminUrl = url;
    _log(LogLevel.info, '佳明', '收到分享的 LiveTrack 链接，开始追踪');
    unawaited(garmin.start(url));
    garminOn = true;
    persist();
    _deliverShareNotice(url: url);
    _notify();
  }

  /// 是否有**新鲜的外接位置源**在供位（外接 GPS 模块或佳明 LiveTrack）。
  ///
  /// 抽出来是因为两处判据必须一致：位置优先级 [positionSourceNow]，
  /// 以及「外接源接管时停手机 GPS」[_syncPhoneGps]。各写一遍的话迟早出现
  /// 「一处认为外接源在跑、另一处认为没在跑」—— 那正是「位置在两路之间
  /// 来回跳」的经典成因。
  bool get externalFixFresh =>
      nmeaGpsSupplying || (garmin.on && garmin.fresh);

  /// 外接 GPS **模块**是否正在供位（它与佳明同在 [externalFixFresh] 里，
  /// 但日志与状态行要能分清是谁）
  bool get nmeaGpsSupplying => nmeaGpsOn && nmeaGps.fresh;

  /// **现在是谁在供位置** —— 位置来源的唯一出口。
  ///
  /// 用户问过「如果选了佳明定位来源，定位上报页那个定位来源不重复了吗？听谁的？」
  /// —— 代码里的优先级一直只有一处（`_onFix` 开头那两道 return），但界面把它拆成
  /// 两半说（上报页说「定位 / 模拟位置」、设备页说「手机 GPS / 佳明」），
  /// 于是「定位」和「手机 GPS」看着像两件事、佳明又只在一边出现。
  /// 现在两处都读这一个 getter，并在界面上把优先级写明。
  ///
  /// 优先级（与 `_onFix` 完全一致，不要在这里另立一套）：
  ///   `sim`（模拟/手动）＞ `spp`（外接 GPS 模块）＞ `garmin`（手表）＞ `phone`（手机 GPS）
  ///
  /// 为什么外接 GPS 排在佳明前面：那个模块是**用户亲手接上去的**位置源
  /// （常常架在车顶/窗外），精度与频率都高于手腕上那只表；而佳明手表
  /// 十几秒到一分钟才一个点、且位置在腕上。
  PositionSourceNow get positionSourceNow {
    if (useSimLocation) return PositionSourceNow.sim;
    if (nmeaGpsOn && nmeaGps.fresh) return PositionSourceNow.spp;
    if (garmin.on && garmin.fresh) return PositionSourceNow.garmin;
    if (myHasFix || loc.running) return PositionSourceNow.phone;
    return PositionSourceNow.none;
  }

  /// 手动设置我的位置（模拟位置 / Windows 无定位服务时的备用）
  void setMyPosition(double lat, double lng, {double? alt}) {
    myLat = lat;
    myLng = lng;
    myAlt = alt;
    myHasFix = true;
    myFixAt = DateTime.now(); // 手动选点也是「刚刚的」位置
    useSimLocation = true;
    if (loc.running) loc.stop();
    // ⚠ 手动选点后必须让**保活前台服务**继续在后台跑：模拟位置模式下 APRS-IS 连接
    // 与信标定时器仍要靠它存活，常驻通知也来自它。原先这里无条件 loc.stop() 却没再
    // 起保活 —— 于是「手动选点（模拟位置）没有系统通知」，切到后台连接还会被冻结。
    // startKeepAlive 自带幂等（已在保活模式直接返回），不会来回重启服务。
    unawaited(startTracking());
    // 换到模拟位置：复位 GPS 侧的全部状态，免得切回真实定位时拿着手动坐标
    // 当历史、把位置粘在旧点上。
    _resetSelfFix();
    // ⚠ 上面这行会把「只是保存的位置」重新置位，所以这里必须在它**之后**清掉。
    // 手动坐标是用户显式指定的，允许上报（否则模拟位置永远发不出去）。
    _pendingSavedPos = false;
    locStatus = '模拟位置';
    _syncFilterToPosition(); // 过滤中心跟随我的位置（filterFollow 时）
    persist();
    _notify();
  }

  /// 「过滤中心跟随我的位置」在手动设坐标 / 切到模拟位置时同步过滤中心。
  /// 已连接且过滤串实际变化才重连应用（未连接仅更新字段，下次连接生效）；
  /// GPS 实时定位的跟随在 _onFix 中处理（字段更新，避免每次定位都重连）。
  void _syncFilterToPosition() {
    if (!filterFollow) return;
    if (myLat == null || myLng == null) return;
    filterLat = myLat!;
    filterLng = myLng!;
    _refreshFilter();
  }

  // 信标
  bool beaconEnabled = true;
  int beaconInterval = 60; // 秒（APRS-IS 建议移动站不低于 60 秒）

  /// 纯网络定位模式下的**专用上报间隔**（秒）。
  ///
  /// 为什么单独一个：纯网络拿不到可靠速度，智能信标的「按速度分档 / 距离 /
  /// 转弯」全都不可用（见 [beaconMinDistNow] / [beaconMinTurnNow]）。用户明确
  /// 选了纯网络，就该有一个**可预期**的固定节奏；默认 300s（比移动站的 60s
  /// 保守 —— 基站/Wi-Fi 本来就粗，不该频繁占用信道）。
  int beaconNetInterval = 300;
  DateTime _lastBeacon = DateTime.now();

  /// 上一次信标发出的**位置**：智能信标的「距离打点」用它算「自上次上报以来
  /// 走了多远」（见 [beaconDistMovedM]）。与 [_lastBeacon]（时间）成对更新。
  double? _lastBeaconLat;
  double? _lastBeaconLng;

  final TurnDotDetector _turnDot = TurnDotDetector();
  int beaconsSent = 0;

  /// 是否已询问过“连接后是否自动上报位置”（只问一次，记住选择）
  bool beaconAutoAsked = false;

  /// 连接成功后首次询问“自动上报位置”的回调（由首页绑定并弹出选择）
  void Function()? onAskBeaconAuto;

  /// **本次连接**是否已由用户确认「开始上报」。
  ///
  /// 用户要求：无论用哪种方式定位，**连上服务器后都不要自动上报**，必须由用户
  /// 手动点一下正式的「开始上报」按钮，确认坐标有效之后才开始上报。
  ///
  /// 与 [beaconEnabled] 的区别：
  ///   * [beaconEnabled] 是**持久**的自动上报总开关（用户设置里选的）；
  ///   * [beaconArmed] 是**每次连接**的一次性确认，由用户自己发起的连接/断开
  ///     与重开 App 都会复位，所以老用户不会因为它而被静默恢复成自动上报。
  ///
  /// ── 什么算「新的一次连接」（用户 2026-10-14 补充）──
  ///
  /// 用户原话：「如果是**计划外**断开，可以直接重连」。即
  ///   * **计划内**（用户自己点连接 / 断开 / 恢复出厂）→ 复位，要重新确认；
  ///   * **计划外**（链路抖动、被服务器踢、自动重连、发射来源切换）→ **保留**
  ///     确认，直接接着上报。
  bool beaconArmed = false;

  /// 用户点了正式的「开始上报」按钮 → 本次连接内放行自动上报。
  ///
  /// 只在自动上报总开关**已经打开**时才放行自动流程：已有有效本轮定位时立刻
  /// 补发一次，让用户马上在地图上看到自己；没有有效定位时先只放行，等拿到定位
  /// 后由定时器按间隔发出（不会误发旧坐标，见 [myPositionReportable]）。
  /// 总开关没开时，这一下只是手动发报一次（见方法内注释）。
  void beginReporting() {
    // 「开始上报」是用户主动放行自动上报的那一下，也是附件一要求的关口：
    // 没签过同意就先签，签完再回到这里。
    if (!ensureConsent(beaconConsentScopes, then: beginReporting)) return;
    // 自动上报总开关**没开**时，这一下只是一次手动发报：
    // 不打开总开关、也不放行自动流程。用户 2026-10-20 的要求原话是
    // 「如果自动上报没有开启的情况下，待确认上报点击后发报一次，而不是进入
    // 自动流程」—— 想开自动上报走主界面的「自动 / 单次」按钮
    // （[toggleAutoReport]），两个动作不挤在同一枚按钮里。
    if (!beaconEnabled) {
      if (myPositionReportable) sendBeacon();
      return;
    }
    beaconArmed = true;
    if (myPositionReportable) sendBeacon();
    _notify();
  }

  int autoStartMode = 0;

  /// 改「打开软件时」的档位（非法值夹回 0..2）。提示与确认框由界面承担。
  void setAutoStartMode(int v) {
    final n = v.clamp(0, 2);
    if (n == autoStartMode) return;
    autoStartMode = n;
    persist();
    _notify();
  }

  /// 启动后按 [autoStartMode] 自动起步。构造器延时调用；测试也能直接调。
  Future<void> autoStartOnLaunch() async {
    final mode = autoStartMode;
    if (mode <= 0 || _disposed) return;
    // 首次引导还没走完时不动：那时地址都还没填，替他连一次毫无意义。
    if (!oobeDone) return;
    // 已经连着（开机前就在后台连着，或用户先手动连了）就不重复连。
    if (!anyLinkUp) {
      await toggleConnect();
      if (_disposed) return;
    }
    if (mode >= 2) startReportingAuto();
  }

  /// 直接进入上报流程：先过单独同意，再把自动上报打开并放行本次连接。
  void startReportingAuto() {
    if (_disposed) return;
    if (!ensureConsent(beaconConsentScopes, then: startReportingAuto)) return;
    if (!beaconEnabled) setBeaconEnabled(true);
    beginReporting();
  }

  // 信标上报内容选项
  bool beaconIncludeSpeed = true; // 速度
  bool beaconIncludeCourse = true; // 方位角
  bool beaconIncludeBattery = true; // 手机电量
  /// 信标备注里是否带上**心率**（HR=nn）。
  ///
  /// 心率可能来自两个地方，共用这一个开关：
  ///   * 蓝牙心率带（BLE 标准心率服务，见 lib/ble_hr.dart）；
  ///   * 佳明 LiveTrack 轨迹点里的 heartRateBeatsPerMin（见 lib/garmin.dart）。
  /// APRS 没有心率的正式字段，`HR=nn` 是业界通行写法（参考
  /// garmin-livetrack-aprs-openwrt 的报文示例），第三方地图会把它当备注显示。
  bool beaconIncludeHr = true;

  /// 信标备注里是否带上**本次里程**（`TRV:`，从本次开启信标起累计）。
  ///
  /// 与速度/电量不同，`TRV:`/`ODO:` 是**非标准** APRS 备注字段，会把备注
  /// 撑长、也会显示在第三方地图的备注里，所以**默认关**，由用户按需开启。
  bool beaconIncludeTripMileage = false;

  /// 信标备注里是否带上**累计总里程**（`ODO:`，跨重启累计）。
  bool beaconIncludeTotalMileage = false;

  /// 本应用的 tocall（官方注册标识）：APRSlocus 用户的台站用它在报文头上区分自己。
  static const String apalocToCall = 'APALOC';

  /// 今日运动排行榜（issue #22-3）。
  ///
  /// 数据来源只有一处可能：**本机收到的位置报文**里 `STEPS=` 那个非标准备注字段
  /// （见 [_beaconComment] 里附带步数的实现）。所以这个列表的语义是
  /// 「我听得到的、且开了步数上报的 APRSlocus 邻居」，**不是全网排行** ——
  /// 这一条必须如实写在页面上，否则用户会以为自己在跟全中国比。
  ///
  /// 只认 `toCall == APALOC`（其它设备即使备注里凑巧有 STEPS= 也不该进榜），
  /// 且只取**最后一次**报文里的值 —— 旧值没有意义（人一直在走）。
  List<(Station, int)> sportRank({int limit = 50}) {
    final now = DateTime.now();
    final out = <(Station, int)>[];
    for (final s in stations) {
      if (s.toCall != apalocToCall) continue;
      // 自己在榜里（用户要求）：榜上要能看到"我第几"——上面那张「我」卡片管的是
      // 开关与授权，不承担"名次"这件事。
      // **只算今天**：卡片标题写的是「今日」，而台站最后一次报文可能是三天前的 ——
      // 把三天前的 30000 步排在今天 8000 步前面，读者只会以为自己今天输了。
      if (!_heardToday(s.lastHeard, now)) continue;
      final m = RegExp(r'STEPS=(\d+)').firstMatch(s.comment ?? '');
      if (m == null) continue;
      final n = int.tryParse(m.group(1)!) ?? 0;
      if (n <= 0) continue;
      out.add((s, n));
    }
    out.sort((a, b) => b.$2.compareTo(a.$2));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  /// 是不是**今天**听到的（本地日历日）。
  ///
  /// 为什么按"日历日"而不是"最近 24 小时"：界面上的标题、空提示写的都是
  /// 「今日」—— 口径必须与文案一致，否则又是"两个数字各说各话"。
  static bool _heardToday(DateTime t, DateTime now) =>
      t.year == now.year && t.month == now.month && t.day == now.day;

  /// 通知栏的**附加行**（更新包下载进度等）。
  ///
  /// 为什么不直接调 `loc.updateNotification()`：常驻通知的文字由
  /// [_updateNotification] 整体拼装（连接状态 / 台站数 / 信标倒计时…），
  /// 15 秒一次的保活刷新会把它覆盖掉。放在这里当一段「额外信息」，
  /// 由拼装函数统一带上，才不会被顶掉（issue #22-5）。
  String notifExtra = '';

  void setNotifExtra(String v) {
    if (notifExtra == v) return;
    notifExtra = v;
    _updateNotification();
  }

  /// 常驻通知的**显示样式**（显示页里选）。
  ///
  /// * `plain` = 通知栏里一条普通常驻通知（默认）；
  /// * `live`  = 申请 Android 16 的实时更新（状态栏那一小条 + 倒计时胶囊）。
  ///
  /// 提不上去时**退回**普通通知，不会因此少一条通知。
  String notifStyle = 'plain';

  bool get notifLiveUpdates => notifStyle == 'live';

  void setNotifStyle(String v) {
    if (v != 'plain' && v != 'live') return;
    if (notifStyle == v) return;
    notifStyle = v;
    persist();
    loc.setLiveUpdates(notifLiveUpdates);
    _updateNotification();
    _notify();
  }

  /// 实时更新（状态栏那一小条 / 胶囊）里显示什么。
  ///
  /// 每一项都必须压进**一行 ≤7 字符**：胶囊只有那么宽，多写的会在中段
  /// 省略，读数就废了。
  ///
  /// * `default` 交给系统（不倒计时、不塞文字）；
  /// * `counts`  当前链路的收发帧数（射频在用时用射频的，否则用 APRS-IS 的）；
  /// * `msgs`    未读消息数；
  /// * `near`    附近台站数（半径沿用「服务器」页那个距离筛选）；
  /// * `grid`    自己的网格；
  /// * `course`  朝向；
  /// * `speed`   速度；
  /// * `alt`     海拔；
  /// * `hr`      心率（读数超过 5 分钟就当没有）；
  /// * `batt`    手机电量；
  /// * `trip`    本次里程；
  /// * `beacon`  距下次上报的倒计时（走系统 chronometer，不用反复重发）。
  String notifLiveText = 'default';

  static const _notifLiveTexts = <String>[
    'default',
    'counts',
    'msgs',
    'near',
    'grid',
    'course',
    'speed',
    'alt',
    'hr',
    'batt',
    'trip',
    'beacon',
  ];

  void setNotifLiveText(String v) {
    if (!_notifLiveTexts.contains(v)) return;
    if (notifLiveText == v) return;
    notifLiveText = v;
    persist();
    _updateNotification();
    _notify();
  }

  /// 地图页上报状态栏的样式（issue #21-2）。
  ///
  /// * true（默认）= **详细**：多一行判据（当前档位 / 还差多少秒·多少米 /
  ///   转弯还差多少度），并每秒刷新一次；
  /// * false = **经典**：单行（状态文案 + 立即上报），不挂秒级刷新。
  ///
  /// 默认详细：用户提这条反馈时说的就是「想看到当前触发的是哪个条件」；
  /// 不想要的人可以切回经典（与旧版观感一致）。
  // ─── 计步（issue #22-2）───
  //
  // 数据来源：Android 的 TYPE_STEP_COUNTER（硬件/协处理器计数，比加速度计积分猜
  // 步数准、也省电）。它是**开机以来**的累计值，所以这里必须自己减基线：
  //
  //   * 基线按**本地日期**切分（跨天重置，与「今天走了多少」的语义一致）；
  //   * 设备重启会让硬件的累计值回到 0 —— 这时**不能**让今天的步数跟着回退，
  //     所以把已经攒下的那部分挪进 [_stepsCarry]（当天累计的「重启前」部分）。
  //
  // 与信标的关系：`STEPS=` 是**非标准** APRS 备注字段（和 `TRV:`/`ODO:` 同类），
  // 会把备注撑长、也只在 APRSlocus 自己的运动排行榜里有意义，所以**默认关**。
  bool beaconIncludeSteps = false;

  /// 信标备注里是否带上**卫星数**（`SAT=nn`）。
  ///
  /// 与 [beaconIncludeSteps] 同类：APRS 没有卫星数的标准字段，`SAT=` 是本应用
  /// 自造的备注（第三方地图只会当文字显示，aprs.fi 那类站点不会给你画出来）。
  /// 默认关 —— 它属于「自己看得开心」的信息，不该默认把别人的备注栏占满。
  ///
  /// 值来自 [mySats]：正在供位的那个来源（手机 GPS / 外接模块）说多少就是多少；
  /// 来源不提供时**不发**（而不是发一个会被读成「没有卫星」的 0）。
  bool beaconIncludeSats = false;

  /// 信标带上电脑的 CPU / 内存占用（`CPU=42% MEM=63%`）。
  ///
  /// 只对桌面平台有意义：手机上没有「整机负载」这回事，取不到值就不发。
  /// 非标准备注字段（与 SAT= / STEPS= 同类），默认关。
  bool beaconIncludeDeskLoad = false;

  void setBeaconIncludeDeskLoad(bool v) {
    beaconIncludeDeskLoad = v;
    persist();
    _notify();
  }

  /// 上报位置的**模糊位数**（APRS101 第 8 章的位置模糊）。
  ///
  /// 0 = 不模糊（默认），1 ≈ 200 米，2 ≈ 2 公里，3 ≈ 20 公里。发出去的那一包
  /// 里最低位的几个数字换成空格，接收方只能看到一片方格。
  ///
  /// 只改**发出去的那一包**：本机的地图、轨迹、网格仍按真实坐标算。默认关 ——
  /// 精度是用户自己的选择，不该替他降。
  int beaconAmbiguity = 0;

  /// 改位置模糊档位（非法值夹回 0..3）。
  void setBeaconAmbiguity(int n) {
    final v = n.clamp(0, 3);
    if (v == beaconAmbiguity) return;
    beaconAmbiguity = v;
    persist();
    _notify();
  }

  /// 今日步数（0 = 还没读到或确实没走）。
  ///
  /// **必须落盘**（见 [_persistSteps]）：只留内存的话，每次冷启动、
  /// 升级重装或改文件重编译之后都会回落到 0 —— 用户看到的就是
  /// 「一升级步数就清零」。
  int stepsToday = 0;

  int _stepsCarry = 0;

  /// 基线：当天第一次读到硬件累计值时的那个值。
  int _stepsBaseline = -1;

  /// 基线是哪一天建立的（`yyyy-MM-dd`）。
  String _stepsDayKey = '';

  /// 最近一次硬件原始累计值；-1 = 读不到（无传感器/无权限）。
  int stepsRaw = -1;

  /// 设备上有没有计步传感器（决定界面说「不支持」还是给授权按钮）。
  bool hasStepSensor = false;

  bool stepsPermission = false;

  /// 步数在界面上该怎么呈现。
  ///
  /// 抽成枚举而不是让每个页面自己 if：运动排行榜与信标设置两处**已经**各写了一遍
  /// 判断，结果其中一处漏了「有权限但还没数据」这一档（issue #23 的现场）。
  /// 判定只留这一个出口。
  StepsStatus get stepsStatus {
    if (!hasStepSensor) return StepsStatus.unsupported;
    if (!stepsPermission) return StepsStatus.needPermission;
    if (stepsRaw < 0) return StepsStatus.waiting;
    return StepsStatus.ok;
  }

  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    persist();
    _notify();
  }

  /// 请求计步权限（Android 10+ 的 ACTIVITY_RECOGNITION），并顺手刷一次读数。
  Future<bool> requestStepsPermission() async {
    final ok = await MotionService.instance.requestActivityPermission();
    if (ok) {
      // 授权成功后原生侧会重新注册监听；这里再拉一次，界面不用等下一个定位点
      await MotionService.instance.refresh();
      _syncSteps();
    }
    _notify();
    return ok;
  }

  /// 用最近一次采样更新「今日步数」。很便宜：只在值真的变了时 `_notify()`。
  ///
  /// 调用点：每次定位回调（那里已经拉过一次采样，见 `_onFix`）——
  /// 刻意**不**放进 1Hz tick：那会让每秒多一次平台通道往返，而步数本身
  /// 也不需要秒级精度。
  void _syncSteps() {
    final smp = MotionService.instance.sample;
    hasStepSensor = smp.hasSteps;
    stepsPermission = smp.stepsPermission;
    final raw = smp.steps;
    if (raw < 0) {
      // 读不到：保留上一次的今日步数与传感器能力，只是不更新（显示层会说原因）
      stepsRaw = -1;
      return;
    }
    stepsRaw = raw;
    final today = TrackLogStore.dayKey(DateTime.now());
    if (_stepsDayKey != today) {
      // 跨天：基线重取，今日归零（与历史轨迹按天切分同一套日期口径）
      _stepsDayKey = today;
      _stepsBaseline = raw;
      _stepsCarry = 0;
      stepsToday = 0;
      _persistSteps();
      return;
    }
    if (_stepsBaseline < 0 || raw < _stepsBaseline) {
      // ① 今天第一次读到；② 设备重启（累计值回到 0）—— 两者都是「重新取基线」，
      //    区别是重启时要把已经攒下的部分接住，否则今日步数会凭空少一截。
      if (_stepsBaseline >= 0) _stepsCarry = stepsToday;
      _stepsBaseline = raw;
      _persistSteps();
    }
    // ⚠ 不能用 `.clamp()`：`int.clamp` 的返回类型是 **num**（它声明在 num 上），
    // 赋给 int 字段会报 argument_type_not_assignable/类型不匹配 —— CI 才看得出来。
    var delta = raw - _stepsBaseline;
    if (delta < 0) delta = 0;
    final v = _stepsCarry + delta;
    if (v != stepsToday) {
      stepsToday = v;
      // 每次变化都落盘：升级 / 重装 / 改文件重编译后，[_stepsCarry] 与
      // [stepsToday] 都要能接回来，否则「一升级步数就归零」。
      _persistSteps();
      _notify();
    }
  }

  /// 只把计步相关字段落盘（比 [persist] 轻，[stepsToday] 变化可能几秒一次）。
  ///
  /// 为什么单独落盘而不是走 [persist]：走那个会顺带写完整份偏好并 `_notify()`，
  /// 走一步就重建一次页面树不合算。这几个键是「跟着设备走」的数据（不进备份，
  /// 见 tool/check_backup_keys.py），但**必须在同机升级后存活**。
  void _persistSteps() {
    unawaited(_persistStepsNow());
  }

  Future<void> _persistStepsNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt('stepsToday', stepsToday);
      await p.setInt('stepsBaseline', _stepsBaseline);
      await p.setString('stepsDayKey', _stepsDayKey);
      await p.setInt('stepsCarry', _stepsCarry);
    } catch (_) {}
  }

  /// 外置 GPS（佳明 LiveTrack）新鲜期间，把**手机 GPS 停下来**（issue #21-4）。
  ///
  /// 用户的原话是「在有外置 GPS 信息输入的时候，不激活手机的 GPS；当外置 GPS
  /// 失效时才激活手机 GPS 并替代，并发通知给用户，说明外置 GPS 失效」。
  ///
  /// 这里做成一个**可关的开关**，理由要说清楚：位置的优先级本来就已实现
  /// （sim > spp > garmin > phone，见 [positionSourceNow]），手机点根本抢不走手表的
  /// 位置；这个开关多管一步 —— 干脆不让手机侧去点 GPS（省电）。
  /// 而它带来的额外风险是「手表数据静默断供时，手机也没在定位」，所以
  /// ① 默认开但可关；② 状态栏与日志都会明说现在是谁在供位（见 [_syncPhoneGps]）。
  bool extGpsStandby = true;

  /// 是否正因为外置 GPS 而停着手机定位（内部状态，不持久化）
  bool _phoneGpsPaused = false;

  /// 上次尝试「把手机定位接回来」失败后的重试时刻（null = 不欠重试）。
  DateTime? _phoneGpsResumeAt;

  void setExtGpsStandby(bool v) {
    extGpsStandby = v;
    persist();
    _notify();
  }

  /// 每秒 tick 调一次：把手机定位的启停与外置源的鲜度对齐。
  void _syncPhoneGps() {
    if (useSimLocation) return;
    final ext = externalFixFresh;
    if (extGpsStandby && ext && !_phoneGpsPaused) {
      _phoneGpsPaused = true;
      _phoneGpsResumeAt = null;
      unawaited(loc.pauseForExternal());
      locStatus = '外置 GPS 供位 · 手机 GPS 已待机';
      _log(LogLevel.info, '定位',
          '外置 GPS（${nmeaGpsSupplying ? '外接模块' : '佳明'}）接管，手机 GPS 已待机');
      _notify();
      return;
    }
    if (_phoneGpsPaused && (!ext || !extGpsStandby)) {
      // 上一轮接回失败时先退避，别每秒重试一次（平台通道/系统会被打爆）
      final due = _phoneGpsResumeAt;
      if (due != null && DateTime.now().isBefore(due)) return;
      _phoneGpsPaused = false;
      // 外置失效（或用户关掉了这个开关）：把手机 GPS 接回来，并**明确告诉用户**
      // —— 否则「位置突然换了一批点」会被当成漂移故障。
      locStatus = ext ? '手机 GPS 已接管' : '外置 GPS 已失效 · 改用手机 GPS';
      _log(LogLevel.info, '定位',
          ext ? '手机 GPS 已接管' : '外置 GPS 已失效，改用手机 GPS');
      _notify();
      unawaited(_resumePhoneGps());
    }
  }

  /// 把手机定位接回来；失败就退避 10 秒再试。
  ///
  /// 为什么要重试：外置源断供的那一刻往往只有一次机会 —— 前台服务刚被 ROM 掐过、
  /// 定位权限刚被系统回收、平台通道瞬时异常都会让这一次失败。没有第二次尝试，
  /// 位置就再也回不来（界面停在「外置 GPS 已失效」，自动上报一直没位置可发）。
  Future<void> _resumePhoneGps() async {
    if (_disposed) return;
    final ok = loc.pausedForExternal
        ? await loc.resumeFromExternal()
        // 服务本来就不在跑（模块供位期间它没起过 / 被系统停掉）：老实地起一遍
        : await startTracking();
    if (_disposed) return;
    if (ok) {
      _phoneGpsResumeAt = null;
      return;
    }
    if (useSimLocation) return; // 其间切到了模拟位置：位置由手动坐标供，不再纠缠
    _phoneGpsPaused = true; // 没接回来：下一轮继续（退避 10 秒）
    _phoneGpsResumeAt = DateTime.now().add(const Duration(seconds: 10));
    _log(LogLevel.warn, '定位', '手机定位没接回来，10 秒后重试');
  }

  // ─── 碰撞 / 摔倒检测（issue #26）───
  //
  // 用户需求：「生命守护支持车祸与摔落检测提醒（测试），通过手机加速度判断」。
  //
  // 判定在原生侧（它才有连续的加速度流，见 MotionManager.checkImpact 的两段式
  // 判据：冲击 + 随后静止）。这里只负责**把事件变成一次告警**：
  //   * 靠 [MotionSample.crashSeq] 的序号变化发现「又发生了一次」——
  //     用布尔标志会在「事件发生时用户不在这一页、回来后又读到 true」时重复弹窗；
  //   * 冷却时间在原生侧（一次事故后会连续出现多个尖峰）。
  //
  // 默认**开**：这是生命守护里的安全功能，藏起来等于没有。但它会误报
  // （过减速带 + 随后停车这类组合），所以弹窗第一按钮是「我没事」，并且
  // 界面上如实写明这是**启发式**判断、不是工程级碰撞检测。
  bool crashDetectEnabled = true;

  /// 当前未处理的碰撞告警（null = 没有）。
  String? crashAlarm;

  /// 碰撞/摔倒检测灵敏度（issue #32）：`gentle` / `standard` / `firm`。
  ///
  /// 阈值的**取用**在原生侧（[MotionService.setSensitivity] 会落盘到原生 prefs）；
  /// 这里保存一份是为了设置页能立刻回显，并在启动时把选择下发给原生。
  String crashSensitivity = 'standard';

  /// 这次告警的判定类型（issue #32）：`'fall'`（摔倒）或 `'crash'`（碰撞）。
  ///
  /// 由原生侧根据「冲击前是否有自由落体」给出（见 MotionManager.checkImpact）；
  /// 界面据此换标题与说明文字 —— 对摔倒的人说「疑似碰撞」是不准确的。
  String crashAlarmKind = 'crash';

  /// 告警序号：界面靠它区分「同一次告警不要反复弹窗」。
  int crashAlarmSeq = 0;

  /// 原生侧「检测到冲击、正在观察」——只用于界面显示，不触发告警。
  bool impactPending = false;

  /// 设备上有没有加速度计（碰撞检测的前提）。
  bool hasCrashSensor = false;

  /// 已经处理过的原生事件序号（见 [MotionSample.crashSeq]）。
  int _crashSeqSeen = 0;

  /// 碰撞检测的轮询节拍（见 tick）
  int _crashPollTick = 0;

  /// 胶囊里那些「非秒级」读数的刷新节拍（见 1 秒 tick）。
  int _notifPollTick = 0;

  bool _crashSeqInited = false;

  void setCrashDetectEnabled(bool v) {
    crashDetectEnabled = v;
    if (!v) clearCrashAlarm();
    if (loc.running) {
      // 打开时要把加速度计接上（它可能在传感器辅助关闭时是停着的）
      unawaited(MotionService.instance.start(motion: _needMotion));
    }
    persist();
    _notify();
  }

  /// 设置碰撞/摔倒灵敏度（issue #32）：gentle / standard / firm。
  ///
  /// 阈值取用在原生侧，所以这里除了记一份用于界面回显，还要下发给原生并落盘
  /// （[MotionService.setSensitivity] 内部会写原生 prefs，跨重启保留）。
  void setCrashSensitivity(String v) {
    if (v != 'gentle' && v != 'standard' && v != 'firm') v = 'standard';
    if (v == crashSensitivity) return;
    crashSensitivity = v;
    unawaited(MotionService.instance.setSensitivity(v));
    persist();
    _notify();
  }

  void clearCrashAlarm() {
    if (crashAlarm == null) return;
    crashAlarm = null;
    _notify();
  }

  /// 每次采样之后调（与 [_checkHrAlarm] 同一时机）。
  void _checkCrash() {
    final smp = MotionService.instance.sample;
    hasCrashSensor = smp.hasCrashSensor;
    impactPending = smp.impactPending;
    if (!_crashSeqInited) {
      _crashSeqInited = true;
      _crashSeqSeen = smp.crashSeq;
      // 首次采样：把本地的灵敏度下发给原生（换机后原生 prefs 是空的，
      // 而备份里带着用户选的档位 —— 不下发就会静默回到 standard）。
      unawaited(MotionService.instance.setSensitivity(crashSensitivity));
      return;
    }
    if (smp.crashSeq == _crashSeqSeen) return;
    _crashSeqSeen = smp.crashSeq;
    if (!crashDetectEnabled) return;
    crashAlarm = 'crash';
    crashAlarmKind = smp.crashKind.isEmpty ? 'crash' : smp.crashKind;
    crashAlarmSeq++;
    _log(LogLevel.warn, '生命守护',
        crashAlarmKind == 'fall' ? '检测到疑似摔倒（自由落体后静止）' : '检测到疑似碰撞（冲击后持续静止）');
    // 强提醒（issue #32）：弹窗只在用户正看着屏幕时有用，手机在兜里时必须靠
    // 高优先级通知把人叫到屏幕前 —— 与心率告警同一处理，见 _notifyStrongAlarm。
    _notifyStrongAlarm();
    _notify();
  }

  // ─── 心率异常告警（issue #21-8）───
  //
  // 只做「发现异常 → 把入口摆到用户面前」，**不做任何自动拨号/自动发报**：
  // 紧急电话与向附近台站发信息都必须由用户亲手按。理由：误报的代价不对称 ——
  // 静默不动只是错过一次提醒，而自动发出去的 SOS 会让一群人真的出动。
  bool hrAlarmEnabled = true;

  /// 阈值（bpm）。这两条线是「明显不正常」，不是运动区间。
  int hrAlarmHigh = 150;
  int hrAlarmLow = 40;

  /// 告警时建议拨的号码（issue #21-8）。默认 120。
  ///
  /// 做成可改而不是写死：不同地区/场景的急救号码并不相同（112 是多数 GSM 网络的
  /// 通用紧急号码，也有人想把队友或家庭医生的号码放这里）。
  String emergencyTel = '120';

  void setEmergencyTel(String v) {
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    persist();
    _notify();
  }

  void setHrAlarmEnabled(bool v) {
    hrAlarmEnabled = v;
    if (!v) clearHrAlarm();
    persist();
    _notify();
  }

  void setHrAlarmThresholds({int? high, int? low}) {
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    persist();
    _notify();
  }

  /// 当前未关闭的告警读数（bpm）；null = 无告警。界面用它弹警告。
  int? hrAlarm;

  /// 告警序号：界面靠它区分「同一次告警不要反复弹窗」。
  int hrAlarmSeq = 0;

  DateTime _lastHrAlarm = DateTime.fromMillisecondsSinceEpoch(0);

  static const Duration _kHrAlarmCooldown = Duration(minutes: 3);

  void clearHrAlarm() {
    if (hrAlarm == null) return;
    hrAlarm = null;
    _notify();
  }

  /// 每次心率读数更新后调。两个必须的抑制条件：
  ///   * **刚才报过**（[_kHrAlarmCooldown] 内）不再报；
  ///   * 读数**不新鲜**时不报（读数带没连、佳明没推时 [myHr] 会被清空，
  ///     拿一个过期读数去报警比不报更糟）。
  void _checkHrAlarm() {
    if (!hrAlarmEnabled) return;
    final b = myHr;
    if (b == null || b <= 0) return;
    final bool bad = b >= hrAlarmHigh || b <= hrAlarmLow;
    if (!bad) {
      // 恢复正常：把告警收起来（但**不**重置冷却，避免「刚到 150 又 149」
      // 这种在阈值上下抖动时反复弹窗）。
      if (hrAlarm != null) {
        hrAlarm = null;
        _notify();
      }
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastHrAlarm) < _kHrAlarmCooldown) return;
    _lastHrAlarm = now;
    hrAlarm = b;
    hrAlarmSeq++;
    _log(LogLevel.warn, '心率', '心率异常：$b bpm（阈值 $hrAlarmLow~$hrAlarmHigh）');
    _notifyStrongAlarm();
    _notify();
  }

  /// 生命守护「强提醒」（issue #32）：把告警发成**高优先级系统通知**
  /// （响铃 + 震动 + 抬头横幅，见原生 NotifHelper.showAlarm）。
  ///
  /// 为什么弹窗还不够：碰撞/摔倒与心率异常大多发生在用户没在看手机的时候
  /// （开车、摔倒、夜里）。挂一条 IMPORTANCE_LOW 的常驻通知是**静音**的，
  /// 用户根本不会察觉 —— 那等于没有提醒。这里另开一条高优先级通道，
  /// 与弹窗互补：看着屏幕时弹窗，看不见屏幕时通知把人叫过来。
  ///
  /// 只发通知，不改告警状态（谁发起、谁负责 clear）。
  void _notifyStrongAlarm() {
    final l = l10n;
    // 心率与碰撞同时成立时优先报心率（与 HrAlarmWatcher 的弹窗优先级一致）：
    // 心率异常带具体读数，信息量更大。
    final crash = crashAlarm != null && hrAlarm == null;
    final title = crash
        ? (crashAlarmKind == 'fall' ? l.crashFallAlarmTitle : l.crashAlarmTitle)
        : l.hrAlarmTitle;
    final body = crash ? l.crashAlarmBody : l.hrAlarmNotif('${hrAlarm ?? 0}');
    unawaited(loc.showAlarmNotification(title, body));
  }

  /// 我附近（[radiusKm] 内）的台站，按距离升序，最多 [limit] 条。
  ///
  /// 供「向附近台站发求助」用（issue #21-8）。与地图筛选不同：这里不看图层隐藏
  /// 与接收国别 —— 那些是**显示**偏好，而求助要看的是「附近到底有谁」。
  List<Station> nearbyStations(double radiusKm, {int limit = 5}) {
    if (!myHasFix || myLat == null || myLng == null) return const [];
    final lat = myLat!, lng = myLng!;
    final out = <Station>[];
    for (final s in stations) {
      if (s.call == myFullCall) continue;
      if (s.distKm(lat, lng) <= radiusKm) out.add(s);
    }
    out.sort((a, b) => a.distKm(lat, lng).compareTo(b.distKm(lat, lng)));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  /// [radiusKm] 内有多少台站（[nearbyStations] 的**计数版**）。
  ///
  /// 与 [nearbyStations] 同一套排除规则（不算自己），只是不排序、不截断 ——
  /// 胶囊要的是「周围有几个人」，不是那五个名字。
  int nearbyStationCount(double radiusKm) {
    if (!myHasFix || myLat == null || myLng == null) return 0;
    final lat = myLat!, lng = myLng!;
    var n = 0;
    for (final s in stations) {
      if (s.call == myFullCall) continue;
      if (s.distKm(lat, lng) <= radiusKm) n++;
    }
    return n;
  }

  /// 读一次手机电量（**自节流**：默认 30 秒内不重复读）。
  ///
  /// 30 秒是刻意的：电量是"分钟级"的量，读得太勤只是在耗电（每次都是一趟平台通道），
  /// 读得太懒又会出现"盒子上的数字与状态栏差一截"。`force` 留给"马上就要用到"的场合。
  Future<void> _refreshBattery({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _batteryAt != null &&
        now.difference(_batteryAt!).inSeconds < 30) {
      return;
    }
    _batteryAt = now;
    // 没人用这个数就别读：信标不带电量、盒子链路也没开、胶囊也没在显示它
    // → 跳过这趟平台通道
    if (!beaconIncludeBattery &&
        !box.config.enabled &&
        notifLiveText != 'batt') {
      return;
    }
    try {
      final v = await loc.getBatteryLevel();
      if (v >= 0) _battery = v;
      final ch = await loc.chargingNow();
      if (ch != null) _charging = ch;
      _checkLowBattery();
    } catch (_) {
      // 读不到就保持上一次的值（-1 = 未知），界面/盒子上会如实写 `--`
    }
  }

  /// 低电量提醒：20% / 10% / 5% 各提一次，满足任一条件就不提 ——
  /// 在充电、已经开着省电模式、电量回到 25% 以上（阈值留 5 个点避开抖动）。
  void _checkLowBattery() {
    // 用户关掉了「电量低时问要不要开省电」：到此为止，弹窗与提示都不再出。
    if (!lowBatteryAsk) return;
    final level = _battery;
    if (level < 0) return;
    if (_charging == true || powerSave || level > 25) {
      _lowBatteryWarned = -1;
      return;
    }
    if (level > 20) return;
    final band = level <= 5 ? 5 : (level <= 10 ? 10 : 20);
    if (_lowBatteryWarned != -1 && band >= _lowBatteryWarned) return;
    _lowBatteryWarned = band;
    onLowBattery?.call(level);
  }

  /// 盒子的 APRS-IS passcode 是不是
  ///
  /// 为什么用 [filterRadius] 而不是盒子自己的半径：这条数据表达的是
  /// 「**手机**这侧看到谁」——两边半径一致反而让盒子上的列表与它自己收到的
  /// 永远一样，失去了"对照"的意义（盒子在 bt 模式下更是完全没有这份数据）。
  /// 距下次**自动上报**还有多少秒（盒子仪表盘的"UPLOAD"进度条用）。
  ///
  /// 返回 -1 = 当前不会自动上报（手动模式 / 链路不可用），盒子会写 `manual` ——
  /// 与首页那根上报横杠同一个判据（[canAutoBeacon]），不另立一套。
  int? _boxUploadInSec() {
    if (!canAutoBeacon) return -1;
    final since = DateTime.now().difference(_lastBeacon).inSeconds;
    final left = beaconIntervalNow - since;
    return left < 0 ? 0 : left;
  }

  void _pushBoxNearby() {
    if (!myHasFix || myLat == null || myLng == null) {
      box.pushNear(const []);   // 没定位就说清楚：清空，别让盒子留着旧列表
      return;
    }
    final lat = myLat!, lng = myLng!;
    final list = nearbyStations(filterRadius.toDouble(), limit: 8);
    final rows = <BoxNearRow>[];
    for (final st in list) {
      if (st.call == myFullCall) continue;
      rows.add(BoxNearRow(
        call: st.call,
        distM: (st.distKm(lat, lng) * 1000).round(),
        brg: st.bearingFrom(lat, lng).round(),
        ageSec: DateTime.now().difference(st.lastHeard).inSeconds,
        comment: st.comment ?? '',
      ));
    }
    box.pushNear(rows);
  }

  bool beaconBarDetailed = true;

  void setBeaconBarDetailed(bool v) {
    beaconBarDetailed = v;
    persist();
    _notify();
  }

  /// 历史轨迹（按天落盘的台账）是否记录。**默认关** —— 用户 2026-10-22：
  /// 「历史轨迹默认不开启，需要开启后才能记录」。
  ///
  /// 台账写的是几点在哪、走了多远，属于会留在设备上的位置历史；默认不写，
  /// 谁要翻账谁自己打开（入口在设置 → 历史轨迹那一页）。关掉之后已经记下的
  /// 那些天照旧可看可删，只是不再往上追加。
  bool trackLogOn = false;

  void setTrackLogOn(bool v) {
    if (trackLogOn == v) return;
    trackLogOn = v;
    persist();
    _notify();
  }

  /// 关闭窗口时是否收进系统托盘（只有桌面三平台有托盘）。
  ///
  /// **默认开**：桌面版关窗口本来是退出，而开着 APRS 的人多半想让它继续在
  /// 后台收报文，一关窗口就把两条链路全断掉太粗暴。真要退出走托盘菜单里的
  /// 「退出」，或者把这一档关掉，恢复成「关窗口 = 退出」。
  /// 手机与 Web 上没有托盘，这一档在那里不参与任何判断。
  bool closeToTray = true;

  void setCloseToTray(bool v) {
    if (closeToTray == v) return;
    closeToTray = v;
    persist();
    _notify();
  }

  /// 本次里程（公里）：从**本次开启信标**（或本次启动）起走过的距离。
  double tripMileageKm = 0;

  /// 累计总里程（公里）：跨重启累计，持久化在 [SharedPreferences]。
  double totalMileageKm = 0;

  /// 累计里程落盘节流：定位回调约 1Hz，每次都写盘会让存储抖动。
  DateTime _lastMileageSave = DateTime.fromMillisecondsSinceEpoch(0);

  int _battery = -1; // 电量百分比（-1 未知）

  /// 手机是不是在充电（null = 这个平台没说）。
  ///
  /// 只给低电量提醒用：「电量 18%」边充着电边弹提醒只会招烦。拿不到就不当
  /// 作阻断条件（宁可多重提醒一次，也不要该提醒时不提醒）。
  bool? _charging;

  /// 低电量提醒的回调（外壳挂上来，用 ScaffoldMessenger 弹一条）。
  ///
  /// AppState 不碰 UI，所以这里只留口子。null = 没人要这个提醒（比如测验 / 无外壳）。
  void Function(int level)? onLowBattery;

  /// 已经提醒过的电量档（-1 = 这一轮还没提过）。
  ///
  /// 台阶是 20 / 10 / 5：一次掉一格才再提一次，否则电量在 19% 上下浮就会反复弹。
  int _lowBatteryWarned = -1;

  /// 手机电量（%）；-1 = 未知（没权限 / 还没读到）。
  int get battery => _battery;

  /// 电量的读取时刻（null = 从没读到过）。
  DateTime? get batteryAt => _batteryAt;

  DateTime? _batteryAt;

  /// **强制接受网络定位自动上报**（默认关）。
  ///
  /// 关着时（默认）：粗定位（网络 / 基站 / 被动）期间自动上报暂停（见 [canAutoBeacon]）。
  /// 这是 v1.6.163 按用户反馈加的，理由是粗点常年偏几百米、发出去的是个错坐标。
  ///
  /// 打开后：粗点也能触发自动上报。给的是「**手里这台设备没有 GPS**」那类场景
  /// （平板 / 只有网络定位的机器、长期室内）—— 对他们来说可选的位置只剩网络定位，
  /// 一律不发等于自动上报这个功能整个不存在。
  ///
  /// ⚠ 它**只放开「自动上报」这一道闸**，不动任何位置质量闸（GPS 新鲜度 / 跳变 /
  /// 静止防抖滑窗 / 轨迹与过滤中心仍然把粗点当噪声，见 [_onFix]）—— 也就是说
  /// 这个开关不会让地图与轨迹重新乱跳，它只决定「粗点能不能被发出去」。
  bool beaconForceCoarse = false;

  // ─── 智能信标（按速度分档：不同速度 → 不同上报间隔 + 信标图标）───
  bool smartBeaconEnabled = false;
  /// 速度档列表（升序，首档 minSpeed==0 为静止档）。空串 symbol 沿用 mySymbol。
  final List<SmartBeaconTier> smartTiers = [];

  /// 默认分档方案：
  /// 静止(<5km/h)→300s；步行(≥5)→120s 人形；城市(≥20)→60s 汽车；高速(≥70)→30s 汽车。
  /// 距离档的取值口径：约等于「这一档速度在一个上报间隔内走的路程」，
  /// 也就是「该发下一个点了」的自然位置 —— 比按面积/拍脑袋好解释，
  /// 用户看到「步行 120s / 250m 或」时直觉也对得上（1.4m/s × 120s ≈ 170m）。
  static List<SmartBeaconTier> defaultSmartTiers() => [
        // 静止/步行档的转弯阈值留 0（关闭）：低速时 GPS 航向本身就不稳
        // （见 _applySelfFix 里「低速用指南针补航向」那段），按角度判会乱触发。
        // 每一档都可以在设置页里自己改（0 = 关，10~180°）。
        SmartBeaconTier(minSpeed: 0, intervalSec: 300, symbol: '', minDistM: 200),
        SmartBeaconTier(minSpeed: 5, intervalSec: 120, symbol: '[', minDistM: 250),
        // 城市 45°：每个路口都是 90°，45° 只抓真正的转向，不会每个路口都发。
        SmartBeaconTier(
            minSpeed: 20, intervalSec: 60, symbol: '>', minDistM: 400, minTurnDeg: 45),
        // 高速 30°：出口匝道、大弯这类「航向连续变化」才是要补的点。
        SmartBeaconTier(
            minSpeed: 70, intervalSec: 30, symbol: '>', minDistM: 700, minTurnDeg: 30),
      ];

  void _ensureSmartTiers() {
    if (smartTiers.isEmpty) smartTiers.addAll(defaultSmartTiers());
  }

  void _normalizeSmartTiers() {
    if (smartTiers.isEmpty) {
      smartTiers.addAll(defaultSmartTiers());
      return;
    }
    // 首档恒为静止档（0）
    smartTiers.first.minSpeed = 0;
    // 移动档最低速度至少 1，间隔下限 5 秒
    for (int i = 1; i < smartTiers.length; i++) {
      final t = smartTiers[i];
      if (t.minSpeed < 1) t.minSpeed = 1;
      if (t.intervalSec < 5) t.intervalSec = 5;
    }
    // 距离打点：0 = 关闭；否则夹到 20m~20km（低于 20m 比 GPS 噪声还小，
    // 会退化成「每个点都发」，白占信道；上限只是防手输多打一个零）
    for (final t in smartTiers) {
      if (t.minDistM != 0) {
        t.minDistM = t.minDistM < 20 ? 20 : (t.minDistM > 20000 ? 20000 : t.minDistM);
      }
      // 转弯打点：0 = 关；否则 10°~180°（小于 10° 落在 GPS 航向噪声里，
      // 会退化成「每个点都发」；超过半圈没有意义）
      if (t.minTurnDeg != 0) {
        t.minTurnDeg =
            t.minTurnDeg < 10 ? 10 : (t.minTurnDeg > 180 ? 180 : t.minTurnDeg);
      }
    }
    smartTiers.sort((a, b) => a.minSpeed.compareTo(b.minSpeed));
  }

  void setSmartBeaconOn(bool v) {
    smartBeaconEnabled = v;
    _ensureSmartTiers();
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  void resetSmartTiers() {
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    persist();
    _notify();
  }

  /// 新增一个移动速度档（阈值自动取当前最大 +10，缺省从 ≥10 起步）
  void addSmartTier() {
    _ensureSmartTiers();
    var next = 10;
    for (final t in smartTiers) {
      if (t.minSpeed >= next) next = t.minSpeed + 10;
    }
    smartTiers.add(SmartBeaconTier(
        minSpeed: next, intervalSec: 60, symbol: '', minDistM: 400, minTurnDeg: 45));
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  /// 更新某一档（index==0 为静止档，threshold 锁死为 0）
  void updateSmartTier(int index, SmartBeaconTier tier) {
    if (index < 0 || index >= smartTiers.length) return;
    smartTiers[index] = tier;
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  /// 删除某一档（静止档 index==0 不可删）
  void removeSmartTier(int index) {
    if (index <= 0 || index >= smartTiers.length) return;
    smartTiers.removeAt(index);
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  /// 智能信标开启时，按当前速度命中的档位；关闭或列表空返回 null
  SmartBeaconTier? get activeSmartTier {
    if (!smartBeaconEnabled || smartTiers.isEmpty) return null;
    final speed = mySpeed ?? 0; // 无速度按静止处理
    SmartBeaconTier? hit;
    for (final t in smartTiers) {
      if (t.minSpeed <= speed) {
        hit = t;
      } else {
        break; // 已升序排序，后续阈值更大
      }
    }
    return hit ?? smartTiers.first;
  }

  /// 实际上报间隔（秒）：纯网络用专用固定间隔；智能信标按速度取档；否则固定间隔
  int get beaconIntervalNow => locationMode == 'network'
      ? beaconNetInterval
      : (activeSmartTier?.intervalSec ?? beaconInterval);

  /// 实际生效的**距离打点**门限（米）：0 = 只用定时。
  /// 只有智能信标才有这一项 —— 固定间隔模式与**纯网络模式**都保持「纯定时」。
  int get beaconMinDistNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minDistM ?? 0);

  /// 实际生效的**转弯打点**阈值（度）：0 = 只用定时/距离。
  /// 纯网络下航向不可靠，同样不用。
  int get beaconMinTurnNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minTurnDeg ?? 0);

  /// 自上次**真的发出去**以来，航向变化了多少度（0~180，最小夹角）。
  ///
  /// 两个容易写错的地方，都在 [TurnDotDetector] 里收口：
  ///  * **角度要环绕**：359° → 1° 是转了 2°，不是 358°。直接相减会让「几乎没转」
  ///    判成「转了大半圈」，于是每个点都触发（见 `fold180`）。
  ///  * **没有航向/没发过 → 返回 0**（不触发）：宁可少补一个点，也不要在航向
  ///    未知时乱发。
  ///
  /// v1.6.174 起这个值取自 [TurnDotDetector]，多了一道**物理门**：一帧就跳
  /// 40°/秒以上（多径反射、地库出口那个量级）的航向不会参与判断，也不会被钉成
  /// 新基准。理由与实测数据见 lib/turn_dot.dart 的文件头。
  double get beaconTurnDeg => _turnDot.deviationDeg;

  /// 距上次**真的发出去**过了多少秒（没发过时返回 0）。
  int get beaconSecsSinceLast {
    final s = DateTime.now().difference(_lastBeacon).inSeconds;
    return s > 0 ? s : 0;
  }

  /// 距离判据还差多少米（0 = 没开距离打点，或已经达到）。
  double get beaconDistToGoM {
    final need = beaconMinDistNow;
    if (need <= 0 || !myHasFix) return 0;
    final d = need - beaconDistMovedM;
    return d > 0 ? d : 0;
  }

  /// 转弯判据的两个「闸」—— 在详细状态栏里要如实摆出来，否则用户会以为
  /// 转个弯就发，而实际上低速（<5 km/h）与刚发过（<20s）时它根本不参与判断。
  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

  /// 转弯判据的距离？不是 —— 是它距「可以参与判断」还差多少秒（0 = 已就绪）。
  int get beaconTurnGateSecLeft {
    final left = turnGateSec - beaconSecsSinceLast;
    return left > 0 ? left : 0;
  }

  /// 自上次**真的发出去**以来移动了多远（米）。
  ///
  /// 与 `_lastBeacon`（时间）成对：两者都在发送成功后更新，所以这个距离
  /// 就是「本次要不要因为『走够了』再发一个」的判据。
  /// 还没发过（或没有定位）时返回 0 —— 此时时间判据会先行，不会漏报。
  double get beaconDistMovedM {
    final la = _lastBeaconLat;
    final ln = _lastBeaconLng;
    if (la == null || ln == null || !myHasFix) return 0;
    return haversine(la, ln, myLat!, myLng!) * 1000;
  }

  /// 纯网络定位模式下使用的台站符号（issue #21-6）；空串 = 仍用 [mySymbol]。
  ///
  /// 为什么单独一个：网络点与 GPS 点精度差一个量级，而**符号是唯一能让别人
  /// （与自己回头看轨迹时）分辨「这个位是网络标的」的字段**。
  /// 默认空串 = 完全保持旧行为，不动老用户的报文。
  String networkSymbol = '';

  void setNetworkSymbol(String v) {
    networkSymbol = v;
    persist();
    _notify();
  }

  /// 实际生效的信标符号：智能档指定了符号则用之，否则用「我的符号」
  String get beaconSymbolNow {
    final tier = activeSmartTier;
    if (tier != null && tier.symbol.isNotEmpty) return tier.symbol;
    // 纯网络定位时可以单独指定一个符号（issue #21-6）：网络点可能偏几百米到
    // 几公里，用与 GPS 档不同的符号能让别人（与自己看历史轨迹时）一眼分出来
    // 「这是网络定位标的位」。留空 = 仍然用 mySymbol（旧行为）。
    if (locationMode == 'network' && networkSymbol.isNotEmpty) {
      return networkSymbol;
    }
    return mySymbol;
  }

  void setBeaconEnabled(bool v) {
    // 开启自动上报 = 开始把位置发到公开网络/空中 → 先过单独同意
    // （用户协议 V2.0 附件一 / 5.3）。已同意就直接放行。
    if (v &&
        !ensureConsent(beaconConsentScopes,
            then: () => setBeaconEnabled(true))) {
      return;
    }
    // 开启信标 = 开始新一次上报会话 → 本次里程从零重新累计
    if (v && !beaconEnabled) _resetTripMileage();
    beaconEnabled = v;
    persist();
    _notify();
  }

  void setBeaconInterval(int seconds) {
    beaconInterval = seconds < 5 ? 5 : seconds;
    persist();
    _notify();
  }

  /// 纯网络模式的专用上报间隔（见 [beaconNetInterval]）
  void setBeaconNetInterval(int seconds) {
    beaconNetInterval = seconds < 30 ? 30 : seconds;
    persist();
    _notify();
  }

  void setBeaconIncludeSpeed(bool v) {
    beaconIncludeSpeed = v;
    persist();
    _notify();
  }

  /// 信标是否带上卫星数（见 [beaconIncludeSats]）。
  void setBeaconIncludeSats(bool v) {
    beaconIncludeSats = v;
    persist();
    _notify();
  }

  // ─── On-Air Friends（在线守听）───

  OnAirInfo get onAirInfo =>
      OnAirInfo(freq: onAirFreq, mode: onAirMode, extra: onAirExtra);

  /// 卡片要不要出现：只要启用了**APRS 服务器类型**的链路（APRS-IS / APRSNETCN），
  /// 且本机呼号是合法呼号。射频链路（TNC / 声卡 / PKWDWPL）不显示 —— 那几条
  /// 链路上没有人替你汇总友台。
  bool get onAirVisible => (aprsIsOn || acnOn) && isValidCallsign(myCall);

  /// 服务器链路是否在线（卡片置灰与提示「需连接 APRS 服务器」靠它）。
  bool get onAirServerUp => isUp(srcAprsIs) || isUp(srcAcn);

  /// 在线友台（已开启、未过期）。自己不算。
  List<OnAirFriend> get onAirFriends => filterOnAirByDistance(
        onAirFriendsOf(
          stations,
          self: myFullCall,
          ttl: Duration(minutes: onAirTtlMinutes.clamp(1, 1440)),
        ),
        myLat: myLat,
        myLng: myLng,
        maxKm: onAirMaxKm,
      );

  /// 开关。关掉只影响**之后**的信标（已经发出去的那些收不回来）。
  void setOnAirOn(bool v) {
    if (onAirOn == v) return;
    onAirOn = v;
    persist();
    _notify();
    if (v) _publishOnAirNow();
  }

  /// 兼容 2.1.5 及更早：信标备注里同时保留旧的 `OAF:` 段。
  void setOnAirTtlMinutes(int v) {
    final n = v.clamp(1, 1440);
    if (onAirTtlMinutes == n) return;
    onAirTtlMinutes = n;
    persist();
    _notify();
  }

  void setOnAirMaxKm(int v) {
    final n = v.clamp(0, 20000);
    if (onAirMaxKm == n) return;
    onAirMaxKm = n;
    persist();
    _notify();
  }

  void setOnAirLegacyCompat(bool v) {
    if (onAirLegacyCompat == v) return;
    onAirLegacyCompat = v;
    persist();
    _notify();
  }

  /// 保存守听信息。频率归一成 `145.500` 这类写法；填不成返回 false（界面提示一句，
  /// 不把错的值存下来）。
  ///
  /// 存完立刻尝试发一帧信标：用户改完守在哪个频点，等下一个周期才出去这件事
  /// 很难自证（他没在本机日志里看到）。发不出去（没连接 / 没开自动上报 / 没定位）
  /// 就什么都不做，下一个信标自然会带上。
  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) {
    final f = normalizeOnAirFreq(freq);
    if (freq.trim().isNotEmpty && f.isEmpty) return false;
    final m = mode.trim().isEmpty ? 'FM' : mode.trim().toUpperCase();
    // 模式要能写进 `OAF:` 段（收端按同一份规则解析），不合就不存
    if (!isValidOnAirMode(m)) return false;
    onAirFreq = f;
    onAirMode = m;
    onAirExtra = extra.trim();
    persist();
    _notify();
    _publishOnAirNow();
    return true;
  }

  /// 收到标准 QSY 报文后，一键把本机守听频率设为该频点并开始广播。
  ///
  /// 与 [saveOnAir] 的区别：QSY 是**对方明确请求**，所以这里顺手把 On-Air
  /// 开关打开（否则只改了本机字段、对方仍然看不到你搬过去），并把新的频率
  /// 立刻带进下一帧信标。频率非法返回 false。
  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  }) {
    final f = normalizeOnAirFreq(freq);
    if (f.isEmpty) return false;
    final m = mode.trim().isEmpty ? 'FM' : mode.trim().toUpperCase();
    if (!isValidOnAirMode(m)) return false;
    onAirFreq = f;
    onAirMode = m;
    // 音调/偏移并入「附加参数」（UI 只有一个附加参数框）；旧内容保留在后面。
    if (tone.isNotEmpty || offset.isNotEmpty) {
      final head = [tone, offset].where((x) => x.isNotEmpty).join(' ');
      final tail = onAirExtra.trim();
      onAirExtra = tail.isEmpty ? head : '$head $tail';
    }
    onAirOn = true;
    persist();
    _notify();
    _publishOnAirNow();
    _updateNotification();
    return true;
  }

  /// 能发就立刻带出去一帧（受「自动上报 + 已确认 + 同意」那几道闸管），
  /// 返回这一帧到底发了没有。
  bool _publishOnAirNow() {
    if (!onAirOn || onAirFreq.isEmpty) return false;
    if (!canAutoBeacon) return false;
    sendBeacon();
    return true;
  }

  // ─── 卫星 QSO（星历 + 过境时间）───

  /// 星历里那几颗星（解析自 [satTleText] 加 [satCustomTles]；原文没变就不重解析）。
  List<Tle> get satTles {
    final all = <String>[for (final c in satCustomTles) c, satTleText].join('\n');
    if (_satTlesOf != all) {
      _satTlesOf = all;
      _satTles = all.trim().isEmpty ? const [] : Tle.parseList(all);
    }
    return _satTles;
  }

  /// 加一条他自己填的星历；三行解析不通返回 false（不存坏的）。
  bool addSatCustomTle(String blob) {
    final lines = blob
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trimRight())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    if (lines.length < 3) return false;
    final t = Tle.parse(lines[0], lines[1], lines[2]);
    if (t == null) return false;
    final name = normalizeSatName(t.name);
    if (name.isEmpty) return false;
    // 同名的不重复存：再填一次就是替换（星历会更新）
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != name) c,
      '${t.name}\n${t.line1}\n${t.line2}',
    ];
    _satTlesOf = '';
    persist();
    _notify();
    return true;
  }

  /// 删掉一条自己加的（同步下来的那份不受影响）。
  void removeSatCustomTle(String name) {
    final n = normalizeSatName(name);
    final before = satCustomTles.length;
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != n) c,
    ];
    if (satCustomTles.length == before) return;
    if (normalizeSatName(satName) == n) {
      satName = '';
      satPassIndex = 0;
    }
    _satTlesOf = '';
    persist();
    _notify();
  }

  /// 这条星是不是他自己加的（界面上给删除按钮用）。
  bool satIsCustom(String name) {
    final n = normalizeSatName(name);
    for (final c in satCustomTles) {
      if (normalizeSatName(c.split('\n').first) == n) return true;
    }
    return false;
  }

  /// 选中的那颗星；没选或者星历里没有，返回 null。
  Tle? get satSelected {
    if (satName.isEmpty) return null;
    for (final t in satTles) {
      if (normalizeSatName(t.name) == satName) return t;
    }
    return null;
  }

  /// 过境窗口：往后看多久。三天够约，也不会让界面列出一屏。
  static const Duration satPassWindow = Duration(days: 3);

  /// 窗口内能听到的过境（最高仰角 ≥ 10°），一分钟缓存。
  List<SatPass> _satPasses = const [];
  String _satPassesKey = '';

  List<SatPass> satPasses() {
    final t = satSelected;
    if (t == null) return const [];
    final lat = myLat;
    final lng = myLng;
    if (lat == null || lng == null) return const [];
    final now = DateTime.now().toUtc();
    final key = '$satName|${lat.toStringAsFixed(2)}|${lng.toStringAsFixed(2)}'
        '|${now.millisecondsSinceEpoch ~/ 60000}';
    if (key == _satPassesKey) return _satPasses;
    _satPassesKey = key;
    // 往回看 20 分钟：正在进行的过境要从**真实 AOS** 开始算。
    // 否则 nextPass 会把「已在地平线之上」当成从 now 升起，
    // 每过一分钟 AOS/进度就被重置一次，看起来像同一过境被切成很多次。
    const lookback = Duration(minutes: 20);
    final all = passesWithin(
      t,
      lat,
      lng,
      from: now.subtract(lookback),
      within: satPassWindow + lookback,
      minElevationDeg: 10,
    );
    _satPasses = [
      for (final p in all)
        if (!p.los.isBefore(now)) p,
    ];
    return _satPasses;
  }

  /// 当前选中的那个过境；窗口里没有那么多个就是 null。
  SatPass? get satPickedPass {
    final list = satPasses();
    if (list.isEmpty) return null;
    final i = satPassIndex.clamp(0, list.length - 1);
    return list[i];
  }

  /// 下一次过境（= 选中的那个）。留个名字给旧调用点。
  SatPass? satNextPass() => satPickedPass;

  void setSatPassIndex(int i) {
    if (i == satPassIndex) return;
    satPassIndex = i < 0 ? 0 : i;
    persist();
    _notify();
    if (satQsoOn) _publishOnAirNow();
  }

  /// 要写进信标的那一段；写不了（没开、没星、没定位、24 小时内不过境）返回 null。
  SatQso? get satQso {
    if (!satQsoOn) return null;
    final p = satPickedPass;
    if (p == null) return null;
    return SatQso.of(satName, p.tca);
  }

  void setSatQsoOn(bool v) {
    if (satQsoOn == v) return;
    satQsoOn = v;
    persist();
    _notify();
    if (v) _publishOnAirNow();
  }

  /// 开/关 APRS 卫星模式。只影响射频路径与界面，不改用户的星历/过境选择。
  void setSatelliteMode(bool v) {
    if (satelliteMode == v) return;
    satelliteMode = v;
    if (v) {
      // 卫星与精简/轻便是并列模式：进卫星就退出它们，并落到 2.0 地图外壳。
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.sheet);
    }
    applySavedTheme();
    persist();
    _notify();
    _updateNotification();
  }

  /// 卫星模式下射频报文的路径（默认 ARISS）。
  void setSatPath(String v) {
    final t = v.trim().toUpperCase();
    if (satPath == t) return;
    satPath = t;
    persist();
    _notify();
  }

  /// 卫星亚音（仅读数；APRS 卫星一般不用）。
  void setSatTone(String v) {
    final t = v.trim();
    if (satTone == t) return;
    satTone = t;
    persist();
    _notify();
  }

  /// 卫星上行 / 下行频率（MHz）。非法值忽略。
  void setSatFreqs({double? up, double? down}) {
    bool ok(double? x) => x != null && x > 0 && x <= 6000;
    var changed = false;
    if (ok(up) && satUpMhz != up) {
      satUpMhz = up!;
      changed = true;
    }
    if (ok(down) && satDownMhz != down) {
      satDownMhz = down!;
      changed = true;
    }
    if (!changed) return;
    persist();
    _notify();
  }

  /// 选一颗星。星名归一后不在星历里就不改（界面上本来也只能选到列表里的）。
  void setSatName(String name) {
    final n = normalizeSatName(name);
    if (n == satName) return;
    satName = n;
    satPassIndex = 0;
    persist();
    _notify();
    if (satQsoOn) _publishOnAirNow();
  }

  /// 首次同步时默认收藏的业余卫星关键字（匹配 Celestrak 名字即可）。
  static const List<String> satFavoriteDefaults = [
    'ISS',
    'NO-84',
    'PSAT',
    'PCSAT',
    'SO-50',
    'AO-91',
    'AO-92',
    'PO-101',
    'DIWATA',
    'AO-27',
    'FOX-1',
  ];

  bool isSatFavorite(String name) =>
      satFavorites.contains(normalizeSatName(name));

  void toggleSatFavorite(String name) {
    final n = normalizeSatName(name);
    if (n.isEmpty) return;
    if (satFavorites.contains(n)) {
      satFavorites = [
        for (final f in satFavorites)
          if (f != n) f,
      ];
    } else {
      satFavorites = [...satFavorites, n];
    }
    persist();
    _notify();
  }

  void setSatAutoDoppler(bool v) {
    if (satAutoDoppler == v) return;
    satAutoDoppler = v;
    persist();
    _notify();
  }

  /// 过境列表点一条：切星并选中那一条（按 AOS 对齐，索引不会错位）。
  void selectSatPass(String name, DateTime aos) {
    setSatName(name);
    final list = satPasses();
    final i = list.indexWhere((p) => p.aos.isAtSameMomentAs(aos));
    if (i >= 0) setSatPassIndex(i);
  }

  /// 同步星历（Celestrak 的业余卫星组，TLE 文本）。
  ///
  /// 失败不抛异常，把原因写进 [satError] 并返回 false；拿到旧的那份也继续能用，
  /// 所以断网只是「没更新」，不是「用不了」。
  Future<bool> syncSatEphemeris() async {
    if (satSyncing) return false;
    satSyncing = true;
    satError = '';
    _notify();
    try {
      final text = await httpSend(
        'GET',
        Uri.parse(
          'https://celestrak.org/NORAD/elements/gp.php?GROUP=amateur&FORMAT=tle',
        ),
        timeout: const Duration(seconds: 25),
      );
      final list = Tle.parseList(text);
      if (list.isEmpty) {
        satError = 'empty';
        return false;
      }
      satTleText = text;
      satSyncedAt = DateTime.now().toUtc().toIso8601String();
      // 第一次同步且没有收藏：按关键字预置一批常用业余/APRS 卫星，
      // 否则过境页默认空着，用户不知道要收藏什么。
      if (satFavorites.isEmpty) {
        final fav = <String>[];
        for (final t in list) {
          final n = normalizeSatName(t.name);
          if (n.isEmpty || fav.contains(n)) continue;
          if (satFavoriteDefaults.any((k) => n.contains(k))) fav.add(n);
        }
        satFavorites = fav;
        if (satName.isEmpty && fav.isNotEmpty) satName = fav.first;
      }
      // 选中的那颗没了（退役 / 改名），就清空选择，别让它一直算不出来。
      if (satName.isNotEmpty && satSelected == null) satName = '';
      persist();
      return true;
    } catch (e) {
      satError = '$e';
      return false;
    } finally {
      satSyncing = false;
      _notify();
    }
  }

  void setBeaconIncludeCourse(bool v) {
    beaconIncludeCourse = v;
    persist();
    _notify();
  }

  /// 设置独立状态报文的文本（见 [aprsStatusText]）。不发送，只存。
  void setAprsStatusText(String v) {
    aprsStatusText = v;
    persist();
    _notify();
  }

  void setBeaconIncludeBattery(bool v) {
    beaconIncludeBattery = v;
    persist();
    _notify();
  }

  // ─── 位置报文的数据扩展（功率 / 天线高度 / 增益）───
  //
  // 由用户在「电台设置 → 台站备注」下方填写，**留空即不发送那一项**
  // （不是发 0）：空值发出去等于向全网宣告一个假的「0 瓦」，
  // 比不发更糟 —— 对方无法区分「没填」和「真的是 0」。
  //
  // 高度（`/A=`）**不在这里**：它跟随定位的海拔自动发送（见 `_beaconComment`）。
  // 下面这个 `beaconAntennaHeightFt` 是**另一个量**，务必别混
  // （规范原文特意强调 "not above ground or sea level"）：
  //   * `/A=`（自动）→ 台站**海拔**；
  //   * [beaconAntennaHeightFt] → PHG 的 h 码位：天线高于**当地平均地面**多少英尺。

  /// 发射功率（瓦），PHG 的 p 码位。null = 不发 PHG。
  double? beaconPowerW;

  /// 天线有效高度（英尺，高于当地平均地面），PHG 的 h 码位。
  ///
  /// 为什么没有独立开关：PHG 是**一个** 7 字节字段，四个码位必须同时给。
  /// 用户填了功率与增益、却没填天线高度时，这里按 0 档（10 英尺）编码，
  /// 并在设置页把该档实际值回显出来，不静默编造。
  double? beaconAntennaHeightFt;

  /// 天线增益（dB），PHG 的 g 码位。
  double? beaconGainDb;

  /// 手填海拔（米），**覆盖**定位海拔；null = 用定位的（默认）。
  ///
  /// 为什么需要覆盖：定位给的海拔在不少机型上不可用（无气压计、室内、
  /// 只有网络定位时干脆没有），而台站的实际海拔是用户查得到的确定值。
  /// 语义刻意做成「留空 = 跟着定位走」：默认行为与改动前完全一致，
  /// 想手填的人填了就生效，不必在两个开关之间做选择。
  double? beaconAltOverrideM;

  /// 方向性（PHG 的 d 码位）**刻意不做成设置项**：它描述定向天线的朝向，
  /// 而本应用面向的是移动/固定台站，绝大多数是全向天线；多一个「朝向」
  /// 下拉只是增加误填的机会。编码时固定用 0（全向）。
  /// 将来若要支持定向台站，在这里加一个字段并把
  /// `AprsPhg.directivityCode(isOmni: false, deg: …)` 接上即可。

  /// 手填海拔（null = 恢复跟随定位）
  void setBeaconAltOverride(double? m) {
    beaconAltOverrideM = m;
    persist();
    _notify();
  }

  void setBeaconPower(double? w) {
    beaconPowerW = w;
    persist();
    _notify();
  }

  void setBeaconAntennaHeight(double? ft) {
    beaconAntennaHeightFt = ft;
    persist();
    _notify();
  }

  void setBeaconGain(double? db) {
    beaconGainDb = db;
    persist();
    _notify();
  }

  /// 三个 PHG 输入项（功率 / 天线高度 / 增益）是否**任一**已填。
  ///
  /// 单一出口：设置页回显、位置报文组装与「发射」按钮都读它 —— 三处各写
  /// 一份条件必然漂，而本功能的约定就是「填任一项即附上固定 7 字节的
  /// `PHGphgd`」。
  bool get hasPhg =>
      beaconPowerW != null ||
      beaconAntennaHeightFt != null ||
      beaconGainDb != null;

  /// 设置页的回显：实际会被编进报文的 `PHGphgd`（四个码位一起给）。
  ///
  /// 由 [AprsPhg] 的量化表反推，而不是另写一份 —— 两处各写一份必然漂。
  String get phgPreview {
    if (!hasPhg) return '';
    return AprsPhg.encode(
      watts: beaconPowerW ?? 0,
      heightFeet: beaconAntennaHeightFt ?? 0,
      gainDb: beaconGainDb ?? 0,
    );
  }

  /// 实际用于 `/A=` 的海拔（米）：手填优先，否则用定位的；都没有则 null。
  ///
  /// 单一出口：[_beaconComment] 与设置页回显都读它，不会出现
  /// 「显示的是一个值、发出去的是另一个」。
  double? get effectiveAltM => beaconAltOverrideM ?? myAlt;

  /// 当前将发出的 `/A=` 片段（没有可用海拔时为空串）。
  String get autoAltExtension {
    final a = effectiveAltM;
    if (a == null || a < 0) return '';
    final ft = (a / 0.3048).round().clamp(0, 999999);
    return '/A=${ft.toString().padLeft(6, '0')}';
  }

  /// 信标是否带上心率（见 [beaconIncludeHr]）。
  void setBeaconIncludeHr(bool v) {
    beaconIncludeHr = v;
    persist();
    _notify();
  }

  /// 信标是否带上本次里程（见 [beaconIncludeTripMileage]）。
  void setBeaconIncludeTripMileage(bool v) {
    beaconIncludeTripMileage = v;
    persist();
    _notify();
  }

  /// 信标是否带上累计总里程（见 [beaconIncludeTotalMileage]）。
  void setBeaconIncludeTotalMileage(bool v) {
    beaconIncludeTotalMileage = v;
    persist();
    _notify();
  }

  /// 强制接受网络定位自动上报（见 [beaconForceCoarse]）。
  ///
  /// 两个方向都记一条日志：这是**知情选择**，事后排查「轨迹怎么偏了几百米」时
  /// 日志里必须能看出「那一刻起用的就是网络定位」—— 否则只能靠猜。
  void setBeaconForceCoarse(bool v) {
    beaconForceCoarse = v;
    _log(
      LogLevel.warn,
      '信标',
      v
          ? '已打开「强制接受网络定位自动上报」：粗定位期间也会自动发射'
          : '已关闭「强制接受网络定位自动上报」：粗定位期间自动上报暂停',
    );
    persist();
    _notify();
    _updateNotification();
  }

  /// 记住心率带（连接成功后调用）：换机/重启后能一键重连同一台。
  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    persist();
    _notify();
  }

  /// 忘掉心率带。
  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    bleHr.forget();
    persist();
    _notify();
  }

  /// 开启/关闭佳明 LiveTrack 追踪（链接无效时返回 false，由 UI 提示）。
  Future<bool> setGarminOn(bool v) async {
    if (!v) {
      garmin.stop();
      garminOn = false;
      persist();
      _notify();
      return true;
    }
    final url = extractLiveTrackUrl(garminUrl);
    if (url == null) return false;
    final ok = await garmin.start(url);
    garminOn = ok;
    if (ok) garminUrl = url;
    persist();
    _notify();
    return ok;
  }

  /// 更新 APRS-IS 接收范围过滤
  void setFilter(double lat, double lng, int radiusKm) {
    filterLat = lat;
    filterLng = lng;
    filterRadius = radiusKm < 10 ? 10 : radiusKm;
    if (filterRadius >= 5000) AchievementCenter.instance.unlock('bigRadius'); // Big? Big!
    persist();
    _notify();
    // 重新连接以应用新过滤器
    _refreshFilter();
  }

  /// 应用过滤变更：两条链路共用一套规则，改完各自用新过滤器重连。
  void _refreshFilter() {
    final newFilter = filterString;
    if (isUp(srcAprsIs) && aprs.connected && _lastFilter != newFilter) {
      aprs.filter = newFilter;
      _log(LogLevel.info, '连接', '过滤规则变更，仅重连 APRS-IS: $newFilter');
      // Do not restart the RF link and accidentally revoke its session.
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
      unawaited(_connectAprsIs());
    }
    // 第二条链路也按这一套规则收：它在线时同样要用新过滤器重连，
    // 否则得等用户自己去点那张卡上的「重新连接」才生效。
    if (acnConnected && acnLink.filter != newFilter) {
      _log(LogLevel.info, 'APRSNETCN', '过滤规则变更，重连: $newFilter');
      unawaited(reconnectAcn());
    }
  }

  /// 公开：手动触发 APRS 过滤器刷新（设置面板调用）
  void refreshAprsFilter() => _refreshFilter();

  /// 两条互联网链路共用的过滤字符串（范围 + 群呼号，国家过滤在本地做）。
  ///
  /// APRS-IS 与 APRSNETCN SERVER 用同一套规则：同一个中心点、同一个半径、
  /// 同一份群呼号，在「服务器」页上只填一次。群呼号走 `b/`（呼号列表），
  /// 那是两边服务器都认的前缀 —— 认不出来的一条会让整条过滤器作废。
  String get filterString {
    var f =
        'r/${filterLat.toStringAsFixed(2)}/${filterLng.toStringAsFixed(2)}/$filterRadius';
    // 群呼号：b/call1/call2…，一条过滤器带 5 个，多的另起一条。
    final calls = chatGroups
        .map((g) => g.groupCall.trim().toUpperCase())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    for (var i = 0; i < calls.length; i += 5) {
      final end = i + 5 < calls.length ? i + 5 : calls.length;
      f += ' b/${calls.sublist(i, end).join('/')}';
    }
    // 双向网关必须额外请求**全部消息**（t/m）。
    //
    // 这是「网关不转发网络→信道」的根因：`r/lat/lng/r` 这个范围过滤器
    // 只投递**源台站位置在范围内**的报文。而 IS→RF 要转的恰恰是
    // 「远处的台站发给本地手台」的消息 —— 源台站在范围外，报文**根本
    // 到不了本机**，客户端也就无从转发。
    //
    // APRS-IS 规范：多个过滤器是**并集**（官方示例 `filter r/33/-97/200 t/n`
    // = 达拉斯附近 **加上** 全部 NWS 公告）；类型过滤器 `t/poimqstunw` 中
    // `m = Message`，且按类型**全量**投递、不受地理位置限制。
    // 因此这里追加 `t/m` 才能收到全球发给本地台站的消息。
    if (igateEnabled && igateTwoWay) f += ' t/m';
    return f;
  }

  /// 业余无线电呼号国家/地区前缀表（呼号首位前缀 → 国家）
  static const Map<String, List<String>> countryCallPrefixes = {
    'CN': ['B'],
    'KR': ['HL', 'DS', 'D7', '6K', '6L', '6M'],
    'JP': [
      'JA',
      'JB',
      'JC',
      'JD',
      'JE',
      'JF',
      'JG',
      'JH',
      'JI',
      'JJ',
      'JK',
      'JL',
      'JM',
      'JN',
      'JO',
      'JP',
      'JQ',
      'JR',
      'JS',
    ],
    'US': ['K', 'W', 'N', 'A'],
    'CA': ['VE', 'VA', 'VY'],
    'GB': ['G', 'M', '2', 'M6', '2E'],
    'DE': ['D', 'DL'],
    'FR': ['F'],
    'IT': ['I'],
    'ES': ['EA', 'EB', 'EC'],
    'RU': ['R', 'UA', 'UB', 'UC'],
    'AU': ['VK'],
    'NZ': ['ZL', 'ZM'],
    'BR': ['PY'],
    'AR': ['LU'],
    'MX': ['XE'],
    'ZA': ['ZS'],
    'IN': ['VU'],
    'TH': ['HS', 'E2'],
    'SG': ['9V'],
    'MY': ['9M', '9W'],
    'ID': ['YB', 'YC', 'YE'],
    'PH': ['DU', 'DV', '4F', '4G'],
    'TW': ['BV', 'BM', 'BN', 'BO'],
    'HK': ['VR'],
    'MO': ['XX'],
    'CN-UNKNOWN': [], // 占位避免空匹配
  };

  /// 国家/地区的中文名
  static const Map<String, String> countryNames = {
    'CN': '中国',
    'KR': '韩国',
    'JP': '日本',
    'US': '美国',
    'CA': '加拿大',
    'GB': '英国',
    'DE': '德国',
    'FR': '法国',
    'IT': '意大利',
    'ES': '西班牙',
    'RU': '俄罗斯',
    'AU': '澳大利亚',
    'NZ': '新西兰',
    'BR': '巴西',
    'AR': '阿根廷',
    'MX': '墨西哥',
    'ZA': '南非',
    'IN': '印度',
    'TH': '泰国',
    'SG': '新加坡',
    'MY': '马来西亚',
    'ID': '印度尼西亚',
    'PH': '菲律宾',
    'TW': '台湾',
    'HK': '香港',
    'MO': '澳门',
  };

  /// 台站数成就检测：达到 500 解锁
  void _checkStationAchievement() {
    if (stations.length >= 500) {
      AchievementCenter.instance.reach('flowerWorld', stations.length); // 花花世界
    }
  }

  /// 功能引导：**已看过**的引导 id 集合（见 lib/guide.dart）。
  ///
  /// 只记「看过」，文案与顺序都由代码给（l10n），所以这里不需要版本号：
  /// 改文案不会让用户重看一遍，改 id 才会。
  final Set<String> guideSeen = {};

  /// 这条引导是否已看过
  bool isGuideSeen(String id) => guideSeen.contains(id);

  /// 记下「已看过」（关闭提示卡时调）
  void markGuideSeen(String id) {
    if (!guideSeen.add(id)) return;
    persist();
  }

  /// 重置全部引导（设置里的「重新查看功能引导」）
  void resetGuides() {
    if (guideSeen.isEmpty) return;
    guideSeen.clear();
    persist();
  }

  /// 输入框历史最多留几条。
  ///
  /// 8 条的理由：面板是一屏能看全的高度，再多就只能滚动 —— 而这里存的是
  /// 「刚才用过的那几个」，翻到第 9 条的场景基本不存在。
  static const int historyLimit = 8;

  /// 数据包页搜索框最近搜过的词，新的在前。
  ///
  /// 这两个列表（搜索词 / 服务器地址）是同一套东西：输入框右侧的「最近用过的」
  /// 按钮读它们，见 lib/input_history.dart。存成 List 而不是 Set，因为顺序本身
  /// 就是信息（最近用过的排最前）。
  final List<String> packetSearchHistory = [];

  /// 最近连过的服务器地址，新的在前。
  final List<String> serverHistory = [];

  /// 取某个输入框的历史列表。
  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? serverHistory : packetSearchHistory;

  /// 记一条输入历史（去两端空白，重复的提到最前，最多 [historyLimit] 条）。
  void rememberInput(InputHistory which, String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    final list = historyOf(which);
    if (list.isNotEmpty && list.first == v) return;
    list.remove(v);
    list.insert(0, v);
    if (list.length > historyLimit) list.removeRange(historyLimit, list.length);
    persist();
    _notify();
  }

  /// 从历史里删掉一条。
  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    persist();
    _notify();
  }

  /// 清空某个输入框的全部历史。
  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    persist();
    _notify();
  }

  /// 按国家接收列表（国家代码）
  final List<String> receiveCountries = [];

  /// 是否接收其他台站（不匹配所选国家的特殊呼号台站也接收）
  bool receiveOthers = false;

  /// 添加按国家接收
  void addReceiveCountry(String code) {
    if (receiveCountries.contains(code)) return;
    receiveCountries.add(code);
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion(); // 可见台站集合变化
    _notify();
  }

  /// 移除按国家接收
  void removeReceiveCountry(String code) {
    receiveCountries.remove(code);
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion(); // 可见台站集合变化
    _notify();
  }

  /// 设置是否接收其他台站
  void setReceiveOthers(bool v) {
    receiveOthers = v;
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion(); // 可见台站集合变化
    _notify();
  }

  /// 判断呼号是否匹配当前选择的国家/地区前缀（用于本地台站过滤）
  /// 空列表表示不匹配任何国家（普通台站隐藏，仅保留收藏/手动与「其他台站」特殊类型）
  final Map<String, bool> _matchCache = {};
  bool _matchReceiveFilter(String call) {
    if (receiveCountries.isEmpty) return true;
    final up = call.toUpperCase();
    final cached = _matchCache[up];
    if (cached != null) return cached;
    var ok = false;
    for (final code in receiveCountries) {
      final prefixes = countryCallPrefixes[code];
      if (prefixes == null) continue;
      for (final p in prefixes) {
        if (up.startsWith(p)) {
          ok = true;
          break;
        }
      }
      if (ok) break;
    }
    _matchCache[up] = ok;
    return ok;
  }

  /// 清除匹配缓存（国家筛选变化时调用）
  void clearMatchCache() => _matchCache.clear();

  /// 校验是否标准业余无线电呼号（排除 WIDE/TCPIP/APRS/纯数字等非台站呼号）
  /// 支持带 SSID：BG7LZQ-9；中国：B[GHDIYZ][1-9]...；国际：前缀+数字+后缀
  static final RegExp _callRe = RegExp(
    r'^(?:\d{1}[A-Z]{1,2}|[A-Z]{1,2}\d{1,2})[A-Z]{1,3}$',
  );
  static final RegExp _hasLetter = RegExp(r'[A-Z]');
  static final RegExp _hasDigit = RegExp(r'\d');
  static final Map<String, bool> _callCache = {};
  static bool isValidCallsign(String raw) {
    final key = raw.toUpperCase();
    final cached = _callCache[key];
    if (cached != null) return cached;
    final base = key.split('-').first.trim();
    if (base.isEmpty || base.length < 3 || base.length > 7) {
      _callCache[key] = false;
      return false;
    }
    // 常见非呼号协议标识
    const bad = {
      'WIDE',
      'TCPIP',
      'APRS',
      'TRACE',
      'RELAY',
      'BEACON',
      'SAT',
      'CQ',
      'QST',
      'NOCALL',
      'UNKNOWN',
    };
    for (final b in bad) {
      if (base.startsWith(b)) {
        _callCache[key] = false;
        return false;
      }
    }
    // 国际格式：字母前缀1-2位 + 数字1-2位 + 字母后缀1-3位，如 BG7LZQ / JA1AA / DL1ABC / 9M2XYZ / 9W3FM
    if (!_callRe.hasMatch(base)) {
      _callCache[key] = false;
      return false;
    }
    // 必须包含至少一个字母和一个数字
    final ok = _hasLetter.hasMatch(base) && _hasDigit.hasMatch(base);
    _callCache[key] = ok;
    return ok;
  }

  /// 公开：当前台站是否应显示（国家筛选 + 其他台站[特殊类型] + 收藏/手动例外 + 呼号格式校验）
  bool stationAllowed(String call) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx < 0) return _matchReceiveFilter(call) || receiveOthers;
    return stationAllowedFor(stations[idx]);
  }

  /// 高性能版本：直接传 Station 对象，避免 indexWhere 线性查找（列表遍历时使用）
  bool stationAllowedFor(Station s) {
    if (s.favorite || s.manual) return true;
    // 未选择国家/地区时不限制（_matchReceiveFilter 内部已处理）
    if (_matchReceiveFilter(s.call)) return true;
    // 其他台站：接收特殊类型（中继/气象/FMO/APRSlocus 同款）台站
    if (receiveOthers) {
      final tg = s.typeGroup;
      return tg == TypeGroup.infra ||
          tg == TypeGroup.wx ||
          tg == TypeGroup.fmo ||
          s.isAprslocusStation;
    }
    return false;
  }

  /// 台站筛选条件（由台站面板编辑）：状态 / 类型 / 同款软件 / 设备
  StationFilter stationFilter = const StationFilter();

  /// 是否把台站面板的筛选同时应用到地图（默认关闭，避免误隐藏台站）
  bool applyFilterToMap = false;

  final Set<TypeGroup> mapHiddenTypes = <TypeGroup>{};

  /// 切换某个类型在地图上的显隐（[mapHiddenTypes] 的反向操作），并落盘。
  void toggleMapHiddenType(TypeGroup g) {
    if (!mapHiddenTypes.remove(g)) mapHiddenTypes.add(g);
    persist();
  }

  /// 把地图图层筛选一次恢复成「全部显示」，并落盘。
  void clearMapHiddenTypes() {
    if (mapHiddenTypes.isEmpty) return;
    mapHiddenTypes.clear();
    persist();
  }

  void setStationFilter(StationFilter f) {
    if (f.key == stationFilter.key) return;
    stationFilter = f;
    _bumpStationsVersion();
    persist();
  }

  void setApplyFilterToMap(bool v) {
    if (v == applyFilterToMap) return;
    applyFilterToMap = v;
    _bumpStationsVersion();
    persist();
  }

  /// 地图上只看开着 On-Air Friends 的台站（图层筛选里的一个开关）。
  ///
  /// 它是「只看」而不是「隐藏某类」：On-Air 是备注里的一段标记，与台站类型
  /// 正交 —— 一个移动台也可以同时在守听。所以不进 [mapHiddenTypes]。
  bool mapOnlyOnAir = false;

  void setMapOnlyOnAir(bool v) {
    if (v == mapOnlyOnAir) return;
    mapOnlyOnAir = v;
    _bumpStationsVersion();
    persist();
  }

  /// 数据包列表上限（下限 100，防止设成 0 把历史全清掉）
  void setMaxPackets(int n) {
    maxPackets = n < 100 ? 100 : n;
    if (packets.length > maxPackets) {
      packets.removeRange(maxPackets, packets.length);
    }
    persist();
    _notify();
  }

  /// 轨迹点数上限（下限 20，防止轨迹退化成一条直线）
  void setMaxTrackPts(int n) {
    maxTrackPts = n < 20 ? 20 : n;
    // 立即裁剪超量轨迹，避免旧数据继续占用内存
    for (final s in stations) {
      if (s.track.length > maxTrackPts) {
        s.track = s.track.sublist(s.track.length - maxTrackPts);
      }
    }
    if (myTrack.length > maxTrackPts) {
      myTrack.removeRange(0, myTrack.length - maxTrackPts);
    }
    _bumpStationsVersion();
    persist();
    _notify();
  }

  void setMaxStations(int n) {
    maxStations = n < 50 ? 50 : n;
    // 立即裁剪超量台站（优先保留收藏/手动台站）
    if (stations.length > maxStations) {
      stations.sort((a, b) {
        final aKeep = a.favorite || a.manual;
        final bKeep = b.favorite || b.manual;
        if (aKeep != bKeep) return aKeep ? -1 : 1; // 收藏/手动排前
        return b.lastHeard.compareTo(a.lastHeard); // 新的在前
      });
      final keepers = stations.where((s) => s.favorite || s.manual).length;
      final needRemove = stations.length - maxStations;
      final canRemove = stations.length - keepers;
      if (needRemove > 0 && canRemove > 0) {
        final doRemove = needRemove < canRemove ? needRemove : canRemove;
        stations.removeRange(stations.length - doRemove, stations.length);
      }
      _bumpStationsVersion();
      _saveStations();
    }
    persist();
    _notify();
  }

  /// 设置台站保留天数（0–3650；0 = 关闭自动清理，仅保留手动入口）。
  void setStationRetentionDays(int n) {
    stationRetentionDays = n.clamp(0, 3650);
    persist();
    _notify();
  }

  /// 会因 [pruneOldStations] 被清理的台站数量（收藏 / 手动 / 自己的不计入）。
  /// 未开启保留天数时返回 0。
  int get prunableStationCount {
    if (stationRetentionDays <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: stationRetentionDays),
      now: DateTime.now(),
    ).length;
  }

  /// 指定 [days] 天阈值下会被清理的台站数量。
  ///
  /// 供「清理过时台站」按钮按**用户当场选的**天数预览：手动清理不再套用
  /// 自动清理那一个保留天数（两者混用会让「点一下清掉多少」不可预期）。
  int prunableStationCountFor(int days) {
    if (days <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: days),
      now: DateTime.now(),
    ).length;
  }

  List<Station> _prunableStations(
      {required Duration maxAge, required DateTime now}) {
    final cutoff = now.subtract(maxAge);
    final self = myFullCall.toUpperCase();
    return stations
        .where((s) => !s.favorite && !s.manual)
        .where((s) => s.call.toUpperCase() != self)
        .where((s) => s.lastHeard.isBefore(cutoff))
        .toList();
  }

  /// 清理超过 [days] 天没有再听到的台站，返回清理条数。
  ///
  /// **收藏 / 手动添加 / 自己的台站永不清理** —— 用户明确标记过的目标不该因为
  /// 「这几天没听到」就被自动删掉（保留规则与 [setMaxStations] 的条数上限一致）。
  ///
  /// 「台站数据包」在本应用里就是台站条目本身（`packets` 只是内存里的最近收包
  /// 列表，重启即空、不进磁盘），所以这里的「过时数据」指的就是陈旧的台站条目
  /// 及其轨迹/遥测记忆。清理是**不可逆**的，故仅由用户显式触发或由已开启的
  /// 自动清理触发，绝不静默全清。
  int pruneOldStations([int? days]) {
    final d = (days ?? stationRetentionDays);
    if (d <= 0) return 0;
    final doomed = _prunableStations(
      maxAge: Duration(days: d),
      now: DateTime.now(),
    );
    if (doomed.isEmpty) return 0;
    final calls = doomed.map((s) => s.call).toSet();
    stations.removeWhere((s) => calls.contains(s.call));
    _bumpStationsVersion();
    _saveStations();
    _notify();
    return calls.length;
  }

  /// 启动时按已保存的保留天数自动清理一次（未开启则什么都不做）。
  void _autoPruneStations() {
    if (stationRetentionDays <= 0) return;
    final n = pruneOldStations(stationRetentionDays);
    if (n > 0) {
      _log(LogLevel.info, '数据维护', '自动清理 ${stationRetentionDays} 天前的台站：$n 个');
    }
  }

  // 连接
  /// 当前连接（数据来源）状态。TNC 模式下它表示「TNC 链路已建立」，
  /// 因此上层（连接卡片、状态栏、通知）无需分辨数据来源 —— 详见 [_syncConnFromLink]。
  bool connected = false;

  /// 消息那条链路通不通。
  ///
  /// [connected] 量的是位置/状态报文那条链路，消息可能走另一条 —— 发消息
  /// 前要问的是这一条，问错了就会出现「消息没发出去但界面说已发送」。
  bool get msgLinkUp => dataSourceMsg == srcK10
      ? k10GlobalTxReady : isUp(dataSourceMsg);
  bool connecting = false;
  ConnStatus _conn = const ConnStatus(ConnPhase.idle);

  /// 设置连接状态（自动通知刷新）
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    _conn = ConnStatus(phase, arg: arg, seconds: seconds);
    _notify();
  }

  /// 当前连接状态说明（**已按当前界面语言本地化**）
  String get connInfo => _conn.localized(l10n);
  // Passcode 是否被服务器判定无效（logresp unverified）
  bool passcodeInvalid = false;
  bool _igateIsVerified = false;

  // ─── 数据来源（可多选）+ 网关 ───
  //
  // 语义分工（改这里前务必看清，否则很容易把「多选」做成两套互相打架的状态）：
  //   * [enabledSources] —— **同时连接哪几条链路**（多选）。多条链路可以一起
  //     收包，收到的报文都进同一条解析管线。
  //   * [dataSource]     —— **发射走哪条**（单选）。所有与发射有关的判断
  //     （txPath / 消息限长 / 群聊禁用 / 射频信标 / 保活）都用它，因此这些
  //     逻辑在多选改造中**一行都不用改**。
  //   * 为什么发射不能也多选：同一个 myFullCall 从两条链路同时发出会造成
  //     重复报文（射频上还白占一次时隙），而且 ack 会回两次。
  /// 当前**发射**来源：'aprsis' | 'tnc' | 'audio'
  ///
  /// ⚠️ **不含 'pkwdwpl'**：那条链路是**只读**的（电台单向输出 Kenwood
  /// 航点语句），不可能发报。因此 [enabledSources] 里出现 pkwdwpl 时它
  /// 只能“收”，发射永远落在另外三条之一上。
  String dataSource = 'aprsis';

  /// **消息**（私聊 / 群发 / 位置点 / ack）走哪条链路发。
  ///
  /// 与 [dataSource]（位置与状态报文）分开选：常见用法是位置走射频、消息走
  /// 网络。两条选同一条也允许，那就还是「全从这条链路发」。同样只在启用过
  /// 且能发射的链路里选，谁都不顶替谁。
  String dataSourceMsg = 'aprsis';

  /// 位置/状态报文要**同时**再发一遍的链路（不含 [dataSource] 本身）。
  ///
  /// 用户要求「位置也要能同时发」：射频与网络各发一份，两侧都看得到这个站。
  /// 第一条仍然是 [dataSource]（许多判断靠它），这里只放额外的那些。
  /// 这份名单只在 [advChannels] 打开时才生效；简单模式下它跟着
  /// [enabledSources] 走（见 [_notePosTxLink]），切回高级时勾选与通道开关一致。
  List<String> posTxExtra = <String>[];

  /// 位置/状态报文要逐条挑还是全发（设备面板的「高级连接通道设置」）。
  ///
  /// 默认关（简单模式）：位置与状态报文发往**所有**已启用且连上的可发射
  /// 链路 —— 「开了哪几条，位置就从哪几条出去」，不必逐个打勾。消息不受这个
  /// 开关影响，始终按上一次勾的那一条发（[dataSourceMsg]）。
  /// 打开后才回到逐条挑：位置可多选（[posTxExtra]）、消息仍旧单选。
  bool advChannels = false;

  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    persist();
    _notify();
    _updateNotification();
  }

  /// 这条链路发不发位置/状态报文。
  bool posTxHas(String src) => posTxTargets.contains(src);

  /// 已启用的来源集合（至少一个；发射来源必须在此集合内）
  final Set<String> enabledSources = {srcAprsIs};

  /// 每条链路的实际连通状态。键为 'aprsis'|'tnc'|'audio'。
  ///
  /// 与 [connected] 的关系：[connected] 仍然表示「**发射来源**的链路是否可用」，
  /// 它的值由 [_refreshConnected] 从本表推导 —— 这样老代码（连接卡片、
  /// 状态栏、通知）无需分辨多选，行为也不变。
  final Map<String, bool> _linkUp = {};

  // ─── 网关（iGate）───
  /// 是否启用网关（把射频收到的报文送上 APRS-IS）
  bool igateEnabled = false;

  /// 双向网关：额外把 APRS-IS 上发往「刚在射频上听到过」的台站的消息
  /// 送到射频。**会真实发射**，所以默认关闭，需用户显式打开。
  bool igateTwoWay = false;

  /// 是否允许「源呼号 == 本机呼号」的射频报文上传 APRS-IS。
  ///
  /// 默认关，符合 iGate 通行做法：网关自己的信标已经由网关自己（经 IS 或
  /// 经射频）发过一遍，再从射频收回来转发就是重复。
  ///
  /// 但有一类设备让这条规则变成死路：电台自己产生的 APRS 信标只从本地
  /// 发射、不经互联网，而它唯一能到达互联网的路径就是本机的蓝牙 TNC。
  /// 此时 own-packet 过滤会把它的位置**永久挡在互联网之外** —— 现象就是
  /// 「别人的包能上传，电台自己的包上传不了」。打开这个开关即可放行，
  /// 前提是电台确实把自发帧回传给了 TNC（用设备页的「收帧」数可验证）。
  bool igateAllowOwn = false;

  /// 因「源呼号 == 本机呼号」被挡下的射频报文数（界面直接显示）。
  ///
  /// 单独计数而不是混进 [igateBlocked]：后者的语义是「环路防护」，
  /// 两者混在一起时用户看到的数字无法指认到底卡在哪一步。
  int igateOwnDropped = 0;

  /// RF→IS 最近一次未转递的原因（空 = 没有拒绝记录）。
  ///
  /// 与 [igateLastReject] 对称：那个是 IS→RF 方向，这个是上传方向。
  /// 原先上传方向的拒绝只写日志（节流 50 次、debug 级），用户几乎不可能
  /// 看到，排查时只能靠猜。
  String igateLastRfReject = '';

  /// 射频上收到的报文总数（无论网关开不开都计）。
  ///
  /// 为什么需要它：网关统计全是 0 时，用户无法区分下面两种完全不同的情况 ——
  ///   * 射频根本没收到报文（TNC 没连上 / 线速不对 / 静噪？）= 链路问题；
  ///   * 收到了但一条都没转递（被拒 / 去重）= 网关问题。
  /// 没有这个分子，界面上只有一连串 0，排查只能靠猜。
  int igateRfSeen = 0;

  /// 已上传过的航点位址（同一坐标不反复注入 APRS-IS）
  final Set<String> _gatedWaypoints = <String>{};


  /// 网关已转递到 APRS-IS 的报文数
  int igateGated = 0;

  /// 网关已转递到射频的报文数
  int igateToRf = 0;

  /// 因去重被丢弃的重复报文数（同一帧经多路径到达）
  int igateDupDropped = 0;

  final GateDedupe _igateDedupe = GateDedupe();

  /// 射频上近期听到过的台站（IS→RF 消息转递的依据）
  final HeardList _heard = HeardList();

  /// TNC 链路（KISS 参数、绑定设备、收发统计）
  final TncLink tnc = TncLink();

  /// 泉盛 UV-K10 Pro 的 BLE 只读 APRS 接收链路。
  ///
  /// 它不是 TNC，也不进入 [enabledSources]：没有可选的发射方向，
  /// 连接后只把电台收到的报文喂给 [_onAprsLine]，台站照常上图。
  final K10Link k10 = K10Link();

  /// 音频链路（AFSK 1200 声卡 TNC：采样/调制解调/收发统计）
  final AudioLink audio = AudioLink();

  /// PKWDWPL 链路（Kenwood `$PKWDWPL` 航点语句，**只收不发**）。
  ///
  /// 与 TNC 并列：同样走蓝牙 SPP / 串口，但线上是 NMEA 明文而行不是 KISS 帧，
  /// 且电台只单向输出。因此它参与「收」（台站上图/台账），不参与「发」。
  final PkwdwplLink pkwdwpl = PkwdwplLink();

  /// 外接 GPS 链路（蓝牙 SPP 上的 NMEA 0183，**只收不发**）。
  ///
  /// 与 PKWDWPL 彻底分开的一条：那条连的是**电台**（收别人的航点），
  /// 这条连的是外面的 GPS/北斗**模组**（收**我的位置**）。两者都是 NMEA 明文，
  /// 但是两台设备、两种语义 —— 共用一条链路既连不上也解释不清。
  /// 它进 [enabledSources]（与 PKWDWPL 同类：参与「收」，永不参与「发」）。
  final NmeaGpsLink nmeaGps = NmeaGpsLink();

  /// APRSlocusBOX（小盒子）链路。
  ///
  /// ⚠ **不进 [enabledSources]**：盒子自己就上 APRS-IS、自己组报文，本应用
  /// 再收一遍只会与 APRS-IS / TNC 重复。它对手机的意义是「一台要管的设备」
  /// （改配置 / 喂位置 / 催它发信标），所以它只有「用户在设备页开了没有」
  /// 这一个开关：[BoxConfig.enabled]。
  final BoxLink box = BoxLink();

  /// 发射是否走 TNC（射频）
  bool get usingTnc => dataSource == 'tnc';

  /// 发射是否走音频（声卡 TNC）
  bool get usingAudio => dataSource == 'audio';

  /// 各来源是否**已启用**（多选）
  bool get aprsIsOn => enabledSources.contains(srcAprsIs);
  bool get tncOn => enabledSources.contains(srcTnc);
  bool get audioOn => enabledSources.contains(srcAudio);
  bool get pkwdwplOn => enabledSources.contains(srcPkwdwpl);

  /// 外接 GPS（蓝牙 SPP）是否已启用
  bool get nmeaGpsOn => enabledSources.contains(srcNmeaGps);

  /// IC-705 Wi-Fi 直连是否已启用（多选接收）
  bool get icomLanOn => audioOn && audio.config.source == AudioSource.icomLan;

  /// AFSK 系统声卡是否已启用（多选接收）
  bool get audioDeviceOn => audioOn && audio.config.source == AudioSource.device;

  /// IC-705 是否为当前发射来源
  bool get isIcomLanTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.icomLan;

  /// 同一条 WLAN 电台链路，但指的是**消息**那条来源。
  bool get isIcomLanTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.icomLan;

  /// AFSK 系统声卡是否为当前发射来源
  bool get isAudioDeviceTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.device;

  /// 同上，消息那条来源。
  bool get isAudioDeviceTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.device;

  /// 远程限制名单（黑名单）命中的结果；null = 没被限制 / 还没查到。
  ///
  /// 命中时 `app.dart` 会用整页把它拦下（依据用户协议第 8.2 条）。
  BlacklistHit? blacklistHit;

  /// 下一次**廉价检查**的时刻（真正的拉取在 [recheckBlacklist] 里按 6 小时节流）
  DateTime? _blacklistNext;

  /// 官网要求的最低版本（`assets/min_version.json`）；null = 还没查到 / 拉取失败。
  ///
  /// 本机版本低于它时 `app.dart` 用整页拦下：只能去更新页，别的都进不去
  /// （见 [versionBlocked]）。
  MinVersion? minVersionLimit;

  /// 下一次**廉价检查**的时刻（真正的拉取在 [recheckMinVersion] 里按 6 小时节流）
  DateTime? _minVersionNext;

  /// 本会话是否已经**成功**拉到过最低版本（同 [_blacklistFetched]：新会话必拉一次）
  bool _minVersionFetched = false;

  /// 本机版本是否**低于**官网要求的最低版本。
  ///
  /// 没拉到过 / 坏 JSON / 下限留空 / 版本号写错 —— 全部返回 false（失败放行，
  /// 见 `lib/min_version.dart` 的三条原则）。装了新版本后版本号自己就超过下限，
  /// 闸门随之消失，不需要任何人去解封。
  bool get versionBlocked => minVersionLimit?.blocks(appVersion) ?? false;

  /// 需要更新到的版本号（没被拦时是空串）。
  String get minVersionRequired =>
      versionBlocked ? (minVersionLimit?.minVersion ?? '') : '';

  /// ── 数据与网络使用告知 ──
  ///
  /// 连接服务器**前**必须签署：本软件不提供、不运营、也不推荐任何服务器地址
  /// （用户协议 2.4/2.5），所以"要不要连"这件事必须由用户明确同意一次。
  /// 存本地，签过就不再问；用户取消则本次不连。
  bool dataNoticeAccepted = false;

  /// 用户点了连接、但还没签告知 → UI 弹告知页（见 `app.dart`）。
  bool pendingDataNotice = false;

  /// 签署「数据与网络使用告知」并继续连接。
  void acceptDataNotice() {
    dataNoticeAccepted = true;
    pendingDataNotice = false;
    persist();
    unawaited(toggleConnect());
  }

  /// 拒绝告知（不连接，保持本地）。
  void declineDataNotice() {
    pendingDataNotice = false;
    _notify();
  }

  /// ── 上传/发射的单独同意（用户协议 V2.0 附件一）──
  ///
  /// 与上面那份「数据与网络使用告知」是**两件事**：那份讲「连不连、连到哪里」，
  /// 这份讲「把位置发到公开网络或空中」。所以各自独立、谁也不替代谁，
  /// 同意书也在同一个设置层级可以撤回（协议 5.2 / 5.5）。
  final ConsentStore consent = ConsentStore();

  /// 等待用户签署的范围。非空时 `app.dart` 整页显示单独同意书。
  Set<ConsentScope> pendingConsent = {};

  /// 同意之后要继续做的事（用户拨开关 → 弹同意 → 回来把开关真的打开）。
  VoidCallback? _consentThen;

  bool hasConsent(ConsentScope s) => consent.has(s);

  /// 当前配置下发一个信标需要哪些同意。
  ///
  /// 与附件一的三项一一对应：有互联网链路（APRS-IS / APRSNETCN，两者都能
  /// 发射）就需要第一项；有射频来源（TNC / 声卡）就需要第二项。
  /// 一条能发射的链路都没配时返回空集 —— 那时信标本来就发不出去，
  /// 不该凭空拦一道同意。
  Set<ConsentScope> get beaconConsentScopes {
    final s = <ConsentScope>{};
    if (dataSource == srcK10) return {ConsentScope.rf};
    if (aprsIsOn || acnOn) s.add(ConsentScope.internet);
    if (tncOn || audioOn || _k10GlobalTxArmed) s.add(ConsentScope.rf);
    return s;
  }

  /// 当前配置是否已经拿齐「发信标需要的同意」。
  ///
  /// 撤回任意一项就变假，[canAutoBeacon] 与发送口子都读它 ——
  /// 这就是协议 5.5「撤回后立即停止发送新的数据」的落地方式。
  bool get consentSatisfied => consent.hasAll(beaconConsentScopes);

  /// 需要同意就挂起并返回 false（外壳会把同意书显示出来）；已同意直接返回 true。
  ///
  /// [then] 是「同意之后接着做」的动作。这样开关的语义是「点了就是要开」，
  /// 而不是「点了没反应、自己去再点一遍」。
  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then}) {
    final miss = want.where((s) => !consent.has(s)).toSet();
    if (miss.isEmpty) return true;
    pendingConsent = miss;
    _consentThen = then;
    _notify();
    return false;
  }

  /// 「射频发射」那一项的同意闸（附件一第二项）。
  bool ensureRfConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.rf}, then: then);

  /// iGate 向射频转就是代表他人发射，所以这项同意同时需要第二项。
  bool ensureIgateConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.igate, ConsentScope.rf}, then: then);

  /// 用户在同意书上勾选并确认。[picked] 是那一页上真正勾上的功能项。
  Future<void> acceptConsent(Set<ConsentScope> picked) async {
    final want = pendingConsent;
    await consent.grant(picked, kTermsVersion);
    pendingConsent = {};
    final then = _consentThen;
    _consentThen = null;
    _log(LogLevel.info, '同意', '已签署上传/发射单独同意（$kTermsVersion）');
    _notify();
    // 用户可能在同意书上故意漏勾一项：那就**不要**替他把那个功能打开。
    // 开关本身读 consent，所以这里不回调也不会出现「看见开了却在发」的情况。
    if (consent.hasAll(want)) then?.call();
  }

  /// 用户选了「暂不开启」：只关弹窗，不记任何东西。
  void declineConsent() {
    pendingConsent = {};
    _consentThen = null;
    _notify();
  }

  /// 撤回一项同意。对应功能立即停（闸门读 [consent]）。
  Future<void> revokeConsent(ConsentScope s) async {
    await consent.revoke(s, kTermsVersion);
    if (s == ConsentScope.rf) k10.stopAutoBeacon();
    if (s == ConsentScope.rf || s == ConsentScope.igate) {
      _clearRfSession();
      igateEnabled = false;
      igateTwoWay = false;
      persist();
    }
    pendingConsent = {};
    _consentThen = null;
    // 撤回后必须回到「待确认上报」：否则 beaconArmed 还留着，界面会显示一个
    // 照走的倒计时，而 canAutoBeacon 已因同意没了而不发 ——
    // 正是「倒计时走着却不发射」那个老毛病。重新点「开始上报」会再过一次同意。
    if (!consentSatisfied) beaconArmed = false;
    _log(LogLevel.info, '同意', '已撤回单独同意（${s.id}）');
    _notify();
    _updateNotification();
  }

  /// 只清同意日志（协议 5.4：可以单独清除）。已作出的同意不动。
  Future<void> clearConsentLog() async {
    await consent.clearLog();
    _notify();
  }

  /// 测试口子：把同意摆成「已签过」（不写日志、不碰磁盘）。
  void debugGrantConsent([Iterable<ConsentScope>? scopes]) {
    consent.debugGrant(scopes ?? ConsentScope.values);
    _notify();
  }

  /// 测试口子：电量与充电状态直接摆成指定值，并跑一遍低电量判断
  /// （不碰平台通道）。
  void debugBattery(int level, {bool? charging}) {
    _battery = level;
    _charging = charging;
    _checkLowBattery();
  }

  /// ── 服务器地址没填 ──
  ///
  /// 用户要求：没有配置服务器时要点出**连不上的原因**并提示去配置，与 Passcode
  /// 填 -1 的验证提示一个口径。这个自增序号是「弹一次」的信号（外壳监听它的变化，
  /// 见 `app.dart`）—— 拦在 [toggleConnect] 这个唯一的口子上，7 个连接入口都覆盖得到。
  int connectNoServerSeq = 0;

  /// 这条链路现在**必然连不上**：启用了 APRS-IS 却没填服务器地址。
  ///
  /// 只看「服务器地址」一项，与外壳那条未连接横幅的原因文案（`linkNoServer`）同一判据。
  /// 例外：Web 平台可以只填 WebSocket 地址（`wsUrl`）—— 那种配置能连上，不算没配置。
  bool get connectBlockedNoServer =>
      aprsIsOn &&
      aprs.server.trim().isEmpty &&
      (aprs.wsUrl == null || aprs.wsUrl!.trim().isEmpty);

  /// 点连接时被上面那条拦下：记一次序号，交给外壳弹提示。
  void markConnectNoServer() {
    connectNoServerSeq++;
    _notify();
  }

  /// ── 智能体使用告知 ──
  ///
  /// 启用智能体前必须签署（与「数据与网络使用告知」相互独立、各签各的）：
  /// 智能体会把对话与上下文发给你选定的第三方大模型服务，且能读取本机数据、
  /// 在授权后改动设置 / 发消息。风险与「连服务器」不同，因此单独一份协议。
  /// 存本地，签过就不再问；用户取消则不启用。
  bool agentNoticeAccepted = false;

  /// 用户打开智能体开关、但还没签告知 → 弹告知页（见 app.dart）。
  bool pendingAgentNotice = false;

  /// 签署「智能体使用告知」，然后接着走**授权判定**（见 [setAgentEnabled]）：
  /// 签告知 ≠ 获授权，未授权时一样弹授权/申请页。
  void acceptAgentNotice() {
    agentNoticeAccepted = true;
    pendingAgentNotice = false;
    persist();
    setAgentEnabled(true);
  }

  /// 拒绝告知（不启用智能体）。
  void declineAgentNotice() {
    pendingAgentNotice = false;
    _notify();
  }

  /// ── 智能体授权（白名单）──
  ///
  /// 智能体**不对普通用户开放**：先签「智能体使用告知」，再要求本机呼号在官网
  /// 的授权名单（`AgentAllow`）里。名单结构与远程限制名单对称，但方向相反 ——
  /// 那边命中就拦，这边命中才放。
  ///
  /// - [agentAllow] = 名单里**是否包含**本机呼号（null = 还没查到 / 拉不到）。
  /// - [agentAllowed] = 当前是否**确认**已授权。存缓存，离线也能用。
  ///
  /// 判定沿用 `blacklist.dart` 的"失败策略"，但因为它是把门锁，方向相反：
  /// **拉不到不放行**（从没拉到过 → 视为未授权）；**曾拉到过就认缓存**（离线也算数）。
  bool? agentAllow;
  bool agentAllowed = false;

  /// 让用户主动"重新检查授权"（申请批下来后，不用等 6 小时节流）。
  bool agentAuthChecking = false;

  /// 用户点了智能体开关、但还没授权 → 弹授权/申请页（见 app.dart）。
  bool pendingAgentAuth = false;

  /// 本会话是否已经**成功**拉到过授权名单（与 [_blacklistFetched] 同理）。
  bool _agentAllowFetched = false;

  /// 下一次廉价检查的时刻（真正的拉取在 [recheckAgentAllow] 里按 6 小时节流）。
  DateTime? _agentAllowNext;

  /// 查一次远程授权名单（白名单）。
  ///
  /// 时机：启动后一次 + 每 [AgentAllow.kRefresh] 一次；`force` 供"重新检查"按钮用。
  ///
  /// 与 [recheckBlacklist] 的**唯一实质性差别**：没有缓存（从没成功拉到过）时
  /// 判为**未授权**（默认拒绝），而不是放行 —— 见 [AgentAllow] 的类注释。
  Future<void> recheckAgentAllow({bool force = false}) async {
    try {
      final cached = await AgentAllow.cached();
      var al = cached;
      final last = await AgentAllow.lastChecked();
      final due = force ||
          !_agentAllowFetched ||
          last == null ||
          DateTime.now().difference(last) > AgentAllow.kRefresh;
      if (due) {
        final fresh = await AgentAllow.fetch();
        if (fresh != null) {
          al = fresh;
          _agentAllowFetched = true;
        }
        // 拉取失败 → 沿用缓存（有就认）；不置位，留给下次再试
      }
      final ok = al?.allows(myFullCall) ?? false;
      agentAllow = al == null ? null : ok;
      final changed = ok != agentAllowed;
      agentAllowed = ok;
      if (changed) {
        _log(LogLevel.info, '智能体',
            ok ? '本机已获智能体授权' : '本机未获智能体授权（呼号不在白名单）');
        _notify();
      }
      if (!ok && AgentService.instance.config.enabled) {
        AgentService.instance.config.enabled = false;
        unawaited(AgentService.instance.saveConfig());
        _notify();
      }
    } catch (_) {
      // 任何异常都当"未查到"（未授权）—— 白名单是那把锁，出错时不该自动开
    }
  }

  /// 提交授权申请（用户点了"重新检查授权"）：拉一次名单并重判。
  /// 返回**重判后是否已授权**：已授权则顺手关闭本页并启用智能体。
  /// 申请通常需人工审核，所以没查到时调用方应如实提示"可能仍在审核"。
  Future<bool> submitAgentAuthApplication() async {
    agentAuthChecking = true;
    _notify();
    await recheckAgentAllow(force: true);
    agentAuthChecking = false;
    final ok = agentAllowed;
    if (ok) {
      pendingAgentAuth = false;
      setAgentEnabled(true);   // 两道闸都已过，这里真正启用
    }
    _notify();
    return ok;
  }

  /// 关闭授权/申请页（不启用智能体，留在原地）。
  void dismissAgentAuth() {
    pendingAgentAuth = false;
    _notify();
  }

  /// 切换智能体开启状态。开启入口有两处（实验设置、智能体设置页），都走这里，
  /// 闸门只此一个口子，且**两道**：
  ///   1. 未签「智能体使用告知」→ 弹告知页，签完 [acceptAgentNotice] 继续；
  ///   2. 未获授权（不在官网白名单）→ 弹授权/申请页，授权后才真正启用。
  void setAgentEnabled(bool v) {
    if (v && !agentNoticeAccepted) {
      pendingAgentNotice = true;
      _notify();
      return;
    }
    if (v && !agentAllowed) {
      pendingAgentAuth = true;
      _notify();
      // 顺手后台再查一次名单：可能刚被加进白名单（或本地缓存还旧）。若这次查到
      // 已授权，就自动关页并启用 —— 免得用户明明已授权还停在申请页上。
      unawaited(recheckAgentAllow(force: true).then((_) {
        if (agentAllowed && pendingAgentAuth) {
          pendingAgentAuth = false;
          setAgentEnabled(true);
        }
      }));
      return;
    }
    AgentService.instance.config.enabled = v;
    unawaited(AgentService.instance.saveConfig());
    _notify();
  }

  /// 本会话是否已经**成功**拉到过名单。
  ///
  /// 为什么需要它：名单是"远程开关"，紧急封禁不该等 6 小时。所以**每次启动（新会话）
  /// 都拉一次**，6 小时节流只用来挡同一会话内的重复检查（挡的是轮询，不是启动）。
  /// 只在**成功**时置位：失败（离线）就留给下一次检查再试，不要一整会话都不再拉。
  bool _blacklistFetched = false;

  /// 查一次远程限制名单。
  ///
  /// 时机：启动后一次 + 每 [Blacklist.kRefresh]（6 小时）一次；`force` 供"重新检查"
  /// 按钮用（绕过节流，解除限制后能立刻放行）。
  ///
  /// 三条原则见 `lib/blacklist.dart`：**失败放行**（从没拉到过 → 不拦）、
  /// **命中后离线也拦**（有缓存就认）、**只是礼貌拦截**（GPL 开源，改编译就能绕过）。
  Future<void> recheckBlacklist({bool force = false}) async {
    try {
      final cached = await Blacklist.cached();     // 先看缓存：命中立刻拦，不等网络
      final id = await Blacklist.deviceId();
      // 本机豁免（本地白名单）：在拦截页 / 「关于」长按安装标识切换 —— 见
      // `Blacklist.localExempt` 的注释（一句话：这是给"被误判的人"和自测留的出口，
      // 代价是它挡不住有心人）。
      final exempt = await Blacklist.localExempt();
      var bl = cached;
      final last = await Blacklist.lastChecked();
      // 新会话第一次必拉（改完名单，重开应用就生效）；同一会话内才按 6 小时节流。
      final due = force ||
          !_blacklistFetched ||
          last == null ||
          DateTime.now().difference(last) > Blacklist.kRefresh;
      if (due) {
        final fresh = await Blacklist.fetch();
        if (fresh != null) {
          bl = fresh;                              // 拉到了就用新的
          _blacklistFetched = true;
        }
        // 拉取失败 → 沿用缓存（有就认）；不置位，留给下次检查再试
      }
      // 本机白名单只放行**软封**：硬封（`hard`，默认）命中后照样拦 —— 见
      // `Blacklist.match` 的注释。
      final hit = bl?.match(myFullCall, id, exemptSoft: exempt);
      final changed = (hit == null) != (blacklistHit == null) ||
          hit?.matched != blacklistHit?.matched;
      blacklistHit = hit;
      if (hit != null && changed) {
        _log(LogLevel.warn, '限制', '本机被远程限制名单命中（${hit.matched}）');
      }
      if (changed) _notify();
    } catch (_) {
      // 任何异常都当"没查到"（放行）—— 绝不让这个功能把正常用户挡在门外
    }
  }

  /// 查一次官网要求的最低版本。
  ///
  /// 时机：启动后一次 + 每 [MinVersion.kRefresh]（6 小时）一次；`force` 供
  /// 「重新检查」用（绕过节流——装完新版本回来能立刻放行）。
  ///
  /// 与 [recheckBlacklist] 同一套原则：**失败放行**（从没拉到过 → 不拦）、
  /// **拉到过就认缓存**（之后断网也按上次那份）。
  Future<void> recheckMinVersion({bool force = false}) async {
    try {
      final cached = await MinVersion.cached();
      var mv = cached;
      final last = await MinVersion.lastChecked();
      final due = force ||
          !_minVersionFetched ||
          last == null ||
          DateTime.now().difference(last) > MinVersion.kRefresh;
      if (due) {
        final fresh = await MinVersion.fetch();
        if (fresh != null) {
          mv = fresh;
          _minVersionFetched = true;
        }
        // 拉取失败 → 沿用缓存（有就认）；不置位，留给下次检查再试
      }
      final before = versionBlocked;
      final beforeMin = minVersionRequired;
      minVersionLimit = mv;
      if (versionBlocked != before || minVersionRequired != beforeMin) {
        if (versionBlocked) {
          _log(LogLevel.warn, '版本',
              '本机版本 $appVersion 低于官网最低版本 $minVersionRequired');
        }
        _notify();
      }
    } catch (_) {
      // 任何异常都当"没查到"（放行）—— 这个功能不能把正常用户挡在门外
    }
  }

  /// 盒子链路是否被用户启用（**不在 [enabledSources] 里**，见 [box]）
  bool get boxOn => box.config.enabled;

  /// K10 Pro 接收是否已启用（连接成功后由设备页置 true）。
  bool get k10On => k10.config.enabled;

  bool get canK10Transmit => !_disposed &&
      k10.receivingAprs &&
      blacklistHit == null &&
      !versionBlocked &&
      hasConsent(ConsentScope.rf);

  bool rfDigipeater = false;
  int rfWideLimit = 1;
  String? _rfRelaySource;
  bool _k10AutoRfAck = false;
  bool rfFeedbackEnabled = false;
  Set<String> rfForwardCalls = {};
  RfStatus rfFeedback = RfStatus.idle;
  RfStatus rfMessageFeedback = RfStatus.idle;
  RfStatus rfRelayStatus = RfStatus.idle;
  String? _rfFeedbackGate;
  int _rfEpoch = 0;
  bool _k10ForwardArmed = false;

  String get rfRelaySource => _rfRelaySource ?? activeRfSource ??
      (_k10RfReady ? srcK10 : srcTnc);

  String rfFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfFeedback, _rfFeedbackGate);
  String rfMessageFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfMessageFeedback, _rfAckPeer);
  String rfRelayStatusText(AppLocalizations s) =>
      _rfStatusText(s, rfRelayStatus);

  static String _rfStatusText(AppLocalizations s, RfStatus status,
      [String? peer]) {
    final label = switch (status) {
      RfStatus.idle => '',
      RfStatus.waitingIngress => s.k10RfWaitIngress,
      RfStatus.ingress => s.k10RfIngress,
      RfStatus.noIngress => s.k10RfNoIngress,
      RfStatus.waitingAck => s.k10RfWaitAck,
      RfStatus.ack => s.k10RfAck,
      RfStatus.rej => s.k10RfRej,
      RfStatus.noAck => s.k10RfNoAck,
      RfStatus.txAccepted => s.k10RfTxAccepted,
      RfStatus.txUnconfirmed => s.k10RfTxUnconfirmed,
    };
    return peer != null && label.isNotEmpty ? '$label · $peer' : label;
  }
  final _rfRelayDedupe = GateDedupe();
  final Map<String, HeardList> _rfHeard = {};
  final _internetHeard = HeardList(ttl: const Duration(minutes: 30));
  final _igatePositions = <String, ({String line, DateTime at})>{};
  static const _igatePositionTtl = Duration(minutes: 30);

  void _observeInternetForGate(String line) {
    final src = RfRelay.source(line);
    if (src == null) return;
    if (Igate.directInternet(line)) _internetHeard.heard(src);
    if (!RfRelay.position(line) || Igate.noRfGateMarker(line)) return;
    final now = DateTime.now();
    _igatePositions.remove(src);
    _igatePositions[src] = (line: line, at: now);
    _igatePositions.removeWhere((_, p) => now.difference(p.at) >= _igatePositionTtl);
    while (_igatePositions.length > 256) {
      _igatePositions.remove(_igatePositions.keys.first);
    }
  }
  final Map<String, DateTime> _lastRfRelay = {};
  // K10 shares a single scheduler for every APRS RF job.
  int get pendingK10AckCount => k10.aprsSettings.pendingAckCount;
  int get pendingK10TxCount => k10.aprsSettings.pendingTxCount;
  final Map<String, int> rfRelayCounts = {};
  String rfRelayLastDecision = '';

  void _recordRfRelay(String reason) {
    if (_disposed) return;
    rfRelayCounts.update(reason, (n) => n + 1, ifAbsent: () => 1);
    rfRelayLastDecision = reason;
    _notify();
  }

  void _clearK10Acks() => k10.aprsSettings.cancelScheduled();

  int _rfGapSeconds(String source, K10AprsSnapshot? snapshot) {
    final gap = source == srcK10
        ? int.tryParse(snapshot?.config.value(K10AprsField.gap) ?? '') ?? 60
        : 15;
    return gap > 15 ? gap : 15;
  }

  String? _rfBeaconKey;
  DateTime? _rfBeaconAt;
  String? _rfAckPeer, _rfAckId;
  DateTime? _rfAckAt;

  bool get rfAutoAck => switch (rfRelaySource) {
    srcTnc => tnc.config.autoAck,
    srcAudio => audio.config.autoAck,
    _ => _k10AutoRfAck,
  };

  void setRfRelaySource(String source) {
    if (!const [srcTnc, srcAudio, srcK10].contains(source) || _rfRelaySource == source) return;
    _clearRfSession();
    _k10WorkMode = K10WorkMode.custom;
    _rfRelaySource = source;
    _notify();
  }

  void setRfOptions({bool? digi, bool? ack, bool? feedback,
      Set<String>? calls, int? wideLimit}) {
    _rfRelaySource ??= rfRelaySource;
    final epoch = _rfEpoch;
    final source = rfRelaySource;
    void resume() {
      if (_disposed || _rfEpoch != epoch || rfRelaySource != source) return;
      setRfOptions(digi: digi, ack: ack, feedback: feedback,
          calls: calls, wideLimit: wideLimit);
    }
    if ((digi == true || (calls?.isNotEmpty ?? false)) &&
        !ensureIgateConsent(resume)) return;
    if (ack == true && !ensureRfConsent(resume)) return;
    if (ack == true && source == srcK10 &&
        k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.autoReply) != '0') {
      _recordRfRelay('native-auto-reply-on');
      return;
    }
    _rfEpoch++;
    _clearK10Acks();
    rfDigipeater = digi ?? rfDigipeater;
    if (wideLimit != null && wideLimit >= 1 && wideLimit <= 7) {
      rfWideLimit = wideLimit;
    }
    if (ack != null) {
      switch (rfRelaySource) {
        case srcTnc:
          tnc.config.autoAck = ack;
          unawaited(tnc.persistConfig());
        case srcAudio:
          audio.config.autoAck = ack;
          unawaited(audio.save());
        default:
          _k10AutoRfAck = ack;
      }
    }
    rfFeedbackEnabled = feedback ?? rfFeedbackEnabled;
    if (calls != null) rfForwardCalls = calls.where(RfRelay.validCall).toSet();
    if (!rfFeedbackEnabled) {
      _rfBeaconKey = null;
      _rfAckId = null;
      _rfAckAt = null;
      _rfAckPeer = null;
      rfFeedback = RfStatus.idle;
      rfMessageFeedback = RfStatus.idle;
      _rfFeedbackGate = null;
    }
    _notify();
  }

  void _clearRfSession() {
    _k10WorkMode = K10WorkMode.custom;
    _disarmK10Global();
    _clearK10Acks();
    rfRelayCounts.clear();
    rfRelayLastDecision = '';
    rfDigipeater = _k10AutoRfAck = rfFeedbackEnabled = false;
    _k10ForwardArmed = false;
    rfForwardCalls = {};
    rfWideLimit = 1;
    _rfHeard.clear();
    _rfRelayDedupe.clear();
    _lastRfRelay.clear();
    _rfBeaconKey = _rfAckId = null;
    _rfBeaconAt = _rfAckAt = null;
    _rfEpoch++;
    _rfFeedbackGate = _rfAckPeer = null;
    rfFeedback = rfMessageFeedback = rfRelayStatus = RfStatus.idle;
  }

  void _rfSessionEnded(String source) {
    if (!const [srcTnc, srcAudio, srcK10].contains(source)) return;
    _rfHeard.remove(source);
    if (rfRelaySource == source) {
      _clearRfSession();
    } else {
      _rfEpoch++;
    }
    if (source == srcK10) {
      _disarmK10Global();
      _k10WorkMode = K10WorkMode.custom;
      _clearK10Acks();
      _k10ForwardArmed = _k10AutoRfAck = false;
    }
  }

  void armK10Forwarding(bool enabled) {
    if (!enabled) {
      _rfSessionEnded(srcK10);
      _k10ForwardArmed = false;
      _notify();
      return;
    }
    final epoch = _rfEpoch;
    if (!k10On || !k10.connected || k10Mode != 'app') return;
    if (!ensureIgateConsent(() {
      if (!_disposed && _rfEpoch == epoch) armK10Forwarding(true);
    }) || !_k10RfReady) return;
    _k10ForwardArmed = true;
    _notify();
  }

  bool get k10ForwardArmed => _k10ForwardArmed;
  bool get canArmK10Forwarding => _k10RfReady;

  /// 为什么「本次连接参与中继/网关」还开不了：按顺序列缺哪几条，
  /// 界面直接显示，免得一个灰开关让人猜。
  List<K10RfBlocker> get k10RfBlockers {
    final out = <K10RfBlocker>[];
    if (k10Mode != 'app') out.add(K10RfBlocker.mode);
    if (!k10.connected || !k10On) out.add(K10RfBlocker.link);
    if (!hasConsent(ConsentScope.rf)) out.add(K10RfBlocker.rfConsent);
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) {
      out.add(K10RfBlocker.noSnapshot);
      return out;
    }
    if (!snapshot.supportsTx) out.add(K10RfBlocker.firmware);
    if (!k10.aprsSettings.isCurrent(snapshot)) {
      out.add(K10RfBlocker.stale);
    }
    if (snapshot.config.value(K10AprsField.interval) != '0') {
      out.add(K10RfBlocker.interval);
    }
    if (_k10LocalCall == null) out.add(K10RfBlocker.call);
    if (k10.aprsSettings.txUncertain) out.add(K10RfBlocker.uncertain);
    return out;
  }
  bool get rfRelayReady => _rfSourceReady(rfRelaySource) &&
      hasConsent(ConsentScope.igate) &&
      (rfRelaySource != srcK10 || _k10ForwardArmed);

  String? get _k10LocalCall {
    final config = k10.aprsSettings.lastSnapshot?.config;
    if (config == null) return null;
    final call = config.value(K10AprsField.localCall).trim().toUpperCase();
    final ssid = int.tryParse(config.value(K10AprsField.localSsid));
    if (ssid == null || ssid < 0 || ssid > 15) return null;
    final full = ssid == 0 ? call : '$call-$ssid';
    return RfRelay.validCall(full) &&
        full == myFullCall.toUpperCase() ? full : null;
  }

  bool get _k10RfReady => k10Mode == 'app' && k10On && canK10Transmit &&
      _k10LocalCall != null &&
      k10.aprsSettings.lastSnapshot?.supportsTx == true &&
      k10.aprsSettings.isCurrent(k10.aprsSettings.lastSnapshot!) &&
      k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.interval) == '0' &&
      K10AprsTx.validPreamble(k10.aprsSettings.lastSnapshot!.config) &&
      !k10.aprsSettings.txUncertain;

  bool _rfSourceReady(String source) => !_disposed &&
      blacklistHit == null && !versionBlocked && hasConsent(ConsentScope.rf) &&
      switch (source) {
        srcTnc => tncOn && isUp(srcTnc) && tnc.connected && tnc.supportsTx,
        srcAudio => audioOn && isUp(srcAudio) && audio.connected && audio.config.txEnabled,
        srcK10 => _k10RfReady,
        _ => false,
      };

  void _relayRf(List<int> frame, String key, String source, bool Function() enabled,
      {bool gate = false, bool ack = false, K10TxPriority? priority,
        VoidCallback? onAccepted, Duration dedupe = const Duration(seconds: 60)}) {
    final now = DateTime.now();
    if (!_rfSourceReady(source) || !enabled()) {
      _recordRfRelay('not-ready');
      return;
    }
    if (frame.length < 16 ||
        frame.length > (source == srcK10 ? K10AprsTx.maxFrameLength : 330)) {
      _recordRfRelay('frame-size');
      return;
    }
    final cps = k10.aprsSettings;
    final snapshot = cps.lastSnapshot;
    if (source != srcK10) {
      final last = _lastRfRelay[source];
      if (last != null && now.difference(last).inSeconds < _rfGapSeconds(source, snapshot)) {
        _recordRfRelay('rate-limit');
        return;
      }
    }
    final dedupeKey = '$source:$key';
    if (!_rfRelayDedupe.accept(dedupeKey, window: dedupe)) {
      _recordRfRelay('duplicate');
      return;
    }
    final epoch = _rfEpoch;
    bool allowed() => _rfEpoch == epoch && _rfSourceReady(source) && enabled();
    unawaited(() async {
      try {
        if (!allowed()) throw K10AprsFailure.txCancelled;
        final String? error;
        if (source == srcK10) {
          final selected = priority ?? (ack ? K10TxPriority.ack :
              (gate ? K10TxPriority.gateMessage : K10TxPriority.digipeat));
          final request = cps.scheduleTransmit(snapshot!, frame,
              allowed: allowed, priority: selected, key: dedupeKey,
              lifetime: Duration(seconds: ack ? 65 :
                  (selected == K10TxPriority.digipeat ? 20 : 65)));
          _recordRfRelay(ack ? 'ack-queued' : 'tx-queued');
          await request;
          error = null;
        } else {
          _lastRfRelay[source] = now;
          error = source == srcTnc ? tnc.sendAx25(frame) :
              audio.sendAx25(frame, allowed: allowed);
        }
        if (error != null) throw StateError(error);
        if (_disposed || _rfEpoch != epoch) return;
        if (gate) {
          igateToRf++;
          igateLastReject = '';
        }
        packetsTx++;
        _lastTx = DateTime.now();
        _lastRfRelay[source] = _lastTx;
        rfRelayStatus = RfStatus.txAccepted;
        _recordRfRelay(ack ? 'ack-accepted' : 'tx-accepted');
        final line = Ax25.decodeToTnc2(frame) ?? key;
        _pushPacket(Packet(line, RfRelay.source(line) ?? myFullCall,
            'APRS', 'relay', _lastTx, source: source, info: l10n.k10RfTxAccepted));
        onAccepted?.call();
      } catch (e) {
        if (_disposed || _rfEpoch != epoch) return;
        if (e == K10AprsFailure.txCancelled || e == K10AprsFailure.busy ||
            e == K10AprsFailure.conflict) {
          _rfRelayDedupe.forget(dedupeKey);
          _recordRfRelay(e == K10AprsFailure.busy ? 'queue-full' : 'tx-cancelled');
        } else {
          rfRelayStatus = RfStatus.txUnconfirmed;
          _recordRfRelay('tx-error');
          _log(LogLevel.warn, _sourceName(source), '${l10n.k10RfTxUnconfirmed}: $e');
        }
      }
      if (!_disposed) _notify();
    }());
  }

  void _digiFrame(List<int> frame, String source) {
    if (!rfDigipeater || source != rfRelaySource) return;
    if (!_rfSourceReady(source) || (source == srcK10 && !_k10ForwardArmed) ||
        !hasConsent(ConsentScope.igate)) {
      _recordRfRelay('not-ready');
      return;
    }
    if (source == srcK10 && _k10AutoRfAck && (_k10ForwardArmed || k10GlobalTxReady)) {
      final line = Ax25.decodeToTnc2(frame);
      final colon = line?.indexOf(':') ?? -1;
      if (line != null && colon >= 0) {
        final info = line.substring(colon + 1);
        if (info.startsWith(':${myFullCall.padRight(9)}:') &&
            RegExp(r'\{[A-Za-z0-9]{1,5}$').hasMatch(info)) {
          // This station is the final destination; ACK rather than echo it.
          _recordRfRelay('local-message-ack');
          return;
        }
      }
    }
    final limit = rfWideLimit;
    final out = RfRelay.digipeat(frame, myFullCall.toUpperCase(),
        maxWide: limit,
        maxLength: source == srcK10 ? K10AprsTx.maxFrameLength : 330);
    if (out == null) {
      _recordRfRelay('path-or-frame-rejected');
      return;
    }
    final key = RfRelay.rfKey(frame);
    if (key != null) _relayRf(out, key, source,
        () => rfDigipeater && rfRelaySource == source && rfWideLimit == limit &&
            (source != srcK10 || _k10ForwardArmed) &&
            hasConsent(ConsentScope.igate));
  }

  void _gatePacket(String line, String source, {String? associatedRecipient}) {
    final heard = _rfHeard[source]?.active() ?? <String>{};
    final src = RfRelay.source(line);
    void reject(String reason) {
      igateLastReject = reason;
      _recordRfRelay('gate-$reason');
    }
    if (src == null || Igate.noRfGateMarker(line)) {
      reject('invalid-or-no-rf-gate');
      return;
    }
    if (heard.contains(src)) {
      reject('sender-heard-rf');
      return;
    }
    final position = RfRelay.position(line);
    String? recipient = associatedRecipient;
    if (position) {
      if (recipient == null && (!rfForwardCalls.contains(src) || heard.isEmpty)) {
        reject('position-not-allowed');
        return;
      }
    } else {
      final decision = Igate.toRf(tnc2: line, heardOnRf: heard,
          myFullCall: myFullCall, allowMessages: true);
      if (!decision.ok) {
        reject(decision.reason);
        return;
      }
      recipient = Igate.messageAddressee(line.substring(line.indexOf(':') + 1));
    }
    if (recipient != null &&
        (!heard.contains(recipient) || _internetHeard.contains(recipient))) {
      reject('recipient-not-local-rf-only');
      return;
    }
    final out = RfRelay.thirdParty(line, myFullCall.toUpperCase(),
        rfHeader: source == srcK10 ? 'APALOC' : pathFor(source));
    final key = RfRelay.key(line);
    if (out == null || key == null) {
      reject('invalid-third-party');
      return;
    }
    final frame = Ax25.encodeTnc2(out);
    if (frame == null) {
      reject('invalid-frame');
      return;
    }
    final target = recipient;
    bool stillEligible() {
      final current = _rfHeard[source];
      if (current?.contains(src) == true) return false;
      if (target != null &&
          (current?.contains(target) != true || _internetHeard.contains(target))) {
        return false;
      }
      if (position && target == null &&
          (!rfForwardCalls.contains(src) || (current?.active().isEmpty ?? true))) {
        return false;
      }
      return true;
    }
    _relayRf(frame, key, source, () => igateEnabled && igateTwoWay &&
        _igateIsVerified && !passcodeInvalid &&
        rfRelaySource == source && hasConsent(ConsentScope.igate) &&
        (source != srcK10 || _k10ForwardArmed) && stillEligible(),
        gate: true,
        priority: position ? K10TxPriority.gatePosition : K10TxPriority.gateMessage,
        dedupe: position ? const Duration(minutes: 5) : const Duration(seconds: 60),
        onAccepted: !position && target != null && source == srcK10 ? () {
          // Only after a related message has been accepted by the device.
          // A recent cached sender position may follow at low priority,
          // never a blanket rebroadcast of all IS positions.
          final cached = _igatePositions[src];
          if (cached != null &&
              DateTime.now().difference(cached.at) < _igatePositionTtl &&
              stillEligible()) {
            _gatePacket(cached.line, source, associatedRecipient: target);
          }
        } : null);
  }

  void _observeRf(String line, String normalized,
      {required bool rf, required String source}) {
    final local = myFullCall.toUpperCase();
    final src = RfRelay.source(normalized);
    if (src == null) return;
    final now = DateTime.now();
    if (rfFeedbackEnabled && _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds <= 120 &&
        RfRelay.key(line) == _rfBeaconKey) {
      final gate = !rf && source == srcAprsIs
          ? RfRelay.receivingGate(line, local) : null;
      if (gate != null) {
        rfFeedback = RfStatus.ingress;
        _rfFeedbackGate = gate;
        _notify();
      }
    }
    final colon = normalized.indexOf(':');
    if (colon < 0 || _rfAckId == null || _rfAckAt == null ||
        now.difference(_rfAckAt!).inMinutes >= 5 || src != _rfAckPeer ||
        (!rf && source != srcAprsIs)) return;
    final body = normalized.substring(colon + 1);
    final prefix = ':${local.padRight(9)}:';
    if (body == '${prefix}ack$_rfAckId' ||
        body == '${prefix}rej$_rfAckId') {
      rfMessageFeedback = body.contains(':ack') ? RfStatus.ack : RfStatus.rej;
      _rfAckId = null;
      _notify();
    }
  }

  /// K10 自动发射的计时方式：跟随应用自动上报（true）还是独立计时（false）。
  bool k10AutoFollow = false;

  /// K10 独立计时的间隔（秒）；实际发射还会受电台「最短信标间隔」限制。
  int k10AutoIntervalSec = 300;

  /// K10 互联模式：'radio' = 电台自己发信标（App 只喂位置）；
  /// 'app' = App 主导计时、K10 当射频输出（实验，仅 8.01.49）。
  String k10Mode = 'radio';
  K10WorkMode _k10WorkMode = K10WorkMode.custom;
  K10WorkMode get k10WorkMode => _k10WorkMode;
  bool _k10GlobalTxArmed = false;
  bool get k10GlobalTxReady => _k10GlobalTxArmed && _k10RfReady;
  bool get k10ScheduledByApp => _k10GlobalTxArmed &&
      (dataSource == srcK10 || dataSourceMsg == srcK10);
  String? _k10PreviousPos, _k10PreviousMsg;
  List<String>? _k10PreviousExtras;

  /// Do not silently send a K10 message over IS after disconnecting the radio.
  /// Explicitly applying a different preset is the only automatic route restore.
  void _disarmK10Global({bool restoreRoutes = false}) {
    final wasArmed = _k10GlobalTxArmed;
    _k10GlobalTxArmed = false;
    enabledSources.remove(srcK10);
    if (wasArmed) {
      if (dataSource == srcK10) {
        beaconArmed = false;
        beaconEnabled = false;
      }
      _pendingTx.clear();
      _msgResendStopped.addAll(_msgResend.keys);
      _msgResend.clear();
      connected = dataSource != srcK10 && isUp(dataSource);
    }
    if (restoreRoutes) {
      if (dataSource == srcK10) dataSource = _k10PreviousPos ?? srcAprsIs;
      if (dataSourceMsg == srcK10) dataSourceMsg = _k10PreviousMsg ?? srcAprsIs;
      if (_k10PreviousExtras != null) {
        posTxExtra = _k10PreviousExtras!.where(enabledSources.contains).toList();
      }
      _k10PreviousPos = _k10PreviousMsg = null;
      _k10PreviousExtras = null;
    }
  }

  bool useK10ForMessages() {
    if (_disposed || k10PresetBlockers(K10WorkMode.bluetoothTnc).isNotEmpty ||
        !ensureRfConsent(useK10ForMessages)) return false;
    k10Mode = 'app';
    if (_k10WorkMode == K10WorkMode.radio) _k10WorkMode = K10WorkMode.custom;
    rfFeedbackEnabled = true;
    _routeK10Messages();
    _linkUp[srcK10] = k10.connected;
    _refreshConnected();
    _refreshFilter();
    persist();
    _notify();
    _updateNotification();
    return true;
  }

  void _routeK10Messages() {
    if (dataSourceMsg != srcK10) _k10PreviousMsg = dataSourceMsg;
    _pendingTx.clear();
    _msgResendStopped.addAll(_msgResend.keys);
    _msgResend.clear();
    _k10GlobalTxArmed = true;
    enabledSources.add(srcK10);
    dataSourceMsg = srcK10;
  }

  bool _k10PresetUsesTx(K10WorkMode mode) => const {
    K10WorkMode.bluetoothTnc, K10WorkMode.offlineDigi,
    K10WorkMode.offlineAck, K10WorkMode.twoWayGate,
  }.contains(mode);

  List<String> k10PresetBlockers(K10WorkMode mode) {
    if (mode == K10WorkMode.custom) return const [];
    final out = <String>[];
    if (!k10On || !k10.receivingAprs) out.add('link');
    if (_k10PresetUsesTx(mode)) {
      final snapshot = k10.aprsSettings.lastSnapshot;
      if (snapshot == null) {
        out.add('read-config');
      } else {
        if (!snapshot.supportsTx) out.add('firmware');
        if (!k10.aprsSettings.isCurrent(snapshot)) out.add('stale');
        if (snapshot.config.value(K10AprsField.interval) != '0') {
          out.add('native-interval-0');
        }
        if (_k10LocalCall == null) out.add('callsign-ssid');
        if (!K10AprsTx.validPreamble(snapshot.config)) out.add('preamble');
        if (mode == K10WorkMode.offlineAck &&
            snapshot.config.value(K10AprsField.autoReply) != '0') {
          out.add('native-auto-reply-off');
        }
        try {
          K10AprsTx.raw(snapshot.config, '>TEST');
        } catch (_) {
          out.add('aprs-header');
        }
      }
      if (k10.aprsSettings.txUncertain) out.add('tx-uncertain');
      if (blacklistHit != null || versionBlocked) out.add('blocked');
      if (k10.aprsSettings.busy) out.add('cps-busy');
    }
    return out;
  }

  /// Only after explicit mode confirmation. No NOR writes, no immediate RF
  /// transmission and no automatic connection to an Internet server.
  bool applyK10WorkMode(K10WorkMode mode) {
    if (_disposed) return false;
    if (mode == K10WorkMode.custom) {
      _k10WorkMode = mode;
      _notify();
      return true;
    }
    if (k10PresetBlockers(mode).isNotEmpty) return false;
    final tx = _k10PresetUsesTx(mode);
    final gate = mode == K10WorkMode.receiveGate ||
        mode == K10WorkMode.twoWayGate;
    final forward = mode == K10WorkMode.offlineDigi ||
        mode == K10WorkMode.offlineAck || mode == K10WorkMode.twoWayGate;
    if ((gate || forward) && !ensureIgateConsent()) return false;
    if (tx && !ensureRfConsent()) return false;
    _clearRfSession();
    _disarmK10Global(restoreRoutes: true);
    k10.stopAutoBeacon();
    beaconArmed = false;
    beaconEnabled = false;
    k10Mode = tx ? 'app' : 'radio';
    _rfRelaySource = srcK10;
    _k10ForwardArmed = forward && _k10RfReady;
    rfDigipeater = mode == K10WorkMode.offlineDigi && _k10ForwardArmed;
    _k10AutoRfAck = mode == K10WorkMode.offlineAck && _k10ForwardArmed;
    rfFeedbackEnabled = tx;
    // Use existing connection rather than initiating a new network session.
    igateEnabled = gate;
    igateTwoWay = mode == K10WorkMode.twoWayGate && _k10ForwardArmed;
    _igateDedupe.clear();
    _heard.clear();
    if (mode == K10WorkMode.bluetoothTnc) {
      _k10PreviousPos = dataSource;
      _k10PreviousExtras = List<String>.of(posTxExtra);
      _routeK10Messages();
      dataSource = srcK10;
      posTxExtra = [];
    }
    _k10WorkMode = mode;
    _linkUp[srcK10] = k10.connected;
    _refreshConnected();
    _refreshFilter();
    persist();
    _notify();
    _updateNotification();
    return true;
  }

  /// 电台模式时，把手机定位自动写给电台的屏幕/菜单（30 秒节流）。
  bool k10AutoFeed = true;
  DateTime? _lastK10FeedAt;

  void setK10Mode(String v) {
    final m = v == 'app' ? 'app' : 'radio';
    if (k10Mode == m) return;
    if (rfRelaySource == srcK10) _clearRfSession();
    _disarmK10Global(restoreRoutes: true);
    _clearK10Acks();
    _k10WorkMode = K10WorkMode.custom;
    _k10ForwardArmed = _k10AutoRfAck = false;
    k10Mode = m;
    k10.stopAutoBeacon();
    persist();
    _notify();
  }

  void setK10AutoFeed(bool v) {
    if (k10AutoFeed == v) return;
    k10AutoFeed = v;
    persist();
    _notify();
  }

  /// 电台主导模式：位置更新后自动同步给电台（30 秒节流），
  /// 让电台屏幕与 App 的位置一致，用户不用再点「喂位置」。
  void _maybeFeedK10Position() {
    if (k10Mode != 'radio' || !k10AutoFeed || !k10On || !k10.connected) return;
    if (!canK10Transmit) return;
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return;
    final now = DateTime.now();
    final last = _lastK10FeedAt;
    if (last != null && now.difference(last).inSeconds < 30) return;
    final lat = myLat, lng = myLng;
    if (lat == null || lng == null || !myPositionReportable) return;
    _lastK10FeedAt = now;
    unawaited(k10.aprsSettings
        .syncPosition(snapshot, K10AprsPhoneFix(lat, lng, myAlt))
        .catchError((_) {}));
  }

  bool _k10PositionReadyNow() =>
      myPositionReportable &&
      myLat != null &&
      myLng != null &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network');

  bool get _k10PositionReady =>
      myPositionReportable &&
      myLat != null &&
      myLng != null &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network');

  void setK10AutoFollow(bool v) {
    if (k10AutoFollow == v) return;
    k10AutoFollow = v;
    k10.stopAutoBeacon();
    persist();
  }

  void setK10AutoIntervalSec(int v) {
    final n = v.clamp(30, 3600);
    if (k10AutoIntervalSec == n) return;
    k10AutoIntervalSec = n;
    persist();
  }

  /// K10 手动/自动发射成功后的统一记账：数据包页、发帧统计、日志与看门狗。
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {
    if (_disposed) return;
    final now = DateTime.now();
    // Include accepted manual/automatic TX in the common RF cooldown.
    _lastRfRelay[srcK10] = now;
    _noteRfTx(tnc2);
    _lastTx = now;
    packetsTx++;
    _pushPacket(Packet(
      tnc2,
      myFullCall,
      'APRS',
      kind,
      now,
      source: srcK10,
      info: info ?? '蓝牙 APRS 发射',
    ));
    _log(LogLevel.info, 'K10', '${l10n.k10RfTxAccepted}：${_trunc(tnc2)}');
    _notify();
  }

  void _noteRfTx(String line) {
    if (!rfFeedbackEnabled) return;
    final now = DateTime.now();
    if (RfRelay.position(line)) {
      _rfBeaconKey = RfRelay.key(line);
      _rfBeaconAt = now;
      rfFeedback = RfStatus.waitingIngress;
      _rfFeedbackGate = null;
    }
    final colon = line.indexOf(':');
    if (colon >= 0) {
      final message = RegExp(r'^:([^:]{9}):.*\{([A-Za-z0-9]{1,5})$')
          .firstMatch(line.substring(colon + 1));
      if (message != null) {
        _rfAckPeer = message.group(1)!.trim();
        _rfAckId = message.group(2);
        _rfAckAt = now;
        rfMessageFeedback = RfStatus.waitingAck;
      }
    }
  }

  /// 独立计时：K10 按自己的间隔发射（不受应用自动上报开关影响）。
  bool get _k10BackgroundTxClear {
    final cps = k10.aprsSettings;
    final last = _lastRfRelay[srcK10];
    return !cps.scheduledTxBusy && !cps.busy &&
        (last == null || DateTime.now().difference(last).inSeconds >=
            _rfGapSeconds(srcK10, cps.lastSnapshot));
  }

  void _tickK10Beacon() {
    final now = DateTime.now();
    if (_rfBeaconKey != null && _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds > 120) {
      _rfBeaconKey = null;
      if (rfFeedback == RfStatus.waitingIngress) {
        rfFeedback = RfStatus.noIngress;
        _notify();
      }
    }
    if (_rfAckId != null && _rfAckAt != null &&
        now.difference(_rfAckAt!).inMinutes >= 5) {
      _rfAckId = null;
      rfMessageFeedback = RfStatus.noAck;
      _notify();
    }
    if (k10ScheduledByApp || !k10.autoBeaconEnabled || k10AutoFollow ||
        !_k10BackgroundTxClear) return;
    unawaited(k10.tickAutoBeacon(
      DateTime.now(),
      intervalSeconds: k10AutoIntervalSec,
      allowed: () => k10On && canK10Transmit && !k10ScheduledByApp,
      positionReady: _k10PositionReadyNow,
      packet: (config) => K10AprsTx.beacon(
        config,
        myLat!,
        myLng!,
        ambiguity: beaconAmbiguity,
      ),
      onSent: (packet) => noteK10Tx(packet.preview),
    ));
  }

  /// 跟随计时：应用每次真正发出自动信标时，K10 同步在射频上发一帧。
  ///
  /// 应用本身已经是射频来源（TNC/音频）时不再重复发 —— 同一呼号从两条
  /// 射频路径同时出去就是重复报文。
  void _k10FollowBeacon() {
    if (k10ScheduledByApp || !k10AutoFollow || !k10.autoBeaconEnabled || usingRf ||
        !_k10BackgroundTxClear) return;
    if (!k10On || !canK10Transmit || !_k10PositionReadyNow()) return;
    final snapshot = k10.autoBeaconSnapshot;
    if (snapshot == null) return;
    final K10AprsPacket packet;
    try {
      packet = K10AprsTx.beacon(
        snapshot.config,
        myLat!,
        myLng!,
        ambiguity: beaconAmbiguity,
      );
    } on FormatException {
      k10.stopAutoBeacon(failure: K10AprsFailure.txInvalid);
      return;
    }
    unawaited(() async {
      try {
        final sent = await k10.followBeacon(
          snapshot,
          packet,
          allowed: () => k10On && canK10Transmit && _k10PositionReadyNow() &&
              !k10ScheduledByApp,
        );
        if (sent) noteK10Tx(packet.preview);
      } catch (_) {}
    }());
  }

  /// 是否有多条链路在同时工作（此时界面需要区分「发射来源」）
  bool get multiSource => enabledSources.length > 1;

  /// 某条链路的连通状态
  bool isUp(String src) => _linkUp[src] == true;

  /// **发射来源**那条链路是否可用。
  ///
  /// 这是 [connected] 的真实含义（`connected = isUp(dataSource)`）：
  /// 全应用的 `if (connected)` 守卫都只服务于**发射**（信标、消息、ack、
  /// 保活、连接状态文案），所以它表示「现在能不能发」才是对的。
  bool get txSourceUp => isUp(dataSource);

  bool _rxSourceUp(String source) =>
      source == srcK10 ? k10On && k10.receivingAprs : isUp(source);

  /// 是否有任意一条**已启用**链路在收报文。
  ///
  /// 与 [connected] 的区别就是[只读模式]：只启用 PKWDWPL 时
  /// `connected` 为 false（没有发射链路），但报文照样在收 ——
  /// 通知栏、状态显示这类「有没有在工作」的判断必须用本 getter，
  /// 否则会显示成「未连接」，而实际台站已经在上图了。
  bool get rxActive => _rxSourceUp(srcK10) || enabledSources.any(_rxSourceUp);

  /// 只读模式：没有任何**可发射**的已启用来源（当前只可能是「只启用 PKWDWPL」）。
  ///
  /// 此时应用仍然完整可用（接收、地图、台账、距离方位），只是不会发射任何
  /// 报文。界面必须**明确说出来**，否则用户看到「位置未上报」「未连接」
  /// 会以为是坏了。
  /// 当前正在收报文的链路名（用于「仅接收」横幅）。
  ///
  /// 优先说出**非发射来源**的那条 —— 发射来源未连时，用户最需要知道的是
  /// 「那到底哪条在收」。
  String get rxSourceLabel {
    for (final s in [srcTnc, srcAudio, srcPkwdwpl, srcK10, srcAprsIs]) {
      if (s != dataSource && _rxSourceUp(s)) return _sourceName(s);
    }
    for (final s in [srcAprsIs, srcTnc, srcAudio, srcPkwdwpl, srcK10]) {
      if (_rxSourceUp(s)) return _sourceName(s);
    }
    return '—';
  }

  bool get readOnlyMode => !enabledSources.any(canTransmit);

  // ─── 设备占用检测（防止两条链路抢同一台设备）───
  //
  // 为什么必须有：TNC 与 PKWDWPL 都走 SPP / 串口，**两条链路连同一台设备时
  // 接收字节流会被瓜分** ——
  //   * 串口：两个句柄都能打开（共享模式），读到的字节各拿一部分；
  //   * 蓝牙：第二条 RFCOMM 连接会直接顶掉第一条。
  // 症状是「一条能发不能收」或两条都收不全，而**发送完全正常**，所以从界面上
  // 根本看不出原因（用户只会看到「收不到台站了」）。所以宁可在选择与连接时
  // 就拦住，而不是连上之后让人去猜。

  /// 某设备当前被哪条链路**绑定**（null = 没被绑定）
  String? deviceBoundBy(String? deviceId) {
    if (deviceId == null || deviceId.isEmpty) return null;
    if (tnc.device?.id == deviceId) return srcTnc;
    if (pkwdwpl.device?.id == deviceId) return srcPkwdwpl;
    if (nmeaGps.device?.id == deviceId) return srcNmeaGps;
    if (box.device?.id == deviceId) return srcBox;
    if (k10.device?.id == deviceId) return srcK10;
    return null;
  }

  /// TNC 与 PKWDWPL 是否绑定了同一台设备（冲突）
  bool get tncPkwdwplConflict {
    final a = tnc.device?.id;
    return a != null && a.isNotEmpty && a == pkwdwpl.device?.id;
  }

  /// 是否有任意一条链路可用
  bool get anyLinkUp => enabledSources.any(isUp);

  /// 已启用且连上的射频来源（优先发射来源，其次 TNC，最后音频）
  String? get activeRfSource {
    if (usingRf && isUp(dataSource)) return dataSource;
    if (tncOn && isUp(srcTnc)) return srcTnc;
    if (audioOn && isUp(srcAudio)) return srcAudio;
    return null;
  }

  /// 网关是否具备工作条件（**配置层面**）：勾了至少一个射频来源。
  ///
  /// 注意这是「配了没有」，不是「通不通」—— 真正能不能转递要看 [igateActive]。
  /// 两者必须分开：勾选状态用来提示「去勾 TNC/音频」，连通状态用来提示
  /// 「链路没连上」，两者混成一个判断会让提示指向错误的方向。
  bool get igateReady => tncOn || audioOn || k10On || pkwdwplOn;

  /// 射频来源是否**真的有链路在收**（与 [_gateRfToIs] 的真条件一致）。
  bool get igateRfUp =>
      (tncOn && isUp(srcTnc)) ||
      (audioOn && isUp(srcAudio)) ||
      _rxSourceUp(srcK10) ||
      (pkwdwplOn && isUp(srcPkwdwpl));

  /// 网关此刻是否真的在转递：开关开着 + 射频在收 + APRS-IS 连着。
  ///
  /// [_gateRfToIs] 的守卫就是这三个条件，界面用它来判断「统计该不该涨」。
  bool get igateActive => igateEnabled && igateRfUp && isUp(srcAprsIs) &&
      _igateIsVerified && !passcodeInvalid &&
      hasConsent(ConsentScope.igate) && hasConsent(ConsentScope.rf);

  /// 网关开了、条件却没齐时，返回**没齐的那一项**（界面直接显示）。
  ///
  /// 空字符串 = 条件齐了（此时统计不涨只能是因为没有射频流量或被拒，
  /// 那由 igateRfSeen / igateBlocked 两个数说明）。
  String get igateIdleReason {
    if (!igateEnabled) return '';
    if (igateActive) {
      // 条件齐了还一条都没转出去，只可能是**全被环路防护拒收** ——
      // 那是「在正确工作」，但用户看到 0 仍然会以为坏了，所以照样要说。
      return (igateRfSeen > 0 && igateGated == 0 && igateBlocked > 0)
          ? 'all-rejected'
          : '';
    }
    if (!igateReady) return 'no-rf-source';
    if (!igateRfUp) return 'rf-down';
    if (!isUp(srcAprsIs)) return 'is-down';
    if (!_igateIsVerified || passcodeInvalid) return 'is-unverified';
    return 'consent-required';
  }

  /// 按来源取射频中继路径
  String rfPathOf(String src) => src == srcK10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == srcAudio ? audio.config.path : tnc.config.path);

  /// 是否为「射频频段」来源（TNC / 音频）。
  ///
  /// 二者在协议与合规上完全同类：都经电台上空、都用 APALOC 目的呼号、
  /// 都受 67 字符消息上限、自动发射都要显式开关。
  /// （射频下群聊现也开放 —— 见 [groupChatAllowed]；发射路径走 [pathFor]。）
  /// 因此射频相关判断统一用本 getter，避免只改 TNC 漏改音频
  /// （那会导致音频模式下群聊被放行、限长失效这类静默错误）。
  bool get usingK10 => dataSource == srcK10;
  bool get usingRf => usingTnc || usingAudio || usingK10;

  /// 消息那条链路是不是射频（策略帧按它决定带不带 ack）。
  bool get usingRfMsg =>
      dataSourceMsg == srcTnc || dataSourceMsg == srcAudio || dataSourceMsg == srcK10;

  /// 数据来源的中文名（日志用；界面文案一律走 l10n）
  String _sourceName(String s) => s == srcTnc
      ? 'TNC（电台）'
      : (s == srcAudio
          ? '音频（声卡）'
          : (s == srcAcn
              ? 'APRSNETCN'
              : (s == srcPkwdwpl
                  ? 'PKWDWPL（Kenwood）'
                  : (s == srcNmeaGps
                      ? '外接 GPS（蓝牙）'
                      : (s == srcK10 ? '泉盛 K10 Pro（BLE）' : 'APRS-IS')))));

  static const String srcAprsIs = 'aprsis';
  static const String srcTnc = 'tnc';
  static const String srcAudio = 'audio';

  /// PKWDWPL（Kenwood 航点语句）——**只收不发**的来源
  static const String srcPkwdwpl = 'pkwdwpl';

  /// 泉盛 UV-K10 Pro 的 BLE 只读接收（不是 TNC，也不参与发射）。
  static const String srcK10 = 'k10';

  /// 外接 GPS（蓝牙 SPP / NMEA 0183）——**只收不发**的来源。
  ///
  /// 它对应用的意义与其它来源不同：别的来源供的是**报文**（台站、消息），
  /// 它供的是**我自己的位置**（见 [positionSourceNow]）。但生命周期完全同类
  /// （扫设备 → 连 → 断 → 自动重连），所以照样进 [enabledSources] ——
  /// 那样才能复用「勾选 / 连接 / 重连 / 设备占用」这套已经踩出来的机制。
  static const String srcNmeaGps = 'spp';

  /// 盒子链路。**不属于**数据来源，只在「哪条链路占着设备」与
  /// 「重连时要照顾到它」这两件事上出现（见 [box] 的注释）。
  static const String srcBox = 'box';

  /// APRSNETCN 链路（见 [acnLink]）。
  ///
  /// 与 APRS-IS **等价**的一条来源：自己的地址、端口、账号口令、过滤器，
  /// 可以单独启用、单独连、单独当发射来源。只连这一条也成立。
  static const String srcAcn = 'acn';

  /// 可发射的来源（用于「至少要保留一条能发射的链路」与各种发射守卫）。
  ///
  /// 写成集合而不是各处硬写三个比较，是因为以后再加只读来源时
  /// 漏改一处就会出现「发射走了只读链路」这类静默错误。
  static const Set<String> txCapableSources = {
    srcAprsIs,
    srcAcn,
    srcTnc,
    srcAudio,
    srcK10,
  };

  /// 某个来源能否发射
  static bool canTransmit(String src) => txCapableSources.contains(src);

  /// 发射路径 —— 报头目的呼号统一用本应用的 toCall `APALOC`。
  ///
  /// 两种数据来源都用 `APALOC`，这样第三方（aprs.fi 过滤、统计站、地图站
  /// 以及本应用的台站识别）都能凭 tocall 精确筛出 APRSLocus 台站，
  /// 不会与其它 APRS 软件（同样用 `APRS` 作目的呼号）混淆：
  ///   * APRS-IS：`APALOC,TCPIP*`
  ///   * TNC / 音频（射频）：`APALOC` 后接用户配置的中继（如 WIDE1-1,WIDE2-1）
  ///
  /// ⚠️ 勿改回 `APRS`：v1.6.103 曾误将 APRS-IS 模式写成 `APRS,TCPIP*`，
  /// 导致按 `u/APALOC` 订阅的第三方统计站只能收到状态包、收不到位置包
  /// （表现为这些台站在统计站上没有位置）。回归测试见
  /// test/beacon_format_test.dart「发射路径的目的呼号」。
  String get txPath => pathFor(dataSource);

  /// **某一条链路**该用的报头路径（目的呼号 + 中继）。
  ///
  String pathFor(String src) {
    final s0 = _normalizeSrc(src);
    if (s0 == srcK10) {
      final cfg = k10.aprsSettings.lastSnapshot?.config;
      if (cfg == null) return apalocToCall;
      final call = cfg.value(K10AprsField.destination).trim().toUpperCase();
      final ssid = int.tryParse(cfg.value(K10AprsField.destinationSsid)) ?? 0;
      final dest = ssid == 0 ? call : '$call-$ssid';
      final path = cfg.value(K10AprsField.path).trim().toUpperCase();
      return path.isEmpty ? dest : '$dest,$path';
    }
    if (s0 != srcTnc && s0 != srcAudio) return '$apalocToCall,TCPIP*';
    // APRS 卫星模式：射频报文改走卫星路径（默认 ARISS）。
    // 只覆盖 TNC / 音频这两条射频来源，APRS-IS 仍是 APALOC,TCPIP*。
    final p = (satelliteMode && satPath.trim().isNotEmpty)
        ? satPath.trim()
        : rfPathOf(s0).trim();
    // 目的呼号可按外部硬件要求改；默认仍是 APALOC。
    final rawToCall = s0 == srcTnc ? tnc.config.toCall : audio.config.toCall;
    final toCall = normalizeToCall(rawToCall) ?? apalocToCall;
    // 去掉头部逗号/空格，避免出现 `APALOC,,WIDE1-1`
    final cleaned = p.replaceAll(RegExp(r'^[,\s]+'), '');
    return cleaned.isEmpty ? toCall : '$toCall,$cleaned';
  }

  /// 消息那条链路该用的报头路径（[dataSourceMsg] 决定）。
  String get txPathMsg => pathFor(dataSourceMsg);

  /// 把一条**我们自己组出来的报文**的报头改成指定链路该用的路径。
  ///
  /// 只改源呼号等于 [myFullCall] 的报文：网关转递的报文（[Igate] 产出的
  /// `qAR`/`qAO` 路径）与用户手写的报文都不在此列，改了就成伪造路径。
  String lineForLink(String src, String raw) {
    final gt = raw.indexOf('>');
    if (gt <= 0) return raw;
    final colon = raw.indexOf(':', gt);
    if (colon < 0) return raw;
    if (raw.substring(0, gt).trim() != myFullCall) return raw;
    final want = pathFor(src);
    if (raw.substring(gt + 1, colon) == want) return raw;
    return '${raw.substring(0, gt)}>$want${raw.substring(colon)}';
  }

  /// 简单模式（[advChannels] 关）下「启用通道 = 该通道也发位置」。
  ///
  /// 简单模式发送时看的是「已启用 + 已连上」，这份名单只在运行时算，不落盘；
  /// 用户打开某条通道后如果只记在 [enabledSources] 里，切到高级模式时它又是
  /// 没勾的 —— 同一台设备上两种口径自相矛盾（用户报的「关闭高级通道设置后，
  /// 启用其中一个通道，该通道的位置发射也该跟着开启」）。所以启用链路时把这条
  /// 同时记进 [posTxExtra]（高级模式用的那份勾选），关掉时由 [toggleSource]
  /// 删掉，两边永远一致。
  void _notePosTxLink(String src) {
    if (advChannels || !canTransmit(src) || posTxExtra.contains(src)) return;
    posTxExtra = <String>[...posTxExtra, src];
  }

  /// 启用/停用某条链路（多选）。
  ///
  /// 不能把最后一个来源关掉 —— 那样应用会变成「什么都不收」，
  /// 而界面上又没有任何东西提示，比报错更难排查。
  Future<void> toggleSource(String src, bool on) async {
    final s0 = _normalizeSrc(src);
    if (s0 == srcK10) {
      if (!on) { _disarmK10Global(); _clearK10Acks(); }
      _refreshConnected();
      _notify();
      return;
    }
    if (on) {
      if (enabledSources.contains(s0)) return;
      enabledSources.add(s0);
      _notePosTxLink(s0);
    } else {
      if (!enabledSources.contains(s0)) return;
      if (enabledSources.length <= 1) {
        _log(LogLevel.warn, '连接', '至少要保留一个数据来源');
        return;
      }
      enabledSources.remove(s0);
      // 关掉的正好是发射来源 → 换一个还在用的。
      //
      // 优先换**能发射**的来源；一个都没有时（例如只留了 PKWDWPL）就保持原值
      // 不动 —— 此时进入 [readOnlyMode]，台站照收、照上图，只是不再发射。
      //
      // ⚠️ 这里**刻意允许**只剩只读来源：拿电台当纯接收机用（挂机收台站/
      // 记台账）是完全合理的用法，早期版本把它当成配置错误挡掉了，是过度的
      // 家长式判断。只留只读来源带来的后果（不会发射）由界面明说，见
      // [readOnlyMode] 与主页横幅。
      if (dataSource == s0) {
        dataSource =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSource);
      }
      if (dataSourceMsg == s0) {
        dataSourceMsg =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSourceMsg);
      }
      if (posTxExtra.contains(s0)) {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    }
    if (s0 == srcTnc || s0 == srcAudio) {
      _igateDedupe.clear();
      _heard.clear();
    }
    _reconcileSources();
    persist();
    _notify();
    _updateNotification();
  }

  /// 启用/停用 IC-705 Wi-Fi 直连（作为独立数据来源）
  Future<void> toggleIcomLan(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.icomLan;
      audio.config.source = AudioSource.icomLan;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!_userDisconnected) await _connectAudio();
      }
    } else {
      if (icomLanOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  /// 启用/停用 AFSK 系统声卡（作为独立数据来源）
  Future<void> toggleAudioDevice(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.device;
      audio.config.source = AudioSource.device;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!_userDisconnected) await _connectAudio();
      }
    } else {
      if (audioDeviceOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  /// 指定 IC-705 为发射来源
  /// 把 WLAN 电台设为发射来源；[forMsg] 为真时只改消息那条。
  Future<void> setTxIcomLan({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.icomLan;
    audio.config.source = AudioSource.icomLan;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!_userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  /// 指定 AFSK 系统声卡为发射来源；[forMsg] 为真时只改消息那条。
  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.device;
    audio.config.source = AudioSource.device;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!_userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  /// 确保某条链路处于「已启用」状态（幂等）。
  ///
  /// 给**设备页的手动连接**用：用户在那里点了「连接」，意图就是让这条链路上线
  /// 工作，那就必须同时把它算作已启用 —— 否则会进入一个**自相矛盾的状态**：
  /// 链路已连上、报文也在收，但界面上全部显示未连接。
  ///
  /// 为什么界面看不出来：「当前链路」卡遍历 [enabledSources]（未启用就整行不渲染）、
  /// 主页横幅只能表达「发射来源通不通」、[anyLinkUp] 也只数已启用的链路。
  /// 于是「PKWDWPL 已连上」这件事在主界面上没有任何地方能体现，
  /// 用户看到的就是「一直显示未连接」。
  ///
  /// 不调 [_reconcileSources]：调用方刚连上，不需要再去对齐一次链路。
  void ensureSourceEnabled(String src) {
    final s0 = _normalizeSrc(src);
    if (enabledSources.contains(s0)) return;
    enabledSources.add(s0);
    _notePosTxLink(s0);
    _log(LogLevel.info, '连接', '${_sourceName(s0)} 已加入数据来源（设备页手动连接）');
    persist();
    _notify();
    _updateNotification();
  }


  /// 设备页**手动**连接某条链路之后调用：把结果同步回 AppState。
  ///
  /// 为什么必须有它：两个设备页都是**直接**调链路对象的 `connect()` /
  /// `disconnect()` 的（不经过 [_connectTnc] / [_connectPkwdwpl] 那条自动连接
  /// 路径），于是有两件事不会自动发生，而它们各自都会让界面与事实不符：
  ///
  ///   ① [_linkUp] 表不会更新。[connected] 是从它推导的
  ///      （`connected = isUp(dataSource)`），而任何 _setLinkUp 都会重算一遍 ——
  ///      所以手动连接后写 `connected = true` 只能维持到下一次重算，
  ///      之后又变回 false，表现为「连上了却一直显示未连接」。
  ///   ② 来源没置为启用时，「当前链路」卡整行不渲染（它遍历 enabledSources），
  ///      主页横幅也只能说「未连接 APRS-IS 服务器」。
  ///
  /// 一句话：**设备页的连接事件必须回到 AppState 这台账本上**。
  void adoptDeviceLink(String src, bool up) {
    final s0 = _normalizeSrc(src);
    if (!up) _rfSessionEnded(s0);
    if (up) ensureSourceEnabled(s0);
    _setLinkUp(s0, up);
    _notify();
    _updateNotification();
  }

  /// 设备页手动连/断**盒子**之后，把结果同步回 [_linkUp]。
  ///
  /// 为什么不复用 [adoptDeviceLink]：那个会 `ensureSourceEnabled` ——
  /// 把 'box' 塞进 [enabledSources] 会让它被当成报文来源（多选里多一项、
  /// 参与发射来源编排），而盒子根本不是来源。这里只记链路表。
  void adoptBoxLink(bool up) {
    _setLinkUp(srcBox, up);
    _notify();
  }

  /// 设备页手动连/断 **K10 Pro** 之后，把结果同步回 [_linkUp]。
  ///
  /// 与盒子同理：K10 只是只读接收端，不进入 [enabledSources]，
  /// 否则它会被当成可编排的报文来源（实际上不能发）。
  void adoptK10Link(bool up) {
    if (up) _stopK10Reconnect();
    if (!up) _rfSessionEnded(srcK10);
    _setLinkUp(srcK10, up);
    _notify();
    _updateNotification();
  }

  /// 设备页连接**之前**的守卫：返回 null 表示可以连，否则返回不可连的原因。
  ///
  /// 为什么不能只把关卡放在 [_connectTnc] / [_connectPkwdwpl] 里：那两个方法
  /// 只在 AppState 自己的自动连接路径上跑，而**设备页是直接调链路对象的**，
  /// 不过那一关。所以设备页必须先问这个。
  ///
  /// 语义刻意不对称：
  ///   * **TNC** 是发射链路，优先 —— 冲突时先把 PKWDWPL 断开让出设备，返回 null；
  ///   * **PKWDWPL** 是只读链路 —— 冲突时直接拒绝，避免抢走 TNC 的接收字节流。
  Future<String?> guardDeviceConnect(String src) async {
    final s0 = _normalizeSrc(src);
    // 盒子是**最低优先**的链路：它既不是报文来源、也不参与发射编排，
    // 所以「别的链路要用的设备正被盒子占着」时，让盒子先让路。
    // 反过来，盒子绝不抢别人的设备（下面直接拒绝）。
    final wantId = _targetDeviceId(s0);
    if (s0 != srcBox &&
        wantId != null &&
        box.connected &&
        box.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '盒子正占用 ${box.device?.label}：已先断开盒子，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await box.disconnect(manual: false);
      _setLinkUp(srcBox, false);
    }
    // 外接 GPS 与盒子同为**最低优先**的链路（它只供位置、不供报文）：
    // 别的链路要用的设备正被它占着时，同样先断开让路。
    if (s0 != srcNmeaGps &&
        wantId != null &&
        nmeaGps.connected &&
        nmeaGps.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '外接 GPS 正占用 ${nmeaGps.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await nmeaGps.disconnect(manual: false);
      _setLinkUp(srcNmeaGps, false);
    }
    // K10 Pro 也是**只读、最低优先**：别的链路要用的设备正被它占着时先让路。
    if (s0 != srcK10 &&
        wantId != null &&
        k10.connected &&
        k10.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        'K10 Pro 正占用 ${k10.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await k10.disconnect(manual: false);
      _setLinkUp(srcK10, false);
    }
    if (s0 == srcK10) {
      // 只读且优先级最低：设备被任何其它链路绑着就拒绝，绝不抢。
      final owner = deviceBoundBy(k10.device?.id);
      if (owner != null && owner != srcK10) {
        k10.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcBox) {
      final owner = deviceBoundBy(box.device?.id);
      if (owner != null && owner != srcBox) {
        box.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcNmeaGps) {
      // 只读且优先级最低：设备被任何其它链路绑着就拒绝，绝不抢。
      final owner = deviceBoundBy(nmeaGps.device?.id);
      if (owner != null && owner != srcNmeaGps) {
        nmeaGps.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (!tncPkwdwplConflict) return null;
    if (s0 == srcTnc) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
      return null;
    }
    if (s0 == srcPkwdwpl) {
      pkwdwpl.lastError = 'device-in-use';
      return 'device-in-use';
    }
    return null;
  }

  /// 把设备从「另一条同源链路」手里**接管**过来（issue #42）。
  ///
  /// 典型场景：同一台电台先给 TNC 用，回头只想让它输出 `$PKWDWPL`（或反过来）
  /// —— 电台只有一根线、一个口。旧行为是设备在列表里被标成「已被 TNC 使用，
  /// 不能重复绑定」，必须先回 TNC 页点一次「解除绑定」，哪怕 TNC 早就断开了。
  ///
  /// 判据从「有没有被绑定」换成「有没有**正在被使用**」：
  ///   * 对方已断开 → 直接接管，并把对方那份绑定清掉（不清的话
  ///     [tncPkwdwplConflict] 会一直报警，PKWDWPL 还会被
  ///     [guardDeviceConnect] 当成冲突拒连）；
  ///   * 对方还连着 → 不抢，返回 false，设备页仍显示「已被 XX 使用」。
  ///
  /// 只处理 TNC ↔ PKWDWPL：它们指的本就是同一台电台的两个端口，「换一种读法」
  /// 时用户换的是链路、不是设备。K10 / 盒子 / 外接 GPS 各有各的设备，不在接管
  /// 范围（它们的绑定仍由 [deviceBoundBy] 拦住）。
  bool takeOverDeviceBinding(String src, TncDevice? device) {
    if (device == null || device.id.isEmpty) return false;
    final s0 = _normalizeSrc(src);
    final owner = deviceBoundBy(device.id);
    if (owner == null || owner == s0) return true;
    final radioPorts = (s0 == srcTnc && owner == srcPkwdwpl) ||
        (s0 == srcPkwdwpl && owner == srcTnc);
    // 用链路自己的 connected 判断（它才是事实来源；[_linkUp] 只是界面账本）。
    final ownerBusy = owner == srcTnc ? tnc.connected : pkwdwpl.connected;
    if (!radioPorts || ownerBusy) return false;
    // 清掉对方的绑定：同一台设备只留一条链路指向它，否则下次连接又会被
    // 冲突守卫拦下，用户看到的就是「换了个页面还是连不上」。
    if (owner == srcTnc) {
      tnc.bind(null);
    } else {
      pkwdwpl.bind(null);
    }
    _log(
      LogLevel.info,
      '设备',
      '${_sourceName(owner)} 已断开：${device.label} 的绑定转给 '
          '${_sourceName(s0)}（无需手动解绑）',
    );
    _notify();
    return true;
  }

  /// 指定**发射**来源（必须已启用）
  void setTxSource(String src) {
    final s0 = _normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSource == s0) return;
    // 只读来源永远不能成为发射来源（UI 也不给它圆点，这是第二道防线）
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSource == srcK10 && s0 != srcK10) {
      _clearK10Acks();
      beaconArmed = false;
      beaconEnabled = false;
      _k10WorkMode = K10WorkMode.custom;
    }
    dataSource = s0;
    _log(LogLevel.info, '连接', '发射来源切换为 ${_sourceName(s0)}');
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  /// 位置/状态报文的发射链路开关（可多选）。
  ///
  /// 至少要留一条：取消最后一条没有意义，也不会有任何报文发出去。
  void togglePosTx(String src) {
    final s0 = _normalizeSrc(src);
    // K10 preset has a single explicit RF route; no implicit multi-path TX.
    if (usingK10 || s0 == srcK10) return;
    if (posTxHas(s0)) {
      if (s0 == dataSource) {
        // 取消的是主链路：把另一条顶上来；只剩它一条时不动。
        if (posTxExtra.isEmpty) return;
        dataSource = posTxExtra.removeAt(0);
      } else {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    } else {
      if (!enabledSources.contains(s0) || !canTransmit(s0)) return;
      posTxExtra = [...posTxExtra, s0];
    }
    _log(LogLevel.info, '连接',
        '位置/状态报文发射链路：${posTxTargets.map(_sourceName).join(' + ')}');
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  /// 位置/状态报文实际要发的链路，第一条是 [dataSource]。
  ///
  /// 两种模式（见 [advChannels]）：
  ///   * 高级（true）：用户逐条勾的 —— [dataSource] + [posTxExtra]；
  ///   * 默认（false）：所有已启用**且已连上**的可发射链路。
  ///
  /// 没连上的链路不进默认列表：勾着却发不出去，每次信标都会在日志里留一条
  /// not-connected，而用户并没有做错什么。一条都没连上时仍返回主链路，让
  /// 发送路径照常报错，而不是静默不发。
  List<String> get posTxTargets {
    if (dataSource == srcK10) return [srcK10];
    if (advChannels) {
      return <String>[
        dataSource,
        ...posTxExtra.where((s) => s != dataSource && s != srcK10),
      ];
    }
    final out = <String>[
      if (isUp(dataSource)) dataSource,
      for (final s in enabledSources)
        if (s != dataSource && s != srcK10 && canTransmit(s) && isUp(s)) s,
    ];
    return out.isEmpty ? <String>[dataSource] : out;
  }

  /// 指定**消息**的发射来源（同样必须已启用、可发射）。
  void setTxMsgSource(String src) {
    final s0 = _normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSourceMsg == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSourceMsg == srcK10 || s0 == srcK10) {
      _clearK10Acks();
      _pendingTx.clear();
      _msgResendStopped.addAll(_msgResend.keys);
      _msgResend.clear();
      _k10WorkMode = K10WorkMode.custom;
    }
    dataSourceMsg = s0;
    _log(LogLevel.info, '连接', '消息发射来源切换为 ${_sourceName(s0)}');
    persist();
    _notify();
    _updateNotification();
  }

  String _normalizeSrc(String src) {
    if (src == srcAcn) return srcAcn;
    if (src == srcTnc) return srcTnc;
    if (src == srcAudio) return srcAudio;
    if (src == srcPkwdwpl) return srcPkwdwpl;
    if (src == srcNmeaGps) return srcNmeaGps;
    if (src == srcBox) return srcBox;
    if (src == srcK10) return srcK10;
    return srcAprsIs;
  }

  /// 某条链路当前**绑定**的设备 id（「谁占着这台设备」的判断用）
  String? _targetDeviceId(String src) {
    switch (src) {
      case srcTnc:
        return tnc.device?.id;
      case srcPkwdwpl:
        return pkwdwpl.device?.id;
      case srcNmeaGps:
        return nmeaGps.device?.id;
      case srcBox:
        return box.device?.id;
      case srcK10:
        return k10.device?.id;
      default:
        return null;
    }
  }

  /// 让「实际链路」与「已启用集合」对齐：新启用的连上，取消启用的断开。
  ///
  /// 只在「本来就在工作」时才顺手连上新勾选的来源（[wasActive]）：
  ///   * 用户已经连上在收报文时勾一条新链路 → 立刻连上，符合直觉；
  ///   * 用户还没点连接（或刚手动断开）时勾选 → 只做准备、不偷偷发起连接。
  ///     这一点很重要：否则「勾一下」会变成一次真实的网络/蓝牙操作，
  ///     既意外（用户只是想改配置），也让人无法先配好再连。
  Future<void> _reconcileSources() async {
    final wasActive = anyLinkUp || _connectingAll;
    // 断掉不再需要的
    if (!aprsIsOn && isUp(srcAprsIs)) {
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
    }
    if (!tncOn && isUp(srcTnc)) await tnc.disconnect(manual: false);
    if (!audioOn && isUp(srcAudio)) await audio.disconnect(manual: false);
    if (!pkwdwplOn && isUp(srcPkwdwpl)) {
      await pkwdwpl.disconnect(manual: false);
    }
    if (!nmeaGpsOn && isUp(srcNmeaGps)) {
      await nmeaGps.disconnect(manual: false);
    }
    if (!k10On && isUp(srcK10)) {
      await k10.disconnect(manual: false);
    }
    // APRSNETCN 与 APRS-IS 同类：停用就断开，不是留一条挂着。
    if (!acnOn && isUp(srcAcn)) _dropAcn();
    _setLinkUp(srcTnc, tnc.connected);
    _setLinkUp(srcAudio, audio.connected);
    _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    _setLinkUp(srcNmeaGps, nmeaGps.connected);
    _setLinkUp(srcK10, k10.connected);
    // 连上新启用的（仅当本来就在工作）
    if (wasActive && !_userDisconnected) await _connect();
  }

  /// 由各链路状态推导「发射来源是否可用」。
  ///
  /// 统一从这里推导，而不是让各条连接逻辑各自去写 `connected = true/false`
  /// —— 多选之后那样写必然出现「IS 已断但界面显示已连接」这类错乱。
  void _refreshConnected() {
    // 如果当前发射来源根本没启用（或互联网链路已被关闭），而另一条可发射
    // 链路已经连上，就把它接为当前来源。否则会出现「音频链路已连上，但
    // 主页仍显示未连接、甚至要求先打开 APRS-IS」——connected 只看 dataSource。
    final sourceStale = !enabledSources.contains(dataSource) ||
        (dataSource == srcAprsIs && !aprsIsOn);
    if (dataSource != srcK10 && !isUp(dataSource) && sourceStale) {
      final alt = _firstUpTxSource(exclude: dataSource);
      if (alt != null) dataSource = alt;
    }
    final msgStale = !enabledSources.contains(dataSourceMsg) ||
        (dataSourceMsg == srcAprsIs && !aprsIsOn);
    if (dataSourceMsg != srcK10 && !isUp(dataSourceMsg) && msgStale) {
      final alt = _firstUpTxSource(exclude: dataSourceMsg);
      if (alt != null) dataSourceMsg = alt;
    }
    connected = dataSource == srcK10 ? k10GlobalTxReady : isUp(dataSource);
  }

  /// 已启用、可发射、且已经连上的第一条链路（自动接手当前来源用）。
  String? _firstUpTxSource({required String exclude}) {
    for (final s in enabledSources) {
      if (s == exclude || s == srcK10 || !canTransmit(s) || !isUp(s)) continue;
      return s;
    }
    return null;
  }

  /// 仅测试用：直接设置某条链路的连通状态。
  ///
  /// 生产代码不要用它 —— 正常路径是各条链路的连接逻辑调用 [_setLinkUp]。
  @visibleForTesting
  void debugSetLinkUp(String src, bool up) => _setLinkUp(src, up);

  /// 仅测试用：模拟「用户自己点了连接 / 断开」这一计划内动作。
  ///
  /// 生产路径走 [toggleConnect]（连接与断开两个分支）和 [factoryReset]，
  /// 它们都从 [_plannedLinkChange] 进；单测里跑真实的 [toggleConnect] 会碰
  /// 平台通道，所以留这个口子（与 [debugSetLinkUp] 同理）。
  @visibleForTesting
  void debugPlannedLinkChange({required bool disconnecting}) =>
      _plannedLinkChange(disconnecting: disconnecting);

  /// 仅测试用：模拟「本轮重新拿到了一次定位」。
  ///
  /// 生产代码不要用它 —— 真实定位通过 [_onFix] 打开上报闸（[myPositionReportable]）。
  /// 测试若直接改 `_pendingSavedPos`（私有）也改不到，所以留这个口子。
  @visibleForTesting
  void debugSetFreshFix() => _pendingSavedPos = false;

  /// 测试口子：喂一条收到的报文（走真实的收包路径，含订阅记账）。
  ///
  /// 生产代码不要用它 —— 真实报文从各条链路的 `onLine` 进来。
  @visibleForTesting
  void debugFeedLine(String line) =>
      _onAprsLine(line, rf: false, source: srcAprsIs);

  @visibleForTesting
  void debugAgeSubNotify(String ruleId, Duration ago) {
    if (!_subNotifiedAt.containsKey(ruleId)) return;
    _subNotifiedAt[ruleId] = DateTime.now().subtract(ago);
  }

  /// 仅测试用：模拟「当前坐标只是上次保存的位置、尚未重新定位」。
  @visibleForTesting
  void debugSetSavedPosPending() => _pendingSavedPos = true;

  /// 仅测试用：用当前 [MotionService.instance.sample] 同步一次步数。
  ///
  /// 生产路径只在定位回调 / 启动传感器后调用 [_syncSteps]（需要平台通道），
  /// 单测里用这个口子直接驱动基线算法。
  @visibleForTesting
  void debugSyncSteps() => _syncSteps();

  /// 「计划内」的连接变动 —— 用户自己点的连接 / 断开 / 恢复出厂。
  ///
  /// 两件事必须成对做，所以合成一个口子，别再各写各的：
  ///   * 压住或放开自动重连（[_userDisconnected]）；
  ///   * 作废本次连接的「开始上报」确认（[beaconArmed]）—— 用户自己的动作算
  ///     「新的一次连接」，坐标要重新看过再确认。
  ///
  /// **计划外**的掉线自愈**不**走这里（见 [beaconArmed] 的长注释）：链路自己
  /// 掉、自己连回来的，确认要留着 —— 用户要求「计划外断开可以直接重连」。
  void _plannedLinkChange({required bool disconnecting}) {
    _userDisconnected = disconnecting;
    beaconArmed = false;
    if (disconnecting) {
      _stopK10Reconnect();
      _clearRfSession();
    }
  }

  void _setLinkUp(String src, bool up) {
    if (src == srcAprsIs && !up) _igateIsVerified = false;
    if (!up) _rfSessionEnded(src);
    final wasConnected = connected;
    _linkUp[src] = up;
    _refreshConnected();
    if (connected != wasConnected) _notify();
  }

  /// 该链路是否因**设备冲突**而根本不可能连上。
  ///
  /// 用于让重连逻辑跳过它 —— 否则会变成**无限重连**：
  /// [_scheduleReconnectIfNeeded] 的判据是「全部 enabledSources 都 up」，
  /// 而被冲突拦下的 PKWDWPL 永远不可能 up，于是定时器会 8→16→32→60 秒
  /// 无休止地重试下去（用户看不到任何变化，只浪费电）。
  bool blockedByConflict(String src) =>
      _normalizeSrc(src) == srcPkwdwpl && tncPkwdwplConflict;

  /// 该链路是否处于「重试也没用」的失败状态。
  ///
  /// 为什么要单独判它：这类链路**永远不可能连上**，若照常排重连，定时器就
  /// 会一直空转。空转不只是耗电 —— 每次 tick 都会走一遍 [_connect]，
  /// 而旧实现里那会**反复重建 APRS-IS 连接并泄漏 socket**（见
  /// `net/aprs_io.dart` 的 connect 注释），于是报文被重复处理、越用越卡。
  ///
  /// 只把**确定性**的原因算作永久失败：未绑定设备 / 平台不支持 /
  /// 被设备冲突拦下。「没权限」不算 —— 用户授权后就能连上。
  bool _permanentlyDown(String src) {
    switch (_normalizeSrc(src)) {
      case srcTnc:
        return tnc.device == null ||
            tnc.lastError == TncStatus.noDevice ||
            tnc.lastError == TncStatus.unsupported;
      case srcAudio:
        // 音频没有「设备绑定」概念，只有「平台不支持」是永久性的
        return audio.lastError == 'unsupported';
      case srcPkwdwpl:
        return blockedByConflict(srcPkwdwpl) ||
            pkwdwpl.device == null ||
            pkwdwpl.lastError == 'no-device' ||
            pkwdwpl.lastError == 'unsupported' ||
            pkwdwpl.lastError == 'device-in-use';
      case srcBox:
        return box.device == null ||
            box.lastError == BoxStatus.noDevice ||
            box.lastError == BoxStatus.unsupported ||
            box.lastError == 'device-in-use';
      case srcNmeaGps:
        return nmeaGps.device == null ||
            nmeaGps.lastError == NmeaGpsStatus.noDevice ||
            nmeaGps.lastError == NmeaGpsStatus.unsupported ||
            nmeaGps.lastError == 'device-in-use';
      case srcK10:
        return k10.device == null ||
            k10.lastError == K10Status.noDevice ||
            k10.lastError == K10Status.unsupported ||
            k10.lastError == 'device-in-use';
      default:
        return false;
    }
  }

  /// 「该做的都做完了」：每条已启用链路要么通了、要么不可能通/重试也没用。
  ///
  /// 专门抽出来避免两处重连判断（排程时、定时器触发时）写得不一致 ——
  /// 只改一处就会漏成无限重连。
  bool get _allExpectedLinksUp {
    // 盒子不在 enabledSources 里（它不是报文来源），但同样是「期望连上」的
    // 一条链路 —— 不把它算进来，它掉线之后重连定时器就再也不会重试。
    if (boxOn && !box.connected && !_permanentlyDown(srcBox)) return false;
    return enabledSources.where((s) => s != srcK10).every(
        (s) => isUp(s) || blockedByConflict(s) || _permanentlyDown(s));
  }

  /// 任一已启用来源掉线就安排重连（不是只看发射来源）
  void _scheduleReconnectIfNeeded() {
    if (_userDisconnected) return;
    if (_allExpectedLinksUp) return;
    _scheduleReconnect();
  }

  // 坐标显示：'wgs84' 标准 / 'gcj' 高德火星坐标
  String coordDatum = 'wgs84';

  /// 经纬度**显示格式**：'dec' 十进制度 / 'dm' 度分 / 'dms' 度分秒。
  ///
  /// 只换给人看的字符串（见 coord_format.dart），报文与所有计算仍用十进制度。
  String coordFormat = 'dec';

  /// 当前显示格式（枚举）
  CoordFormat get coordFmt => coordFormatOf(coordFormat);

  void setCoordFormat(String v) {
    final n = coordFormatName(coordFormatOf(v));
    if (n == coordFormat) return;
    coordFormat = n;
    notifyListeners();
    persist();
  }

  /// 地图正中那一圈的经纬度读数（见 MapPage 的「中心读数」）。
  ///
  /// **默认关**。它是一件「要知道的时候才要」的东西：读数是给「正中这个点
  /// 在哪」用的，平时只挡地图。开关有两个入口 —— 地图工具列里那一颗（就地
  /// 开关）与 设置 → 显示 → 地图，两处改的是同一个值，都持久化。
  bool mapCenterCoord = false;

  void setMapCenterCoord(bool v) {
    if (v == mapCenterCoord) return;
    mapCenterCoord = v;
    notifyListeners();
    persist();
  }

  // 深色模式
  bool darkMode = false;

  // 顶栏天气组件（和风天气：当前位置天气 + 温度）
  bool weatherEnabled = true;

  /// **公告横幅**（设置 → 显示）。默认**开**：用户要的是「用户可以打开」，
  /// 而默认关等于没人看得见 —— 公告的意义就在于被看到。不想要的人可以关掉，
  /// 关掉后**不再发起网络请求**（见 notice_banner.dart）。
  bool noticeBanner = true;

  /// 切换顶栏天气组件
  void setWeatherEnabled(bool v) {
    weatherEnabled = v;
    persist();
    _notify();
  }

  // 公告的开关与「关掉的是哪一条」（noticeIdentity）放在一起 —— 见下方
  // setNoticeBanner / onNoticeLoaded：两处各写一遍持久化必然漂。

  // 界面语言：'' = 跟随系统；'zh' 中文；'en' English
  String locale = '';

  // ─── 界面材质（磨砂玻璃 / 云母）───
  //
  // 存字符串（'' = 关闭）而不是 bool：材质是**多档**的，将来加一档
  // （例如「亚克力」或「跟随系统」）不需要改存储格式，也不会让旧值变成乱码。
  // 认不出的值一律回落「关闭」（见 uiMaterialOf）。
  String uiMaterial = '';

  /// 切换界面材质。
  ///
  /// 切完必须调 [applySavedTheme]：材质写在 C 这个全局调色板上，它不在
  /// ThemeData 里，所以除了重算没有别的生效路径（否则表现就是「点了没反应」，
  /// 要退出重进才生效）。
  void setUiMaterial(String v) {
    final n = uiMaterialOf(v);
    uiMaterial = uiMaterialName(n);
    applySavedTheme();
    persist();
    _notify();
  }

  /// 当前材质的枚举形式（界面直接读这个）
  UiMaterial get uiMaterialValue => uiMaterialOf(uiMaterial);

  // ─── 界面布局（v1.6.139 的「UI 2.0」）───
  //
  // 同为显示偏好，与材质独立可组合：'' = 1.0 经典布局，'sheet' = 2.0 地图为基底。
  // 认不出的值一律回落 1.0 —— 布局选错会让人找不到导航，比颜色错严重得多。
  String uiLayout = '';

  /// 切换界面布局。
  ///
  /// 切完同样要 [applySavedTheme]（布局写在 C 这个全局调色板上，除了重算没有
  /// 别的生效路径）；App 侧的 `_onThemeChange` 会发现 uiLayout 变了并重建。
  void setUiLayout(String v) {
    uiLayout = uiLayoutName(uiLayoutOf(v));
    // 选了 1.0/2.0 就退出其它顶层模式（卫星/精简/轻便是并列的，不叠加）。
    satelliteMode = false;
    liteMode = false;
    lightMode = false;
    applySavedTheme();
    persist();
    _notify();
  }

  UiLayout get uiLayoutValue => uiLayoutOf(uiLayout);

  /// 当前顶层模式：卫星 > 精简 > 轻便 > 2.0/1.0。
  AppMode get appMode {
    if (satelliteMode) return AppMode.satellite;
    if (liteMode) return AppMode.lite;
    if (lightMode) return AppMode.light;
    return uiLayoutValue == UiLayout.sheet ? AppMode.sheet : AppMode.classic;
  }

  /// 切换顶层模式。五种模式互斥：选一个就把其它的关掉。
  void setAppMode(AppMode m) {
    if (m == appMode) return;
    if (m == AppMode.classic) {
      satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.classic);
    } else if (m == AppMode.sheet) {
      satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else if (m == AppMode.lite) {
      satelliteMode = false;
      lightMode = false;
      liteMode = true;
    } else if (m == AppMode.light) {
      satelliteMode = false;
      liteMode = false;
      lightMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else {
      liteMode = false;
      lightMode = false;
      satelliteMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    }
    applySavedTheme();
    persist();
    _notify();
    _updateNotification();
  }

  // ─── 自选模块 + 精简模式 ───
  //
  // 存「关掉的模块 id」，默认全开（理由见 features.dart 顶部）。精简模式是
  // **另一件事**：它不看模块开关，直接把附加模块全按掉，并把外壳换成
  // lite_shell.dart 那套极简布局 —— 用户要的是「回到最初的 APRS 工具」。
  //
  // 所以模块开关不会被精简模式改写：关掉精简模式，用户自己关过的那几个照旧
  // 关着。把两组状态合并会导致「开一次精简模式，我调好的模块全丢了」。
  bool liteMode = false;

  /// 轻便模式：与精简并列，但保留地图外壳（[LightShell]）。
  bool lightMode = false;

  /// 被关掉的模块 id（空 = 全部打开）。
  final Set<String> featuresOff = <String>{};

  /// 这个模块现在要不要显示。
  ///
  /// 精简模式下一律 false —— 调用点只要问这一句就够了，不必每处再写
  /// `liteMode || …`（写漏一处就是「精简模式里还留着一个额外入口」）。
  bool featureOn(String id) =>
      !liteMode && !lightMode && !featuresOff.contains(id);

  bool featureEnabled(AppFeature f) => featureOn(f.id);

  /// 云同步要不要在这个设备上存在。
  ///
  /// 它不是 APRS 收发的必需品：关掉之后「APRSNETCN」页里那些卡不出现，
  /// 定时同步与手动同步也一律不发请求。链路本身不受影响。
  bool get cloudSyncOn => featureEnabled(AppFeature.cloudSync);

  /// 打开 / 关掉一个模块。认不出的 id 直接忽略（脏偏好不该造出幽灵开关）。
  void setFeature(String id, bool on) {
    if (appFeatureById(id) == null) return;
    final changed = on ? featuresOff.remove(id) : featuresOff.add(id);
    if (!changed) return;
    persist();
    _notify();
  }

  /// 切换精简模式。
  ///
  /// 走 [applySavedTheme]：它写在 `C` 这个全局调色板上（见 theme.dart 的
  /// `C.liteMode`），而外壳是在 app.dart 里按 `C` 选的 —— 不重算就会出现
  /// 「开关点了，界面还是老样子」。
  void setLiteMode(bool v) {
    if (liteMode == v) return;
    liteMode = v;
    // 精简/轻便/卫星是并列模式：开精简就退出另外两个。
    if (v) {
      satelliteMode = false;
      lightMode = false;
    }
    applySavedTheme();
    persist();
    _notify();
  }

  /// 切换界面语言
  void setLocale(String lang) {
    locale = lang;
    // 界面语言变了，翻译的默认目标语言也要跟着变
    TranslateService.instance.setUiLocale(lang);
    persist();
    _notify();
  }

  // 界面缩放系数：1.0 = 标准；范围 0.85 ~ 1.3
  double uiScale = 1.0;

  /// 设置主页的布局：`list`（分组列表）/ `classic`（经典双列卡片）。
  ///
  /// 两种布局共用同一份入口数据，只是渲染方式不同；换布局不需要重启。
  String settingsLayout = 'list';

  void setSettingsLayout(String v) {
    final t = v == 'classic' ? 'classic' : 'list';
    if (settingsLayout == t) return;
    settingsLayout = t;
    persist();
    _notify();
  }

  /// 设置界面缩放
  void setUiScale(double v) {
    uiScale = v.clamp(0.85, 1.3);
    persist();
    _notify();
  }

  // 界面重建计数：缩放等全局变化后强制重建导航栈
  int reloadTick = 0;

  /// 重新加载整个界面（重建导航栈）
  void reloadUi() {
    reloadTick++;
    persist();
    _notify();
  }

  // 自定义主题色（十六进制字符串，如 '2563EB'；空 = 默认蓝）
  String themeColor = '';

  /// 切换深色模式
  void setDarkMode(bool v) {
    darkMode = v;
    applySavedTheme();
    persist();
    _notify();
  }

  /// 设置热力图档位（0 弱 / 1 中 / 2 强）—— 两套地图共用。
  void setHeatLevel(int v) {
    heatLevel = v.clamp(0, 2);
    persist();
    _notify();
  }

  /// 切换「始终显示地图标签」（见 [mapLabelsAlways]）。
  void setMapLabelsAlways(bool v) {
    mapLabelsAlways = v;
    persist();
    _notify();
  }

  /// 地图只显示最近 N 小时听到的台站；0 = 全部。
  void setMapRecentHours(int v) {
    final n = v < 0 ? 0 : (v > 72 ? 72 : v);
    if (mapRecentHours == n) return;
    mapRecentHours = n;
    persist();
    _notify();
  }

  void setMapFollowMode(int v) {
    final n = v.clamp(0, 2);
    if (n == mapFollowMode) return;
    mapFollowMode = n;
    persist();
  }

  /// 设置台站列表的排序方式（见 [stationSort]）。
  ///
  /// 非法值直接忽略：这颗入口只有四个选项，谁传进来的脏值都不该把列表排序弄成
  /// 「按呼号升序」以外的第三种行为，更不该写进偏好文件。
  void setStationSort(String v) {
    if (!stationSorts.contains(v) || v == stationSort) return;
    stationSort = v;
    persist();
    _notify();
  }

  /// 设置自定义主题色
  void setThemeColor(String hex) {
    final v = hex.trim().replaceAll('#', '').toUpperCase();
    themeColor = v;
    // 当前主题已经把主色固定下来时，同步改主题里的那一项 ——
    // 否则用户在「显示」里点颜色会毫无反应（被主题覆写盖住），像功能坏了。
    final tc = ThemeController.instance;
    final a = tc.active;
    if (a.overridesColor('primary') && !a.builtin) {
      a.colors['primary'] = v;
      tc.upsert(a);
    }
    applySavedTheme();
    persist();
    _notify();
  }

  /// 解析自定义主题色为 Color
  Color? get themeColorValue {
    final h = themeColor.trim().replaceAll('#', '');
    if (h.length != 6) return null;
    final v = int.tryParse(h, radix: 16);
    if (v == null) return null;
    return Color(0xFF000000 | v);
  }

  void applySavedTheme() {
    // 材质与布局要在 applyColors **之后**写：后者会重算整套调色板（并且自己也读
    // C.materialOn 来决定页面底色透不透），所以两者必须先落定，
    // 否则换主题那一下会用上一档材质算出一套错的 alpha。
    C.material = uiMaterialValue;
    C.layout = uiLayoutValue;
    C.liteMode = liteMode;
    C.lightMode = lightMode;
    ThemeController.instance.applyColors(
      isDark: darkMode,
      legacyPrimary: themeColorValue,
    );
  }

  /// 主题版本号：主题页改动后它 +1，App 据此重建 MaterialApp（不动导航栈）
  int get themeRevision => ThemeController.instance.revision;

  // 定位来源：false = 系统 GPS；true = 模拟位置（手动坐标）
  bool useSimLocation = false;

  void setUseSimLocation(bool v) {
    useSimLocation = v;
    if (v) {
      // 切到模拟位置：没有真实位移可判，传感器监听一并停掉（省电）
      unawaited(MotionService.instance.stop());
      // 切换到模拟：不再需要 GPS，但需要前台服务保活（见 startTracking）
      unawaited(startTracking());
      if (myLat == null || myLng == null) {
        // 无手动坐标时用默认演示坐标
        setMyPosition(39.9042, 116.4074);
      } else {
        myHasFix = true;
        _pendingSavedPos = false; // 沿用模拟坐标也就是「有坐标可上报」
        locStatus = '模拟位置';
        _syncFilterToPosition(); // 已有坐标：切模拟时同样同步过滤中心
      }
    } else {
      // 切换到 GPS：自动启动
      locStatus = '未定位';
      startTracking();
    }
    persist();
    _notify();
  }

  // 定位模式：'gps' = 纯 GPS；'gps_network' = GPS + 网络辅助；'network' = 纯网络
  String locationMode = 'gps_network';

  int gpsIntervalSec = 1;
  static const gpsSampleChoices = <int>[1, 2, 3, 5, 10, 30];

  /// 自适应采样：静止/低速时自动把 GPS 采样降到 5 / 15 秒，移动后回到
  /// [gpsIntervalSec]。默认开启 —— 大部分发热投诉都来自 1 秒采样的常驻 GPS。
  bool gpsAdaptive = true;

  void setGpsIntervalSec(int v) {
    if (!gpsSampleChoices.contains(v)) return;
    gpsIntervalSec = v;
    _gpsAdaptive.reset();
    // 服务在跑就立即生效；没在跑只记下来，下次 startService 带上。
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    persist();
    _notify();
  }

  void setGpsAdaptive(bool v) {
    if (gpsAdaptive == v) return;
    gpsAdaptive = v;
    _gpsAdaptive.reset();
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    persist();
    _notify();
  }

  /// 把自适应结果下发给原生（只在真的换档时才会调）。
  ///
  /// 跳过条件：省电模式（已经固定 30s）、纯网络模式（没有 GPS provider）、
  /// 外接 GPS/佳明在供位（手机侧采样本来就让位了）。
  void _adaptGpsSampling({
    required double lat,
    required double lng,
    required double speed,
    required double accuracy,
  }) {
    if (!gpsAdaptive || powerSave || locationMode == 'network') return;
    if (nmeaGpsSupplying || (garmin.on && garmin.fresh)) return;
    final ms = _gpsAdaptive.update(
      at: DateTime.now(),
      lat: lat,
      lng: lng,
      speedMps: speed.isFinite && speed >= 0 ? speed : null,
      accuracyM: accuracy > 0 ? accuracy : null,
      userSec: gpsIntervalSec,
    );
    if (ms != null) unawaited(loc.setSampling(ms));
  }

  static const int powerSaveGpsSec = 30;

  /// 省电模式。
  ///
  /// 只做两件事，但都是真省：
  ///   * GPS 采样拉长到 [powerSaveGpsSec] 秒（定位是整台应用最费电的一项）；
  ///   * 地图上移动台站的脉冲动画停下（那是唯一的**每帧**重绘来源，停下后
  ///     光栅化结果可以复用）。
  ///
  /// 都不动数据本身：台站照收、报文照发、轨迹照记，变的只是取点频率与画法。
  /// 低电量时外壳会提示一次「要不要开省电模式」，开关本身在这里。
  bool powerSave = false;

  /// 省电模式在界面上提示（用户要求：「省电模式可禁用提示」）。
  ///
  /// 开着省电模式时，三套外壳的顶栏会有一颗小胶囊写着它；把这颗关掉，
  /// 界面就回到干净的样子，省电本身照旧生效。
  bool powerSaveNotice = true;

  /// 电量低时问一句「要不要开省电模式」（默认问）。
  ///
  /// 用户 2026-11-13 的原话：「省电模式可禁用提示，如果电量低的时候不再
  /// 提示它是否要开启省电」—— 要的是这条**低电量弹句**能关掉。关掉之后
  /// 电量低就低着，不弹、不追问，省电开不开全由他自己在设置里说了算。
  bool lowBatteryAsk = true;

  void setLowBatteryAsk(bool v) {
    if (lowBatteryAsk == v) return;
    lowBatteryAsk = v;
    // 重新打开时把「已问过哪一档」清掉：否则从 20% 掉到 10% 才问，
    // 而用户刚打开这一项时已经在 10% 以下，就永远等不到下一次提醒。
    if (v) _lowBatteryWarned = -1;
    persist();
    _notify();
  }

  void setPowerSaveNotice(bool v) {
    if (powerSaveNotice == v) return;
    powerSaveNotice = v;
    persist();
    _notify();
  }

  /// 实际生效的 GPS 采样间隔（省电模式下不低于 [powerSaveGpsSec]）。
  int get effectiveGpsIntervalSec =>
      powerSave && gpsIntervalSec < powerSaveGpsSec
          ? powerSaveGpsSec
          : gpsIntervalSec;

  void setPowerSave(bool v) {
    if (powerSave == v) return;
    powerSave = v;
    _gpsAdaptive.reset();
    // 采样率立即生效（服务在跑就改请求频率；没在跑只记下来）
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    if (v) _lowBatteryWarned = -1; // 开了就不再提
    persist();
    _notify();
  }

  // ── 云同步（消息 / 云端备份 / 历史轨迹）──
  //
  // 一个呼号的三类本机数据存到 APRSNETCN SERVER 上，换设备或重装以后拉回来。
  // 服务器没有第二个地址：云端数据管理是那台服务器专属的，地址跟着「APRSNETCN」
  // 链路走（见 [syncBase]）。账号就是接入名单里那条（账号 + 口令），
  // 口令只用来换令牌，换完就不留。
  // 令牌与本机安装标识都不进备份：换台机器重新登录一次就行。
  static const syncModes = ['off', 'manual', 'auto'];

  /// 自动那一档隔多久跑一轮（分钟）。手机上太勤会一直亮着前台服务。
  static const syncAutoChoices = [5, 15, 60];
  int syncAutoMinutes = 5;

  /// 同步方式：`off` 关闭 / `manual` 手动 / `auto` 自动（每 5 分钟一轮）。
  String syncMode = 'off';
  String syncAccount = '';
  String syncPassword = '';

  /// 登录换来的长期令牌（90 天）与这台设备的安装标识。
  String syncToken = '';
  String syncDeviceId = '';
  String syncCall = '';

  /// 同步哪些东西。两个都关掉就只登录，不传也不收。
  bool syncMessagesOn = true;
  bool syncTracksOn = true;

  /// 三类数据各自上次成功的时间（毫秒）。
  int syncMsgAt = 0;
  int syncPullAt = 0;
  int syncTrackAt = 0;

  /// 云端的历史消息整份拉回来过没有。
  ///
  /// 服务器会把它自己看到的消息也存进这个呼号（手机没开机那段），所以第一次同步、
  /// 以及重装之后要先从最早一条拉一遍，之后只拉新的。
  bool syncMsgAllDone = false;

  /// 已经传上去的 `day → 点数`：哪天变了就传哪天，没变的不重复上传。
  String syncTrackSig = '{}';

  /// 上次从云端拉到的那一天的**服务端点数**，用来判断还要不要重拉。
  String syncServerSig = '{}';

  bool _syncBusy = false;
  DateTime _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool get syncBusy => _syncBusy;

  /// 同步接口的地址：跟着「APRSNETCN」链路的服务器地址走。
  ///
  /// 地址空着就是没配：返回空串，同步一律不发请求（`no-server`）。一个地址都
  /// 不预填，也不拿任何内置地址当兜底。
  /// 云端数据与那条链路由同一台机器管，界面上把生效地址写出来。
  String get syncBase => SyncApi.baseFor(acnServer, acnHttpPort);

  SyncApi get syncApi => SyncApi(base: syncBase, token: syncToken);

  bool get syncReady => syncMode != 'off' && syncToken.isNotEmpty;

  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) {
    if (syncToken.isEmpty && syncCall.isEmpty) return;
    if (SyncApi.baseFor(oldServer, oldPort ?? acnHttpPort) == syncBase) return;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _notify();
    persist();
  }

  void setSyncMode(String v) {
    if (!syncModes.contains(v)) return;
    syncMode = v;
    persist();
    _notify();
  }

  void setSyncAutoMinutes(int v) {
    if (!syncAutoChoices.contains(v)) return;
    syncAutoMinutes = v;
    _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);
    persist();
    _notify();
  }

  void setSyncMessagesOn(bool v) {
    if (syncMessagesOn == v) return;
    syncMessagesOn = v;
    persist();
    _notify();
  }

  void setSyncTracksOn(bool v) {
    if (syncTracksOn == v) return;
    syncTracksOn = v;
    persist();
    _notify();
  }

  void setSyncAccount(String v) {
    syncAccount = v.trim();
    persist();
  }

  void setSyncPassword(String v) {
    syncPassword = v;
    persist();
  }

  /// 登录换令牌。返回空串就是成功，否则是原因码（界面按它选文案）。
  Future<String> syncLogin() async {
    if (!cloudSyncOn) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (syncAccount.isEmpty || syncPassword.isEmpty) return 'missing-account';
    if (!await isHttpAvailable()) return 'no-http';
    final device =
        syncDeviceId.isNotEmpty ? syncDeviceId : await Blacklist.deviceId();
    syncDeviceId = device;
    try {
      final result = await SyncApi(base: syncBase).login(
        account: syncAccount.toLowerCase(),
        password: syncPassword,
        device: device,
        ver: appVersion,
        platform: _platformName(),
      );
      syncToken = result.token;
      syncCall = result.call;
      // 口令只用来换令牌，换完就不再留着
      syncPassword = '';
      persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<void> syncLogout() async {
    if (syncToken.isNotEmpty) {
      try {
        await syncApi.logout();
      } catch (_) {}
    }
    syncToken = '';
    syncCall = '';
    // 下一个人登上来时要从最早一条重新拉：云端那份与这台机器无关
    syncMsgAt = 0;
    syncPullAt = 0;
    syncMsgAllDone = false;
    persist();
    _notify();
  }

  /// 云端现状（设备、消息条数、轨迹天数、备份列表）。
  Future<Map<String, dynamic>> syncState() async {
    if (!cloudSyncOn) throw const SyncException('disabled');
    if (syncToken.isEmpty) throw const SyncException('need-login');
    return syncApi.state();
  }

  /// 把本地消息推到云端。[all] = 整批重传（第一次登录时用）。
  Future<String> syncPushMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final since = all ? 0 : syncMsgAt;
    final pending = <Map<String, dynamic>>[];
    for (final m in messages) {
      if (m.system) continue;
      if (!all && m.time.millisecondsSinceEpoch <= since) continue;
      pending.add(syncMessagePayload(m));
    }
    if (pending.isEmpty) return '';
    pending.sort((a, b) => (a['ts'] as int).compareTo(b['ts'] as int));
    try {
      final api = syncApi;
      for (var i = 0; i < pending.length; i += 400) {
        final end = math.min(i + 400, pending.length);
        final batch = pending.sublist(i, end);
        await api.pushMessages(batch);
        syncMsgAt = batch.last['ts'] as int;
        persist();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  /// 把云端比本地多的消息拉回来。同一条（同一个 mid）不重复，已确认状态只往上推。
  ///
  /// [all] 是从最早一条开始拉：服务器自己也存了一份它看到的消息，手机没开机那段
  /// 就在里面，所以第一次同步先整份拉一遍。
  Future<String> syncPullMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    try {
      final rows = await syncApi.pullMessages(all ? 0 : syncPullAt);
      if (rows.isEmpty) {
        if (all && !syncMsgAllDone) {
          syncMsgAllDone = true;
          persist();
        }
        return '';
      }
      final seen = {for (final m in messages) syncMessageId(m)};
      var newest = syncPullAt;
      var touched = false;
      for (final row in rows) {
        final stamp = (row['ts'] as num?)?.toInt() ?? 0;
        if (stamp > newest) newest = stamp;
        final mid = (row['mid'] as String?) ?? '';
        if (mid.isEmpty) continue;
        if (seen.contains(mid)) {
          final at = messages.indexWhere((m) => syncMessageId(m) == mid);
          if (at >= 0 && row['acked'] == true && !messages[at].acked) {
            messages[at].acked = true;
            touched = true;
          }
          continue;
        }
        seen.add(mid);
        final sent = (row['dir'] as String?) == 'out';
        final peer = (row['peer'] as String?) ?? '';
        messages.add(AprsMsg(
          sent ? myBaseCall : peer,
          sent ? peer : myFullCall,
          (row['text'] as String?) ?? '',
          DateTime.fromMillisecondsSinceEpoch(stamp),
          sent: sent,
          acked: row['acked'] == true,
          groupId: ((row['grp'] as String?) ?? '').isEmpty
              ? null
              : row['grp'] as String,
        ));
        touched = true;
      }
      syncPullAt = newest;
      if (all) syncMsgAllDone = true;
      persist();
      if (touched) {
        // 本地按「新的在前」排，插入的是旧的可能落在中间，排一次最省事
        messages.sort((a, b) => b.time.compareTo(a.time));
        if (messages.length > 500) {
          messages.removeRange(500, messages.length);
        }
        await _saveMessagesNow();
        _notify();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  /// 把本地轨迹推上去：云端缺哪天补哪天，今天每轮都传。
  ///
  /// 判断「要不要传」不能只看本机的同步记号：记号只是这台机器「上次传过」的
  /// 记忆，而云端可能被另一台设备清空过，这台也可能刚从一份带记号的备份恢复
  /// 过来。只信记号的结果就是「本机 27 天，云端只有今天这一天」。所以先问一句
  /// 云端有哪些天、各多少点，缺的、少的都补上去。
  Future<String> syncPushTracks({bool all = false}) async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    final days = await store.loadAll();
    if (days.isEmpty) return '';
    final sig = _jsonMap(syncTrackSig);
    final today = TrackLogStore.dayKey(DateTime.now());
    final api = syncApi;
    try {
      final remote = <String, int>{};
      for (final row in await api.trackDays()) {
        final day = (row['day'] as String?) ?? '';
        if (day.isNotEmpty) {
          remote[day] = (row['points'] as num?)?.toInt() ?? 0;
        }
      }
      for (final day in days) {
        final count = day.points.length;
        if (count == 0) continue;
        if (!all &&
            day.day != today &&
            sig[day.day] == count &&
            (remote[day.day] ?? 0) >= count) {
          continue;
        }
        await api.pushTrack(
          day.day,
          [for (final point in day.points) point.toJson()],
        );
        sig[day.day] = count;
      }
      syncTrackSig = jsonEncode(sig);
      syncTrackAt = DateTime.now().millisecondsSinceEpoch;
      persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  /// 拉云端比本地多的天（多设备已经在服务端合成一条）。
  Future<String> syncPullTracks() async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    try {
      final remote = await syncApi.trackDays();
      final sig = _jsonMap(syncServerSig);
      // 本机有哪些天（只看档名）。同步记号会说「这天拉过了」，但它随备份搬家，
      // 换台机器后云端的轨迹就再也下不来 —— 记号必须和本地这一天的文件对上，
      // 才准许跳过。缺了这一天就照常拉，云端有多少天就补多少天。
      final mine = await store.dayKeys();
      final api = syncApi;
      for (final row in remote) {
        final day = (row['day'] as String?) ?? '';
        if (day.isEmpty) continue;
        final count = (row['points'] as num?)?.toInt() ?? 0;
        if (count == 0) continue;
        if (sig[day] == count && mine.contains(day)) continue; // 拉过且还在
        final local = await store.loadDay(day);
        if ((local?.points.length ?? 0) >= count) {
          sig[day] = count;
          continue;
        }
        final points = await api.pullTrack(day);
        if (points.isEmpty) continue;
        await store.mergeDayPoints(day, points);
        sig[day] = count;
      }
      syncServerSig = jsonEncode(sig);
      persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  /// 手动跑一轮（三类一起）。返回第一个出错的原因码，全对就是空串。
  Future<String> syncNow() async {
    if (!cloudSyncOn) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (_syncBusy) return 'busy';
    _syncBusy = true;
    _notify();
    try {
      final steps = <Future<String> Function()>[
        syncPushMessages,
        () => syncPullMessages(all: !syncMsgAllDone),
        syncPushTracks,
        syncPullTracks,
      ];
      for (final step in steps) {
        final code = await step();
        if (code.isNotEmpty) return code;
      }
      return '';
    } finally {
      _syncBusy = false;
      _notify();
    }
  }

  /// 自动档：按 [syncAutoMinutes] 跑一轮，安静地跑，失败不弹东西。
  void _syncAutoTick() {
    if (!cloudSyncOn) return;          // 模块关掉就不碰网络
    if (syncMode != 'auto' || syncToken.isEmpty || _syncBusy) return;
    final now = DateTime.now();
    if (now.isBefore(_syncNextAt)) return;
    _syncNextAt = now.add(Duration(minutes: syncAutoMinutes));
    unawaited(syncNow());
  }

  /// 备份上传 / 下载 / 清空云端：界面直接调这三条。
  Future<String> syncUploadBackup(String text, String label) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final id = await syncApi.pushBackup(text, label);
      return id.isEmpty ? 'bad-response' : '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncDownloadBackup(String id) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final doc = await syncApi.pullBackup(id);
      return jsonEncode(doc);
    } on SyncException catch (error) {
      return 'error:${error.code}';
    } catch (_) {
      return 'error:network';
    }
  }

  Future<String> syncClearCloud() async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      await syncApi.clearAll();
      syncMsgAt = 0;
      syncPullAt = 0;
      syncMsgAllDone = false;
      syncTrackSig = '{}';
      syncServerSig = '{}';
      persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Map<String, int> _jsonMap(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is Map) {
        return {
          for (final entry in data.entries)
            if (entry.value is num)
              '${entry.key}': (entry.value as num).toInt(),
        };
      }
    } catch (_) {}
    return <String, int>{};
  }

  String _platformName() {
    // 用查表而不是 switch：switch 在枚举上要求穷举，将来 Flutter 加一个平台
    // 就会变成编译错，而这个名字只是给服务器记一笔用的。
    const names = <TargetPlatform, String>{
      TargetPlatform.android: 'android',
      TargetPlatform.iOS: 'ios',
      TargetPlatform.windows: 'windows',
      TargetPlatform.macOS: 'macos',
      TargetPlatform.linux: 'linux',
      TargetPlatform.fuchsia: 'fuchsia',
    };
    return names[defaultTargetPlatform] ?? 'other';
  }

  void setLocationMode(String v) {
    if (v != 'gps' && v != 'gps_network' && v != 'network') return;
    locationMode = v;
    loc.setMode(v); // 运行中立即生效
    persist();
    _notify();
  }

  // 地图类型：gaode / carto / osm
  String mapType = 'gaode';

  void setMapType(String t) {
    mapType = t;
    persist();
    _notify();
  }

  // ─── 离线地图 ───
  /// 浏览地图时把瓦片写入本机磁盘缓存（默认开；关掉则完全不落盘）
  bool tileCacheOn = true;

  void setTileCacheOn(bool v) {
    tileCacheOn = v;
    persist();
    _notify();
  }

  /// 仅离线模式：只用已缓存/已下载的瓦片，一个网络请求都不发（野外省流量）
  bool offlineOnly = false;

  void setOfflineOnly(bool v) {
    offlineOnly = v;
    persist();
    _notify();
  }

  // 更新渠道：**清单由官网下发**（见 lib/update_channels.dart）
  //
  // 这里只存「用户选了哪一条」这个 id。有哪些渠道、地址、默认哪个、什么顺序
  // 都来自官网那份 JSON（`docs/assets/update_channels.json`），拉不到就用内置
  // 的那份 [kFallbackChannels]（与旧硬编码逐字一致）。
  //
  // 用户选过的 id 不在新清单里（那条被下线了）时，自动回落到官网指定的默认。
  String updateChannel = kFallbackChannelId;

  /// 官网那份渠道清单的原始文本（缓存）与拉取时间。
  ///
  /// 不进备份：它是官网配置的本地副本，换机后重新拉就是了。
  String updateChannelsJson = '';
  int updateChannelsAt = 0;

  /// 多久重新拉一次官网的渠道清单。
  static const int updateChannelsTtlMs = 6 * 60 * 60 * 1000;

  UpdateChannelConfig? _channelCfg;

  UpdateChannelConfig get updateChannels =>
      _channelCfg ??= UpdateChannelConfig.parse(updateChannelsJson);

  /// 实际生效的渠道 id：用户选的还在清单里就用它，否则用官网的默认。
  String get updateChannelId {
    final cfg = updateChannels;
    return cfg.byId(updateChannel) != null ? updateChannel : cfg.resolvedDefault;
  }

  UpdateChannel? get updateChannelNow => updateChannels.byId(updateChannelId);

  /// 当前渠道的 API 根地址。
  String get updateChannelBase =>
      updateChannelNow?.base ?? kFallbackChannels.first.base;

  /// 当前渠道的显示名（提示与无障碍标签用）。
  String get updateChannelName => updateChannelNow?.name ?? updateChannelId;

  /// 拉一次官网的渠道清单。
  ///
  /// 失败什么都不做：缓存与内置清单各挡一层，更新这条路不该因为拉配置而断。
  Future<void> refreshUpdateChannels({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && updateChannelsAt > 0 &&
        now - updateChannelsAt < updateChannelsTtlMs) {
      return;
    }
    final text = await fetchUpdateChannelsJson(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (text == null || text.trim().isEmpty) return;
    // 只收「解析得出清单」的那份：官网写崩了不该把用户手里的好清单盖掉。
    if (UpdateChannelConfig.parse(text).channels.isEmpty) return;
    updateChannelsAt = now;
    if (updateChannelsJson == text) {
      persist();
      return;
    }
    updateChannelsJson = text;
    _channelCfg = null;
    persist();
    _notify();
  }

  void setUpdateChannel(String c) {
    updateChannel = c;
    persist();
    _notify();
  }

  // ─── 强提醒：打开应用时整页弹一张（内容由官网下发）──
  //
  // 与限制名单 / 最低版本同一套自律：**拉不到就什么都不弹**（没联网、
  // 文件坏了、一条都不合格）。整页拦人是重型手段，不能因为一次网络抖动把
  // 所有人挡在门外。
  String strongNoticeJson = '';
  int strongNoticeAt = 0;

  /// 已经弹过的 id（逗号分隔，只留最近 20 条）。
  String strongNoticeSeen = '';
  bool _strongNoticeFetched = false;

  static const int strongNoticeTtlMs = 10 * 60 * 1000;

  Set<String> get strongNoticeSeenIds => strongNoticeSeen.isEmpty
      ? const <String>{}
      : strongNoticeSeen.split(',').where((e) => e.isNotEmpty).toSet();

  /// 本次运行已经弹过的 id。**不落盘**：它的意思是「这一次打开已经
  /// 给过了」，进程一重启就清空 —— 否则 `every: true` 的那条会在每一次
  /// 重建时又跳出来（关掉→重建→又弹，用户永远进不了主界面）。
  final Set<String> _strongNoticeShownNow = <String>{};

  /// 这一次该弹哪一条（null = 不弹）。
  StrongNotice? get strongNoticeNow {
    final n = StrongNotice.pick(strongNoticeJson, locale, strongNoticeSeenIds);
    if (n == null) return null;
    // 本次已弹过：`every` 的意思是「每次打开弹一次」，
    // 不是「每一次重建都弹」。
    if (_strongNoticeShownNow.contains(n.key)) return null;
    return n;
  }

  /// 用户关掉了这一条：记下来，默认同一条不再弹（`every` 除外）。
  void dismissStrongNotice(StrongNotice n) {
    if (n.id.isEmpty) return;
    _strongNoticeShownNow.add(n.key);
    final ids = strongNoticeSeenIds.toList();
    if (!ids.contains(n.key)) {
      ids.add(n.key);
      while (ids.length > 20) {
        ids.removeAt(0);
      }
      strongNoticeSeen = ids.join(',');
      persist();
    }
    _notify();
  }

  /// 拉一次官网那份强提醒文件。
  ///
  /// 拉不到就什么都不做（沿用缓存里那份）；拉到了但一条都不合格就不覆盖
  /// 上次那份好的—— 官网写崩了不该把用户手里那份好的盖掉。
  Future<void> refreshStrongNotice({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force &&
        _strongNoticeFetched &&
        strongNoticeAt > 0 &&
        now - strongNoticeAt < strongNoticeTtlMs) {
      return;
    }
    final text = await fetchStrongNoticeJson(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (text == null || text.trim().isEmpty) return;
    strongNoticeAt = now;
    _strongNoticeFetched = true;
    // 日志里留一笔：弹不出来时能自己看出是「没拉到」还是「拉到了但过期 / 已弹」。
    _log(LogLevel.info, '强提醒',
        '拉到一份，本次可用 ${StrongNotice.parseAll(text, locale).where((e) => e.worthShowing(strongNoticeSeenIds)).length} 条');
    if (strongNoticeJson == text) {
      persist();
      return;
    }
    // 一条可用都解不出来：只更新时间戳，不动正文
    if (StrongNotice.parseAll(text, locale).isEmpty) return;
    strongNoticeJson = text;
    persist();
    _notify();
  }

  // ─── 更新安装包：放在哪、装完问不问 ───
  //
  // 下载好的包会复制一份到系统「下载」目录（用户自己翻得到），装上新版以后
  // 再问一次「要不要删掉这个包」。三处状态：
  //   * [updatePkgJson]：**这一个**包的记录（版本 / 文件名 / 下载时落盘的路径 / 大小），
  //     换机恢复没有意义（文件名与路径都是本机的），不进备份；
  //   * [updatePkgAction]：用户选过的做法（问 / 删 / 留）；
  //   * [updatePkgAsked]：同一个版本只问一次。
  static const updatePkgActions = ['ask', 'delete', 'keep'];

  String updatePkgAction = 'ask';
  String updatePkgJson = '';
  String updatePkgAsked = '';

  /// 已经欢迎过哪个版本的安装包（欢迎卡与「要不要留」分两步问，
  /// 各自只问一次：留着安装包的人不应该每次启动都被欢迎一遍）。
  String updatePkgWelcomeSeen = '';

  Map<String, dynamic> get updatePkg {
    if (updatePkgJson.isEmpty) return const {};
    try {
      final j = jsonDecode(updatePkgJson);
      if (j is Map) return j.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {}
    return const {};
  }

  String get updatePkgTag => (updatePkg['tag'] ?? '').toString();
  String get updatePkgName => (updatePkg['name'] ?? '').toString();
  String get updatePkgPath => (updatePkg['path'] ?? '').toString();
  int get updatePkgSize => ((updatePkg['size'] as num?) ?? 0).toInt();

  /// 这一版改了什么（下载时从 release 正文里挑出的几行，装完的欢迎卡要用）。
  List<String> get updatePkgNotes {
    final raw = updatePkg['notes'];
    if (raw is List) {
      return [for (final e in raw) e.toString()];
    }
    return const [];
  }

  /// 记下一个刚下载好、并且已经复制进「下载」的安装包。
  ///
  /// [name] 是用户在文件管理器里看到的文件名，[path] 是下载时落在应用自己
  /// 目录里的那一份（桌面端两者是同一个文件）。
  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  }) {
    updatePkgJson = jsonEncode({
      'tag': tag,
      'name': name,
      'path': path,
      'size': size,
      if (notes.isNotEmpty) 'notes': notes,
    });
    persist();
    _notify();
  }

  /// 这一个包已经处理完了（删了 / 用户明确留着并且问过了）。
  void forgetUpdatePackage() {
    if (updatePkgJson.isEmpty) return;
    updatePkgJson = '';
    persist();
    _notify();
  }

  /// 记住「这个版本已经欢迎过了」。
  void markUpdatePkgWelcomeSeen(String tag) {
    if (tag.isEmpty || updatePkgWelcomeSeen == tag) return;
    updatePkgWelcomeSeen = tag;
    persist();
  }

  /// 记住「这个版本已经问过删不删」。
  void markUpdatePkgAsked(String tag) {
    if (tag.isEmpty || updatePkgAsked == tag) return;
    updatePkgAsked = tag;
    persist();
    _notify();
  }

  void setUpdatePkgAction(String v) {
    if (!updatePkgActions.contains(v) || updatePkgAction == v) return;
    updatePkgAction = v;
    persist();
    _notify();
  }

  // ─── 公告横幅：关闭的是哪一条（issue #21-5）───
  //
  // 用户要的是：**公告更新了，横幅要重新出现**。
  //
  // 光有一个开关做不到这件事：关掉 = `noticeBanner = false`，而“又发生了一条新公告”
  // 与“用户就是不想看”是两件事（一个开关管两件事，就一定会顺此失彼）。
  // 所以再加一个轻量的“已关闭的是哪一条”：存公告正文的指纹；指纹不同 = 来了新的，
  // 就**自动把开关重新打开一次**（用户会再看到一次横幅，而不是永远错过）。
  //
  // 指纹不看时间戳：时间戳只说明“什么时候拉的”，正文才是内容本身
  // （同一条公告重拉一次不应又把横幅弹出来）。
  String noticeIdentity = '';

  String _noticeDismissedIdentity = '';

  void setNoticeBanner(bool v) {
    noticeBanner = v;
    if (!v) _noticeDismissedIdentity = noticeIdentity;
    persist();
    _notify();
  }

  /// 公告拉到（或缓存命中）时调。只存指纹；上次关掉的不是这一条 → 把开关短开。
  void onNoticeLoaded(String body) {
    if (body.trim().isEmpty) return;
    noticeIdentity = _noticeIdentityOf(body);
    if (noticeIdentity == _noticeDismissedIdentity) return;
    if (!noticeBanner) {
      noticeBanner = true;
      _log(LogLevel.info, '公告', '公告已更新，横幅重新显示');
    }
    persist();
    _notify();
  }

  /// 公告正文 → 指纹（FNV-1a，32 位）。只用来比“是不是同一条”，不是密码学哈希。
  static String _noticeIdentityOf(String body) {
    var h = 0x811c9dc5;
    final t = body.trim();
    for (final b in utf8.encode(t)) {
      h = ((h ^ b) * 0x01000193) & 0xffffffff;
    }
    return '${t.length}-${h.toRadixString(16)}';
  }

  // ─── ADIF 导出选项 ───
  // 记忆用户上次的选择，避免每次导出台都要重设。
  // 空串（而非 null）表示「不写」—— SharedPreferences 没有 null 语义。
  /// MODE 值；空串 = 不写
  String adifMode = 'PKT';
  bool adifSubMode = true;
  /// BAND 值；空串 = 不写
  String adifBand = '';
  /// FREQ 值（MHz，已规范化）；空串 = 不写
  String adifFreq = '';
  bool adifStripSsid = false;

  /// 组装为编码器使用的选项
  AdifOptions get adifOptions => AdifOptions(
    mode: adifMode.isEmpty ? null : adifMode,
    subModeAprs: adifSubMode,
    band: adifBand.isEmpty ? null : adifBand,
    freq: adifFreq.isEmpty ? null : adifFreq,
    stripSsid: adifStripSsid,
  );

  void setAdifOptions(AdifOptions o) {
    adifMode = o.mode ?? '';
    adifSubMode = o.subModeAprs;
    adifBand = o.band ?? '';
    adifFreq = o.freq ?? '';
    adifStripSsid = o.stripSsid;
    persist();
    _notify();
  }

  // 接收范围过滤（APRS-IS filter: r/lat/lng/radius_km）
  double filterLat = 39.9042;
  double filterLng = 116.4074;
  int filterRadius = 300; // km

  /// 热力图档位（0 弱 / 1 中 / 2 强）：决定热力光斑的大小与浓度。
  /// 栅格地图与矢量地图共用同一个值（设置 → 显示 → 地图）。
  int heatLevel = 1;

  /// 地图标签：**无论台站多密 / 缩得多小**都绘制呼号标签（设置 → 显示）。
  ///
  /// 默认关，保持原有取舍：标签排版是每个标记最贵的一步，台站密时也最容易
  /// 糊成一片，所以原逻辑只在 `台站数 <= 60 || 缩放 >= 13` 时才画。
  /// 打开后忽略该阈值、**始终**绘制 —— 栅格与矢量两套地图共用。
  bool mapLabelsAlways = false;

  /// 地图上只显示最近 N 小时听到的台站；0 = 全部。
  /// 桌面/弱机上台站上万时，旧台站会把首帧和拖动拖死。
  int mapRecentHours = 6;

  int mapFollowMode = 0;

  /// 台站列表的排序方式（台站面板统计行右端那颗排序入口）。
  ///
  /// 取值 [stationSorts] 之一，认不出的值（改坏 / 将来改名字）一律回到 `call`。
  /// 用户要求「排序要能记忆」—— 每次进面板都要重选一遍很烦，所以落盘、也进备份。
  String stationSort = 'call';

  /// [stationSort] 的合法取值（同时也是排序入口的菜单顺序）。
  static const List<String> stationSorts = [
    'call',
    'recent',
    'distance',
    'status',
  ];

  /// 当前呼号去掉 SSID（`BG7LZQ-7` → `BG7LZQ`）。
  String get myBaseCall => _baseCall(myCall);

  int maxStations = 100000; // 台站上限（默认无限制，可下调）

  /// 数据包列表上限（历史记录条数）。原先硬编码 200，偏少。
  int maxPackets = 2000;

  /// 单个台站的轨迹点数上限。原先硬编码 60，导致运动轨迹显示很不完整。
  int maxTrackPts = 300;

  /// 台站保留天数（数据维护）。超过该天数没有再听到的台站会被自动清理，
  /// 避免历史台站无限堆积；0 = 关闭自动清理（只保留手动入口）。
  ///
  /// 与 [maxStations]（条数上限）互补：条数上限管「最多留几个」，
  /// 这个管「最久留多久」——两者都只在各自触发时才裁剪。收藏 / 手动
  /// 添加 / 自己的台站**永不被自动清理**（见 [pruneOldStations]）。
  int stationRetentionDays = 0;
  bool filterFollow = true; // 过滤中心跟随我的位置

  /// 未连接时的待发送队列（重连成功后补发）
  final List<String> _pendingTx = [];

  // 连接保活
  DateTime _lastTx = DateTime.now();
  Timer? _keepaliveTimer;
  Timer? _reconnectTimer;
  Timer? _k10ReconnectTimer;
  Timer? _k10ReconnectWindow;
  bool _userDisconnected = false;

  /// 用户（或智能体）是否主动断开过 —— 为 true 时自动重连不会把链路拉起来。
  bool get userDisconnected => _userDisconnected;

  /// 最近一帧**自定义状态报文**是否没能写进链路（socket 抖动 / 半开）。
  ///
  /// 状态报文是「内置 CONNECT + 自定义状态」一对：第二帧被吞掉时，aprs.fi 上的
  /// 「台站状态」会永远停在 CONNECT 上，而保活每轮都先发 CONNECT —— 等于每 15s
  /// 把错误的文本又续一次（射频模式更没有任何周期保活）。所以这里记住「上次自定义
  /// 帧丢了」，由 [_keepaliveTimer] 无视发报门槛立刻补发，直到写成功为止。
  bool _customStatusLost = false;

  /// 最近一次把位置喂给盒子的时刻（喂位置按 30 秒节流：盒子侧 60 秒内算新鲜）
  DateTime? _lastBoxFeed;

  DateTime? _lastBoxPushApp;
  DateTime? _lastBoxPushNear;

  // 开发者模式：开启后显示模拟台站/模拟数据
  bool devMode = false;
  final Set<String> _demoCalls = {};

  // 实验室：允许手机横屏显示
  bool labLandscape = false;

  /// 传感器辅助定位：用加速度计判断是否真的在移动、用指南针补正低速航向。
  /// 仅 Android 生效（见 lib/motion.dart），其它平台上开关无效、不影响使用。
  bool sensorAssist = true;

  void setLabLandscape(bool v) {
    labLandscape = v;
    persist();
    _applyOrientation();
    _notify();
  }

  /// 要不要监听「在不在动 / 航向」这一类传感器。
  ///
  /// ⚠ 与「要不要步数」**不是**一件事：计步器与加速度计同属一个原生监听器，
  /// 而它无论用户怎么设都必须注册（否则关掉传感器辅助的人连步数都没了 ——
  /// issue #23 的现场）。这个 getter 只决定加速度计/旋转矢量/磁力计要不要开；
  /// 顺带把碰撞检测也算进来（它也要加速度计，见 [crashDetectEnabled]）。
  bool get _needMotion => sensorAssist || crashDetectEnabled;

  /// 传感器辅助开关：打开时若正在定位就立刻启动传感器监听，
  /// 关闭时**只关掉运动那一部分**（计步器继续跑，见 [_needMotion]）。
  void setSensorAssist(bool v) {
    if (sensorAssist == v) return;
    sensorAssist = v;
    if (loc.running) {
      unawaited(MotionService.instance.start(motion: _needMotion));
    }
    persist();
    _notify();
  }

  Future<void> _applyOrientation() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations(
        labLandscape
            ? [
                DeviceOrientation.portraitUp,
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : [DeviceOrientation.portraitUp],
      );
    } catch (_) {}
  }

  /// 临时解锁横屏（群组跟踪等全屏场景用）；退出时调用 [_restoreOrientation]
  Future<void> unlockLandscape() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (_) {}
  }

  /// 按用户设置恢复屏幕方向（横屏偏好关闭时回到竖屏锁定）
  Future<void> restoreOrientation() => _applyOrientation();

  // 首次引导（OOBE）是否已完成
  bool oobeDone = false;

  void completeOobe() {
    oobeDone = true;
    persist();
    _notify();
    // OOBE 完成：此时再引导请求定位权限并启动定位（避免向导中途弹权限）
    unawaited(_requestLocationAfterOobe());
  }

  /// 重新运行首次引导（OOBE）：标记未完成，App 层会切换到向导
  void restartOobe() {
    oobeDone = false;
    persist();
    _notify();
  }

  /// 恢复出厂设置：清空**全部**本地数据与设置，并重新跑一次首次引导（OOBE）。
  ///
  /// 与 [clearAllData] 的区别：那个只清「内容」（台站/消息/日志/轨迹），
  /// 保留呼号、服务器、信标等一切设置；本方法连**呼号与全部设置**一起清掉，
  /// 相当于「重装」——适合把设备交给别人、或配置被改乱想从头来一遍。
  ///
  /// 实现上**不逐个 reset 字段再由 setter 落盘**（那既漏又慢），而是：
  ///   ① 断开所有链路、停定位；
  ///   ② 把内存里的设置/内容全部复位成字段默认值；
  ///   ③ 复位各单例的内存态（主题/成就/翻译/已读荣誉）；
  ///   ④ 磁盘 `p.clear()` 一把清干净，再把「出厂默认」的最小集合写回。
  ///
  /// ④ 的顺序很关键：先 clear 再让 [ThemeController.saveTo] 写回主题包，
  /// 否则 clear 会把刚写进去的默认主题也抹掉。清完不调用 [persist]——
  /// 那会把内存里的默认值整包写回去，等于白清（虽然值相同，但没必要）。
  ///
  /// 完成后 [oobeDone] 置回 false，App 层（见 app.dart）会切回向导页；
  /// [reloadTick] 自增让 MaterialApp 换 key、丢掉整个旧导航栈。
  Future<void> factoryReset() async {
    // ① 先压住自动重连：断链会触发 onDisconnected → 立刻排重连，
    //    若不在最前面置位，清完设置后会马上又拿旧参数去连。
    //    （顺带作废「开始上报」确认 —— 恢复出厂后必须重新确认。）
    _plannedLinkChange(disconnecting: true);
    try {
      aprs.disconnect();
    } catch (_) {}
    try {
      acnLink.disconnect();
    } catch (_) {}
    try {
      await tnc.disconnect(manual: false);
    } catch (_) {}
    try {
      await audio.disconnect(manual: false);
    } catch (_) {}
    try {
      await pkwdwpl.disconnect(manual: false);
    } catch (_) {}
    try {
      await k10.disconnect(manual: false);
    } catch (_) {}
    try {
      await k10.resetHistory();
    } catch (_) {}
    try {
      await nmeaGps.disconnect(manual: false);
    } catch (_) {}
    try {
      await box.disconnect(manual: false);
    } catch (_) {}
    try {
      loc.stop();
    } catch (_) {}
    try {
      await bleHr.disconnect();
    } catch (_) {}
    try {
      garmin.stop();
    } catch (_) {}
    garminOn = false;

    // ② 设置项复位（与字段声明处的默认值保持一致）
    myCall = 'BV2AAA';
    mySsid = '';
    mySymbol = '>';
    myComment = '';
    aprsStatusText = '';
    beaconEnabled = true;
    beaconAutoAsked = false;
    beaconArmed = false; // 恢复出厂：上报确认一并作废（与字段默认值一致）
    dataNoticeAccepted = false;
    // 单独同意也一样：磁盘上会被下面的 p.clear() 抹掉，内存里必须同时清，
    // 否则「恢复出厂 → 首次引导」这段还带着上一次安装的同意。
    consent.reset();
    pendingConsent = {};
    _consentThen = null;
    pendingDataNotice = false;
    agentNoticeAccepted = false;
    pendingAgentNotice = false;
    pendingAgentAuth = false;
    agentAuthChecking = false;
    agentAllowed = false;
    agentAllow = null;
    beaconInterval = 60;
    beaconNetInterval = 300;
    smartBeaconEnabled = false;
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    beaconIncludeSpeed = true;
    beaconIncludeCourse = true;
    beaconIncludeBattery = true;
    beaconPowerW = null;
    beaconAntennaHeightFt = null;
    beaconGainDb = null;
    beaconAltOverrideM = null;
    beaconIncludeHr = true;
    beaconBarDetailed = true;
    trackLogOn = false;
    closeToTray = true;
    networkSymbol = '';
    extGpsStandby = true;
    hrAlarmEnabled = true;
    hrAlarmHigh = 150;
    hrAlarmLow = 40;
    crashDetectEnabled = true;
    crashSensitivity = 'standard';
    emergencyTel = '120';
    beaconIncludeSteps = false;
    beaconIncludeSats = false;
    beaconIncludeDeskLoad = false;
    acceptOtherSsidMsgs = true;
    msgResend = true;
    msgResendGapSec = 30;
    msgResendTimes = 2;
    _msgResend.clear();
    _msgResendStopped.clear();
    installMarkSent = false;
    subsNotify = true;
    beaconAmbiguity = 0;
    notifStyle = 'plain';
    notifLiveText = 'default';
    _stepsBaseline = -1;
    _stepsDayKey = '';
    _stepsCarry = 0;
    stepsToday = 0;
    beaconIncludeTripMileage = false;
    beaconIncludeTotalMileage = false;
    totalMileageKm = 0;
    beaconForceCoarse = false;
    autoStartMode = 0;
    bleHrId = '';
    bleHrName = '';
    bleHr.deviceId = '';
    bleHr.deviceName = '';
    garminUrl = '';
    coordDatum = 'wgs84';
    coordFormat = 'dec';
    mapCenterCoord = false;
    darkMode = false;
    weatherEnabled = true;
    noticeBanner = true;
    locale = '';
    themeColor = '';
    uiScale = 1.0;
    settingsLayout = 'list';
    uiMaterial = '';
    uiLayout = '';
    liteMode = false;
    lightMode = false;
    featuresOff.clear();
    mapType = 'gaode';
    tileCacheOn = true;
    offlineOnly = false;
    updateChannel = kFallbackChannelId;
    updateChannelsJson = '';
    updateChannelsAt = 0;
    _channelCfg = null;
    updatePkgAction = 'ask';
    updatePkgJson = '';
    updatePkgAsked = '';
    updatePkgWelcomeSeen = '';
    strongNoticeJson = '';
    strongNoticeAt = 0;
    strongNoticeSeen = '';
    adifMode = 'PKT';
    adifSubMode = true;
    adifBand = '';
    adifFreq = '';
    adifStripSsid = false;
    locationMode = 'gps_network';
    loc.mode = locationMode;
    gpsIntervalSec = 1;
    gpsAdaptive = true;
    autoPerfMode = true;
    clockMode = const ClockModeConfig();
    k10AutoFollow = false;
    k10AutoIntervalSec = 300;
    k10Mode = 'radio';
    k10AutoFeed = true;
    powerSave = false;
    powerSaveNotice = true;
    lowBatteryAsk = true;
    // 云同步是这台设备自己的登录，出厂复位就断开；云端数据不跟着删
    syncMode = 'off';
    syncAccount = '';
    syncPassword = '';
    syncAutoMinutes = 5;
    syncMessagesOn = true;
    syncTracksOn = true;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _lowBatteryWarned = -1;
    loc.samplingMs = 1000;
    useSimLocation = false;
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    heatLevel = 1;
    mapLabelsAlways = false;
    mapRecentHours = 6;
    mapFollowMode = 0;
    stationFilter = const StationFilter();
    applyFilterToMap = false;
    mapOnlyOnAir = false;
    mapHiddenTypes.clear();
    stationSort = 'call';
    maxStations = 100000;
    maxPackets = 2000;
    onlineWindowMin = 5;
    _applyOnlineWindow();
    maxTrackPts = 300;
    stationRetentionDays = 0;
    filterFollow = true;
    receiveCountries.clear();
    receiveOthers = false;
    guideSeen.clear();
    packetSearchHistory.clear();
    serverHistory.clear();
    labLandscape = false;
    sensorAssist = true;
    aprs.server = '';
    aprs.port = 14580;
    aprs.passcode = '-1';
    aprs.account = '';
    aprs.password = '';
    acnServer = '';
    acnPort = kAcnServerPort;
    acnHttpPort = kAcnHttpPort;
    acnPasscode = '';
    _acnConfWarned = false;
    acnAccount = '';
    // 电台控制：地址与端口一起清掉，下次要重新填（不预填任何地址）。
    rigOn = false;
    rigHost = '';
    rigPort = 0;
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    rigError = '';
    _rigPollAt = null;
    _rigAutoAt = null;
    rigKeyTx = true;
    rigTxFreqHz = 0;
    onAirOn = false;
    onAirFreq = '';
    onAirMode = 'FM';
    onAirExtra = '';
    onAirTtlMinutes = 30;
    onAirMaxKm = 0;
    satQsoOn = false;
    satName = '';
    satPassIndex = 0;
    satTleText = '';
    satCustomTles = [];
    satSyncedAt = '';
    _satPassesKey = '';
    _satPasses = const [];
    unawaited(rigDaemon.stop());
    rigLocalOn = false;
    rigLocalModel = 0;
    rigLocalDevice = '';
    rigLocalBaud = 0;
    rigLocalPttType = 'RIG';
    rigLocalPort = 0;
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    acnPassword = '';
    acnLogin = null;
    _acnRetryAt = null;
    _acnAttempt = 0;
    acnLast = null;
    dataSource = srcAprsIs;
    dataSourceMsg = srcAprsIs;
    posTxExtra = <String>[];
    advChannels = false;
    enabledSources
      ..clear()
      ..add(srcAprsIs);
    igateEnabled = false;
    igateTwoWay = false;
    igateAllowOwn = false;
    _lastFilter = '';

    // 内容与运行时状态
    stations.clear();
    myTrack.clear();
    beaconMarks.clear();
    messages.clear();
    chatGroups.clear();
    logs.clear();
    packets.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    packetsRx = 0;
    packetsTx = 0;
    acnRx = 0;
    unreadMessages = 0;
    myLat = null;
    myLng = null;
    myHasFix = false;
    myHr = null;
    myFixAt = null;
    myHrAt = null;
    ignoredStations.clear();
    subscriptions.clear();
    subHits.clear();
    subUnread = 0;
    _subJson = null;
    _resetSelfFix();
    _bumpStationsVersion();
    _reconnectAttempt = 0;
    _customStatusLost = false;
    pendingDataNotice = false;

    // ③ 单例内存态复位
    ThemeController.instance.resetToDefaults();
    AchievementCenter.instance.resetToDefaults();
    TranslateService.instance.resetToDefaults();
    AgentService.instance.resetToDefaults();
    try {
      await resetHonorSeen();
    } catch (_) {}

    // 配色写在全局 C 上（不在 C 里、也不随 rebuild 自动重算），必须显式重算，
    // 否则「界面仍是上一个主题的配色」——主题包已清、C 还是旧的。
    applySavedTheme();

    // ④ 磁盘：先清空全部键，再把出厂默认的最小集合写回
    try {
      final p = await SharedPreferences.getInstance();
      await p.clear();
      await ThemeController.instance.saveTo(p);
    } catch (_) {}
    try {
      await TrackLogStore.instance.clearAll();
    } catch (_) {}
    try {
      await TileCache.clear();
      TileMem.clear(); // 内存里那份也一起丢掉，否则清完缓存地图还画得出来
    } catch (_) {}

    // 收尾：清掉「不重连」闸门、进入向导、换 key 重建导航栈
    _userDisconnected = false;
    oobeDone = false;
    reloadTick++;
    _log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
    _notify();
  }

  // 持久化数据加载完成（用于启动画面）
  bool initialized = false;

  // 数据
  final List<Station> stations;
  final List<Packet> packets = [];

  /// 收到的 APRS 遥测定义 + 最新采样，按呼号（大写）缓存。
  ///
  /// 定义消息（PARM/UNIT/EQNS/BITS）是发给被描述台站的，不一定有台站
  /// 坐标，所以不能挂在 [Station] 上；台站详情按呼号来查即可。
  final Map<String, AprsTelemetry> _telemetry = {};

  AprsTelemetry? telemetryFor(String call) =>
      _telemetry[call.trim().toUpperCase()];

  void _trimTelemetry() {
    if (_telemetry.length <= 500) return;
    String? oldestKey;
    DateTime? oldest;
    for (final e in _telemetry.entries) {
      final t = e.value.at;
      if (oldest == null || (t != null && t.isBefore(oldest))) {
        oldest = t;
        oldestKey = e.key;
      }
    }
    if (oldestKey != null) _telemetry.remove(oldestKey);
  }

  /// 解析 `:CALL    :PARM.` 这类遥测定义消息；命中返回 true（不进聊天）。
  bool _applyTelemetryMeta(String body) {
    if (!body.startsWith(':')) return false;
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return false;
    final to = rest.substring(0, colon).trim().toUpperCase();
    final text = rest.substring(colon + 1).trim();
    if (to.isEmpty) return false;
    if (!RegExp(r'^(PARM|UNIT|EQNS|BITS)[.,]', caseSensitive: false)
        .hasMatch(text)) {
      return false;
    }
    final t = _telemetry.putIfAbsent(to, () => AprsTelemetry(to));
    t.applyMetadata(text);
    _trimTelemetry();
    _log(LogLevel.info, '遥测', '收到 $to 的遥测定义：${text.split(',').first}');
    _notify();
    return true;
  }

  /// 正在把报文喂进 [_onAprsLine] 的那条链路的来源 id（见 `src*` 常量）。
  ///
  /// `_onAprsLine` 被抽象成「链接收 → 解析」的共用出口，收包处因此拿不到
  /// 来源；而数据包页要标注每一条的来源。用一个「当前来源」在入口处设一下、
  /// 在图里的 [_pushPacket] 读取即可 —— 解析全程同步，不会串包。
  String _rxSource = 'local';
  final List<AprsMsg> messages;
  final List<ChatGroup> chatGroups = [];

  /// 策略地图元素：`<群呼号>|<元素ID>` → 元素（自己的 + 群里收到的）。
  /// 跨群同名 ID 靠 `groupId|id` 区分，见 [StrategyItem.key]。
  final Map<String, StrategyItem> strategyItems = {};

  /// 划线分片暂存：`<群>|<ID>` → 已收到的片（收齐才拼成一条线落图）。
  final Map<String, Map<int, List<(double, double)>>> _lineParts = {};

  /// 划线分片的颜色（`<群>|<ID>` → 颜色下标）：收齐拼装时要用首片带来的颜色，
  /// 而分片暂存只记了坐标 —— 不单独存就会「线收齐了但颜色丢了」。
  final Map<String, int> _linePartsColor = {};

  /// 编号种子：每群每条新元素自增，生成短而不撞的 ID。
  final Map<String, int> _strategySeq = {};

  /// 等回执的已发策略帧：**帧的 APRS 消息 ID** → (发出时间, 帧文本, 群呼号)。
  ///
  /// 射频下策略帧用带 ack 的格式发出（`{id`），队友的标准自动 ack 会回到这里 ——
  /// 于是「有没有人收到」不必自己造协议：匹配上就说明至少一个队友收到了。
  /// APRS-IS 下用 no-ack（`{id_`），一般不会有人回，映射仅作为兜底记录。
  final Map<String, (DateTime, String, String)> _strategyAckWait = {};

  /// 本群还有几帧发出去没被任何队友确认（射频下即「可能丢了」的帧数）。
  ///
  /// 只统计 [_ackWindow] 内的帧：队友可能关着自动 ack，旧帧永远等不到回执 ——
  /// 不设窗口的话提示会一直挂着，反而变成噪声。
  int strategyAckPending(String groupCall) {
    _pruneStrategyAckWait();
    final gc = groupCall.toUpperCase();
    return _strategyAckWait.values.where((v) => v.$3 == gc).length;
  }

  /// 等待队友回执的时间窗。超过即视为「不确认」（不一定丢，也可能对方关了 ack）。
  static const Duration _ackWindow = Duration(seconds: 90);

  bool _stationsDirty = false; // 台站列表有变更，待节流保存
  final List<LogEntry> logs = [];
  int unreadMessages = 0; // 未读消息数（侧边栏/底部导航角标）

  // ─── 聊天「常用文本」 ───

  /// 聊天输入栏上方的常用文本条：**点一下直接发送**（APRS 上「73」「QTH?」
  /// 这一拍就发出去了），长按则填进输入框再改。
  ///
  /// 内容全由用户维护（不是界面文案）；默认只放一条 `73` —— 业余无线电通用
  /// 收尾语，各语言里都这么写，不会出现「中文提示词混进英文界面」。
  List<String> quickTexts = <String>['73'];

  /// 最多存几条：再多会把输入栏上方占满，反而找不到。
  static const int kQuickTextMax = 12;

  /// 单条上限：按 APRS101 的单条消息上限 67 字符截断 —— 与其发送前被拦，
  /// 不如加的时候就截好。
  static const int kQuickTextMaxLen = 67;

  /// 加一条常用文本。返回是否真的加进去了（重复 / 空 / 超条数返回 false）。
  bool addQuickText(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return false;
    final clipped =
        t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
    if (quickTexts.contains(clipped)) return false;
    if (quickTexts.length >= kQuickTextMax) return false;
    quickTexts.add(clipped);
    persist();
    return true;
  }

  /// 删一条常用文本。
  bool removeQuickText(String t) {
    if (!quickTexts.remove(t)) return false;
    persist();
    return true;
  }
  final Map<String, DateTime> _readAt = {}; // 会话已读时间点（呼号 → 时间）
  final Map<String, DateTime> _groupReadAt = {};

  /// 群聊协议消息去重表：`呼号|原文` → 上次处理时间。
  ///
  /// 同一帧可能经多条路径重复送达（同时连 APRS-IS 与射频、或经 iGate 回环），
  /// 没有这层过滤时同一次「确认加入」会反复插系统消息、反复弹通知。
  final Map<String, DateTime> _seenProtoMsgs = {}; // 群聊已读时间点（groupId → 时间）
  static const int _maxLogs = 500;
  int packetsRx = 0;
  int packetsTx = 0;
  final List<DateTime> _rxTimes = [];

  /// 最近 60 秒内收到的数据包数（即当前接收速率，包/分）
  int get rxPerMin => _rxTimes.length;

  /// 智能体代用户操作时置真（见 [executeAgentTool]）——此期间**普通运行日志
  /// 不写进日志页**。
  ///
  /// 智能体的每个动作在对话里本来就看得见（确认条 + 工具结果行），再往日志页
  /// 灌一遍「发送到群…」之类只会把用户真正要排查的链路日志淹掉。所以工具执行
  /// 期间只放行 [LogLevel.warn] / [LogLevel.error]：真出问题仍有痕，正常操作不刷屏。
  bool agentQuiet = false;

  /// 记录一条日志（最新在前，超出上限丢弃最旧）
  void _log(LogLevel level, String source, String message) {
    if (agentQuiet && level.index < LogLevel.warn.index) return;
    logs.insert(0, LogEntry(DateTime.now(), level, source, message));
    if (logs.length > _maxLogs) logs.removeLast();
  }

  /// 给页面用的日志入口（同一份 [logs]，见「数据包 → 日志」）。
  ///
  /// 只给真正需要用户自查的地方用：更新页的联网校验、强提醒拉取这类
  /// 「界面上只写一句结论」的路径 —— 出问题时得能看出卡在哪一步。
  void logLine(LogLevel level, String source, String message) =>
      _log(level, source, message);

  void clearLogs() {
    logs.clear();
    _notify();
  }

  /// 每分钟收包速率
  int get packetsPerMin {
    final now = DateTime.now();
    _rxTimes.removeWhere((t) => now.difference(t).inSeconds > 60);
    return _rxTimes.length;
  }

  /// 我的位置对应的台站对象（供列表/详情复用）
  /// 我的位置轨迹（最近 N 个定位点）
  final List<TrackPt> myTrack = [];

  /// **真正发到服务器去的那些点**（信标点），画在地图上与轨迹区分开。
  ///
  /// 为什么不从 [myTrack] 里挑：轨迹点会被抽稀、封顶（[maxTrackPts]）、
  /// 确认跳变时还会整条清空 —— 那是「屏幕上这条线好看」的语义。而「这个点
  /// 我发出去了」是个**事实**，不该被抽稀或封顶吃掉，也不该因为随后跳变
  /// 确认而消失（aprs.fi 上确实已经收到了）。所以另存一份，且只在
  /// **真的发出去**（connected）时记。
  ///
  /// 上限 [maxBeaconMarks]：只用于地图标注，不需要全量历史 ——
  /// 全量在按天的台账里（见 TrackLogStore）。
  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  /// 「转弯打点」的最低速度（km/h）：低于它的航向变化一律不算转弯。
  /// 静止时 GPS 航向是噪声、指南针也会被身边铁器带偏，不设这道闸
  /// 就会出现「停着不动也一直上报」。
  static const double _kTurnMinSpeedKmh = 5;

  /// 「转弯打点」两次之间的最小间隔（秒）：防止连续弯道上把信道刷满。
  /// 30° 阈值在发卡弯上几秒就能满足一次，而 APRS 是共享信道。
  static const double _kTurnMinGapSec = 20;

  Station? get myStation => myHasFix
      ? Station(
          call: myCall,
          symbol: beaconSymbolNow,
          alias: '我的位置',
          lat: myLat!,
          lng: myLng!,
          alt: myAlt,
          speed: mySpeed,
          course: myCourse,
          comment: myComment,
          lastHeard: DateTime.now(),
          status: St.moving,
        )
      : null;

  final LocService loc = LocService();
  final GpsAdaptiveSampling _gpsAdaptive = GpsAdaptiveSampling();
  final AprsConnector aprs = createAprs();

  /// APRSNETCN 的 24 小时台站接口（见 lib/aprsnetcn.dart）。
  ///
  /// 入口跟着界面里填的服务器地址走：换一台机器、自己搭一台试，拉的就是
  /// 那一台的接口。token 只在内存里，不进备份。
  AcnClient? _acnHttp;
  AcnClient get acn {
    final base = acnHttpBaseHost(acnServer, acnHttpPort);
    final client = _acnHttp;
    if (client != null && client.base == base) return client;
    final fresh = AcnClient(base: base);
    _acnHttp = fresh;
    return fresh;
  }

  /// 服务器公布的能力与策略（`/api/v1/version`），页面打开时拉一次。
  AcnInfo? acnInfo;

  Future<void> fetchAcnInfo() async {
    // 地址没填就没有接口可问，不去猜一台服务器
    if (acnServer.trim().isEmpty) return;
    try {
      final info = await acn.info();
      acnInfo = info;
      _notify();
    } catch (e) {
      _log(LogLevel.warn, 'APRSNETCN', '服务器信息没取到：$e');
    }
  }

  /// 上一次同步的结果（设置页/日志用），未同步过为 null。
  AcnSyncResult? acnLast;
  bool _acnSyncing = false;

  /// 正在拉 24 小时台站。设置页的按钮据此置灰，不会连点两次。
  bool get acnSyncing => _acnSyncing;

  /// APRSNETCN 的第二条链路。
  ///
  /// 它本身是一台完整的 APRS-IS 服务器（同一套登录行、同一个 passcode，收发都
  /// 行）：地址填进连接设置就是主链路；当第二条链路用时，收的一份并进台站列表，
  /// 发的报文两边各发一份（见 [_sendAprs]）。
  final AprsConnector acnLink = createAprs();

  /// APRSNETCN 这条链路是否启用。
  ///
  /// 它不是一个「副链路开关」，而是和 APRS-IS 一样的一条数据来源：进
  /// [enabledSources]、可以是发射来源、断了照样重连。只连这一条也成立。
  bool get acnOn => enabledSources.contains(srcAcn);

  /// 副链路的服务器地址、APRS 端口与 HTTP 端口。
  ///
  /// 不给默认地址：地址由用户自己填（服务器页空了就显示「未配置」）。协议是
  /// 同一套，地址不该写死在连接里：服务器换机器、走反代、或者自己搭一台试用，
  /// 都只改这几格。[acnPort] 是收报文的 TCP 口，[acnHttpPort] 是那台机器上
  /// HTTP 接口的口，24 小时台站与云同步都走它。
  // 不给默认地址：地址由用户自己填（服务器页空了就显示「未配置」）。
  String acnServer = '';
  int acnPort = kAcnServerPort;
  int acnHttpPort = kAcnHttpPort;

  bool get acnConnected => isUp(srcAcn);

  /// APRSNETCN 这条链路自己收到的报文数。
  ///
  /// 不能复用 [packetsRx]：那是全部链路的合计，设备页的链路行拿它当
  /// 「这条链路收了多少」会一直虚高。
  int acnRx = 0;
  bool _acnConnecting = false;
  int _acnAttempt = 0;
  /// 地址没填的提示只报一次：重连循环会把 `_connectAcn` 反复叫起来，
  /// 每叫一次就刷一行错误日志只会把真正的错盖掉。
  bool _acnConfWarned = false;

  /// 下一次允许重连的时刻（1 秒 tick 里判断，不另起 Timer）
  DateTime? _acnRetryAt;

  /// 名单账号口令：只给副链路的登录行（`auth <账号> <口令>`）与 24 小时台站接口
  /// 用。主链路永远不带 —— 发到 rotate.aprs2.net 有可能被当成非法登录词。
  String acnAccount = '';
  String acnPassword = '';

  /// APRSNETCN 自己的 passcode：留空就用 APRS-IS 那一格的值。
  ///
  /// 两条链路是两套登录，只连 APRSNETCN 的人不该被要求先去填 APRS-IS 那张卡；
  /// 同一台服务器通常同一个呼号同一个 passcode，所以留空时沿用。
  String acnPasscode = '';

  /// 副链路的登录结果：null = 还没收到服务器的 logresp；'' = 已验证；
  /// 其他 = 服务器自己说的原因（`unverified` / `auth-failed` / `auth-required`）。
  ///
  /// 它与主链路的 `passcodeInvalid` 是两件事：副链路有自己的 passcode 与账号，
  /// 拿它的未验证去把主横幅变黄是错的（见 [_noteAcnServerLine]）。
  String? acnLogin;

  // ── 电台控制（Hamlib / rigctld）──
  //
  // 它不是一条报文链路：只发频率、模式、PTT 三类控制命令，不进
  // [enabledSources]，也不参与「发射来源」的判定。地址与端口由用户自己填，
  // 与服务器地址同一个规矩：不预填。
  final RigLink rigLink = createRigLink();
  bool rigOn = false;
  String rigHost = '';
  int rigPort = 0;
  bool rigConnected = false;
  bool rigBusy = false;
  String rigError = '';
  String rigInfo = '';
  int? rigFreqHz;
  String rigMode = '';
  bool rigPtt = false;

  final RigDaemon rigDaemon = createRigDaemon();
  bool rigLocalOn = false;

  /// 端口上已有 rigctld 时直接复用，不再起第二个抢串口。
  bool rigReuseExisting = true;

  /// `rigctld -m`：hamlib 的型号编号。0 = 没填。
  int rigLocalModel = 0;

  /// `rigctld -r`：串口。不预填。
  String rigLocalDevice = '';

  /// `rigctld -s`：波特率。0 = 不指定，用 hamlib 的默认值。
  int rigLocalBaud = 0;

  /// `rigctld -P`：PTT 方式。RIG（CAT）/ RTS / DTR / NONE。
  String rigLocalPttType = 'RIG';

  /// `rigctld -t`：本机那份监听的端口。0 = 用 4532。
  int rigLocalPort = 0;

  /// 正在起 / 停。
  bool rigDaemonBusy = false;

  /// 上一次起不来的原因（界面按它取一句话）。
  RigDaemonError rigDaemonError = RigDaemonError.none;

  /// 发报时由电台控制按下 PTT。开着就是「一体」：音频那条链只要发报，
  /// 电台自己按键、自己放开，不用先来这里点一下。
  bool rigKeyTx = true;

  /// 发报前把电台切到的频率（Hz）。0 = 什么都不做，用电台当前的频率。
  ///
  /// 不预填任何频点：这里填多少才知道用户那台机器想用哪个频率。
  int rigTxFreqHz = 0;

  /// 发报前切到的模式（Hamlib 名称，空 = 不改变；有发射频率时旧的默认是 FM）。
  String rigTxMode = '';

  /// 发报前记下接收频率/模式，发完恢复（不恢复的话 SSB/卫星会被留在 FM）。
  int? _rigPreTxFreq;
  String _rigPreTxMode = '';

  DateTime? _rigPollAt;

  /// 上次自动重连时间，避免每秒重试。
  DateTime? _rigAutoAt;

  // ── On-Air Friends（在线守听）──
  //
  // 打开后，守听信息（频率 / 模式 / 附加参数）写进**信标备注的最后一段**
  // （`OAF:145.500:FM`，见 lib/onair.dart），谁的客户端都按同一份规则读回来。
  // 它不是一个新链路：不占端口、不发额外报文，只是备注里多十几字节。
  bool onAirOn = false;

  /// 守听频率，MHz、三位小数。空 = 没设置（那时一个字符都不写进备注）。
  String onAirFreq = '';

  /// 模式，默认 FM。
  String onAirMode = 'FM';

  /// 附加参数（天线 / 功率 / CTCSS…），可空。
  String onAirExtra = '';

  bool onAirLegacyCompat = true;

  /// 友台列表的时间范围（分钟）：只显示最近这么久内听到的。
  int onAirTtlMinutes = 30;

  /// 友台列表的距离范围（km，0 = 不限）。
  int onAirMaxKm = 0;

  // ── 卫星 QSO：星历与过境时间 ──
  //
  // 打开后信标备注里再多一段 `OAS:IO-117:0234Z`（见 lib/satellite.dart 的
  // [SatQso]）：告诉别人「这颗星、这个过境我在」。名字与过境时间都只由
  // 星历算出来，不手填 —— 手填的过境时间没有意义。
  bool satQsoOn = false;

  /// 选中的卫星名（归一大写）。空 = 还没选。
  String satName = '';

  /// 选中的是窗口里第几个过境（0 = 下一次）。
  ///
  /// 只给「下一次」不够用：要约的往往不是马上那个，而是今晚或明天的一个。
  int satPassIndex = 0;

  /// 上次同步下来的星历原文（TLE），存字符串直接落盘。
  String satTleText = '';

  /// 是否从射频（TNC / 音频）直接收到的台站；APRS-IS / ACN 不算。
  ///
  /// 卫星小地图用它过滤：打卫星时只关心自己电台真正听到的信标，
  /// 否则 APRS-IS 上不断刷新的台站会把小地图一直带跑。
  bool isRfHeard(Station s) =>
      s.heardVia == srcTnc || s.heardVia == srcAudio;

  /// 他自己加进来的卫星（每项 = 名称、两行数据，用换行连起来）。
  ///
  /// 星历组里没有的星（新发、临时、军星）只能手填；手填的那条也走同一套解析，
  /// 解析不通就不收，不存半条坏的进去。
  List<String> satCustomTles = [];

  /// 上次同步时间（ISO 8601）。
  String satSyncedAt = '';

  /// 同步是否在跑（界面转圈）。
  bool satSyncing = false;

  /// 同步失败的原因，空 = 没有失败。
  String satError = '';

  /// APRS 卫星模式：射频路径改用 [satPath]，界面显示卫星面板。
  bool satelliteMode = false;

  /// 卫星模式下的射频路径（ISS APRS 用 ARISS；换星时用户可改）。
  String satPath = 'ARISS';

  /// 卫星亚音（如 `67.0` / `T107`）。只用于操作台读数，不参与 APRS 发射。
  String satTone = '';

  // ─── Android 悬浮小窗：显示内容与样式 ───

  /// 小窗里显示哪些读数（顺序即显示顺序，可选值见 [kMiniItemIds]）。
  /// 默认「速度 + 发射倒计时」：非卫星模式下最常用的两行。
  List<String> miniItems = <String>['speed', 'beaconIn'];

  /// 小窗样式：`standard` / `compact` / `large`（原生按这档改字号与宽度）。
  String miniStyle = 'standard';

  /// 可选读数。顺序固定：界面按这个顺序排，切换显示不会让行序跳来跳去。
  static const List<String> kMiniItemIds = <String>[
    'speed',
    'course',
    'alt',
    'grid',
    'batt',
    'hr',
    'beaconIn',
  ];

  static const List<String> kMiniStyles = <String>[
    'standard',
    'compact',
    'large',
  ];

  bool miniHas(String id) => miniItems.contains(id);

  /// 切换某个读数的显示（保持 [kMiniItemIds] 的固定顺序）。
  void toggleMiniItem(String id) {
    if (!kMiniItemIds.contains(id)) return;
    if (miniItems.contains(id)) {
      miniItems.remove(id);
    } else {
      miniItems.add(id);
      miniItems.sort((a, b) =>
          kMiniItemIds.indexOf(a).compareTo(kMiniItemIds.indexOf(b)));
    }
    persist();
  }

  /// 设置小窗样式（认不出的值忽略）。
  void setMiniStyle(String v) {
    if (!kMiniStyles.contains(v) || miniStyle == v) return;
    miniStyle = v;
    persist();
  }

  int _miniItemOrder(String id) => kMiniItemIds.indexOf(id);

  /// 卫星上行 / 下行频率（MHz）。默认 ISS APRS 的 145.825 同频。
  double satUpMhz = 145.825;
  double satDownMhz = 145.825;

  /// 收藏的卫星（归一化名字）。过境列表只扫描收藏的星，不至于一次算上百颗。
  List<String> satFavorites = [];

  /// 自动多普勒：过境中把下行频率持续写进已连接的 rigctld 电台。
  bool satAutoDoppler = false;

  /// 星历解析缓存（[satTleText] 变了才重解析）。
  List<Tle> _satTles = const [];
  String _satTlesOf = '';

  /// 主链路最近收到的原始报文行（副链路镜像去重用，见 [_isMainMirror]）。
  final Map<String, DateTime> _mainLines = {};

  /// 这一行是不是刚在主链路上收到过（60 秒内、逐字相同）。
  ///
  /// APRSNETCN 那边是拿 rotate.aprs2.net 的报文再转给我们的，两边常常是同一帧。
  /// 台站是 upsert，重复无害；数据包列表、收包计数与成就会各记两遍。
  bool _isMainMirror(String line) {
    final at = _mainLines[line];
    return at != null && DateTime.now().difference(at).inSeconds < 60;
  }

  static final RegExp _acnReject = RegExp(r'not authorized \(([^)]*)\)');
  static final RegExp _acnLogresp =
      RegExp(r'logresp\s+(\S+)\s+(unverified|verified)');

  /// 副链路服务器的说明行（`# logresp …` / `# aprsnetcn: not authorized (…)`）。
  ///
  /// 只写 [acnLogin]：passcode 是 -1 时服务器也会回 `unverified`，那是正常的
  /// 只收状态；账号口令错了才会再来一句 `not authorized (auth-failed)`。
  void _noteAcnServerLine(String line) {
    final rejected = _acnReject.firstMatch(line);
    if (rejected != null) {
      final why = rejected.group(1) ?? 'rejected';
      if (acnLogin == why) return;
      acnLogin = why;
      _log(LogLevel.warn, 'APRSNETCN', '被服务器拒绝：$why');
      _notify();
      return;
    }
    final m = _acnLogresp.firstMatch(line);
    if (m == null) return;
    final unverified = m.group(2)!.toLowerCase() == 'unverified';
    final value = unverified ? 'unverified' : '';
    if (acnLogin == value) return;
    acnLogin = value;
    _log(LogLevel.info, 'APRSNETCN',
        unverified ? '登录未验证（只按 passcode 收报文）' : '登录已验证');
    _notify();
  }

  void _noteMainLine(String line) {
    final now = DateTime.now();
    _mainLines[line] = now;
    // 只在超长时清一次过期的：多数报文 60 秒后自动失效，不必每帧遍历。
    if (_mainLines.length > 400) {
      _mainLines.removeWhere((_, t) => now.difference(t).inSeconds >= 60);
    }
  }

  Timer? _simTimer;
  Timer? _tickTimer;

  /// 每秒刷新通知（信标倒计时/收包速率等秒级 UI 专用）。
  /// 与 AppState.notifyListeners 分离：避免每秒 _notify() 触发整个页面树
  /// （含 IndexedStack 内所有页面）重建、反复重算几百个台站的数据。
  final ValueNotifier<int> tick = ValueNotifier<int>(0);

  // ─── 设置持久化 ───
  Future<void> _loadPrefs() async {
    try {
      final p = await SharedPreferences.getInstance();
      myCall = p.getString('myCall') ?? myCall;
      final rawSsid = p.get('mySsid');
      if (rawSsid is int) {
        mySsid = rawSsid == 0 ? '' : '$rawSsid';
      } else if (rawSsid is String) {
        mySsid = normalizeSsid(rawSsid) ?? mySsid;
      }
      mySymbol = p.getString('mySymbol') ?? mySymbol;
      myComment = p.getString('myComment') ?? myComment;
      // 迁移：老版本会把 'APRSlocus 移动台' 当作默认备注存下来。
      // 用户从未改过它的话，现在视为「空」，以符合「备注默认清空」的预期。
      if (myComment == _legacyDefaultComment) myComment = '';
      beaconEnabled = p.getBool('beacon') ?? beaconEnabled;
      beaconAutoAsked = p.getBool('beaconAutoAsked') ?? beaconAutoAsked;
    dataNoticeAccepted = p.getBool('dataNoticeAccepted') ?? false;
    // 单独同意（用户协议 V2.0 附件一）：与上面那份告知分开存、分开读。
    await consent.load();
    agentNoticeAccepted = p.getBool('agentNoticeAccepted') ?? false;
      beaconInterval = p.getInt('beaconInterval') ?? beaconInterval;
      beaconNetInterval =
          p.getInt('beaconNetInterval') ?? beaconNetInterval;
      smartBeaconEnabled =
          p.getBool('smartBeaconOn') ?? smartBeaconEnabled;
      final smartJson = p.getString('smartTiers');
      if (smartJson != null && smartJson.isNotEmpty) {
        try {
          final list = jsonDecode(smartJson) as List;
          smartTiers
            ..clear()
            ..addAll(list
                .map((j) => SmartBeaconTier.fromJson(j as Map<String, dynamic>)));
        } catch (_) {}
      }
      _ensureSmartTiers();
      _normalizeSmartTiers();
      beaconIncludeSpeed =
          p.getBool('beaconIncludeSpeed') ?? beaconIncludeSpeed;
      beaconIncludeCourse =
          p.getBool('beaconIncludeCourse') ?? beaconIncludeCourse;
      beaconIncludeBattery =
          p.getBool('beaconIncludeBattery') ?? beaconIncludeBattery;
      // 手填的数据扩展：键不存在时保持 null（= 不发），不能回落成 0 ——
      // 回落成 0 会让「从没填过」变成「填了 0」，一升级就多发一项假数据。
      // （用户清空输入框时 _writePrefs 会把键 remove 掉，所以「删掉」
      //  重启后确实会回到「不发送」，不会又被旧值填回来。）
      beaconPowerW = p.getDouble('beaconPowerW');
      beaconAntennaHeightFt = p.getDouble('beaconAntennaHeightFt');
      beaconGainDb = p.getDouble('beaconGainDb');
      beaconAltOverrideM = p.getDouble('beaconAltOverrideM');
      aprsStatusText = p.getString('aprsStatusText') ?? aprsStatusText;
      beaconIncludeHr = p.getBool('beaconIncludeHr') ?? beaconIncludeHr;
      beaconBarDetailed =
          p.getBool('beaconBarDetailed') ?? beaconBarDetailed;
      trackLogOn = p.getBool('trackLogOn') ?? trackLogOn;
      closeToTray = p.getBool('closeToTray') ?? closeToTray;
      networkSymbol = p.getString('networkSymbol') ?? networkSymbol;
      extGpsStandby = p.getBool('extGpsStandby') ?? extGpsStandby;
      hrAlarmEnabled = p.getBool('hrAlarmEnabled') ?? hrAlarmEnabled;
      hrAlarmHigh = p.getInt('hrAlarmHigh') ?? hrAlarmHigh;
      hrAlarmLow = p.getInt('hrAlarmLow') ?? hrAlarmLow;
      crashDetectEnabled =
          p.getBool('crashDetectEnabled') ?? crashDetectEnabled;
      crashSensitivity =
          p.getString('crashSensitivity') ?? crashSensitivity;
      emergencyTel = p.getString('emergencyTel') ?? emergencyTel;
      beaconIncludeSteps =
          p.getBool('beaconIncludeSteps') ?? beaconIncludeSteps;
      beaconIncludeSats =
          p.getBool('beaconIncludeSats') ?? beaconIncludeSats;
      beaconIncludeDeskLoad =
          p.getBool('beaconIncludeDeskLoad') ?? beaconIncludeDeskLoad;
      beaconAmbiguity =
          (p.getInt('beaconAmbiguity') ?? beaconAmbiguity).clamp(0, 3);
      // 只认两种值：早期版本存过 'focus'（小米焦点通知那一档已删）。
      // 不归一化的话它既不是 plain 也不是 live，用户选了实时更新也永远提不上去。
      notifStyle = p.getString('notifStyle') == 'live' ? 'live' : 'plain';
      final liveText = p.getString('notifLiveText');
      notifLiveText =
          _notifLiveTexts.contains(liveText) ? liveText! : 'default';
      loc.setLiveUpdates(notifLiveUpdates);
      // 计步基线：跨重启必须留着，否则重启后「今日步数」会从 0 重新数
      _stepsBaseline = p.getInt('stepsBaseline') ?? _stepsBaseline;
      _stepsDayKey = p.getString('stepsDayKey') ?? _stepsDayKey;
      _stepsCarry = p.getInt('stepsCarry') ?? _stepsCarry;
      // 今日步数本身也要接回来：不接的话，本次启动在拿到第一个传感器读数前
      // 会先显示 0，而**升级/重装/改文件重编译**若一直没等到读数，就永远停在 0
      // —— 用户报的「升级后步数变 0」正是这一档。跨天时下面 [_syncSteps] 会自己归零。
      final savedToday = p.getInt('stepsToday');
      if (savedToday != null) stepsToday = savedToday;
      beaconIncludeTripMileage =
          p.getBool('beaconIncludeTripMileage') ?? beaconIncludeTripMileage;
      beaconIncludeTotalMileage = p.getBool('beaconIncludeTotalMileage') ??
          beaconIncludeTotalMileage;
      totalMileageKm = p.getDouble('totalMileageKm') ?? totalMileageKm;
      beaconForceCoarse =
          p.getBool('beaconForceCoarse') ?? beaconForceCoarse;
      autoStartMode = (p.getInt('autoStartMode') ?? autoStartMode).clamp(0, 2);
      acceptOtherSsidMsgs =
          p.getBool('acceptOtherSsidMsgs') ?? acceptOtherSsidMsgs;
      msgResend = p.getBool('msgResend') ?? msgResend;
      msgResendGapSec = p.getInt('msgResendGapSec') ?? msgResendGapSec;
      installMarkSent = p.getBool('installMarkSent') ?? installMarkSent;
      if (!msgResendGapChoices.contains(msgResendGapSec)) msgResendGapSec = 30;
      msgResendTimes = p.getInt('msgResendTimes') ?? msgResendTimes;
      if (!msgResendTimesChoices.contains(msgResendTimes)) msgResendTimes = 2;
      subsNotify = p.getBool('subsNotify') ?? subsNotify;
      bleHrId = p.getString('bleHrId') ?? bleHrId;
      bleHrName = p.getString('bleHrName') ?? bleHrName;
      // 只恢复「记住的是哪台」，不自动连（权限/设备不在身边时静默失败更困惑）
      if (bleHrId.isNotEmpty) {
        bleHr.deviceId = bleHrId;
        bleHr.deviceName = bleHrName;
      }
      // 佳明：恢复链接，但**不自动开跑** —— 分享链接是有时效的（活动结束后
      // 页面就没点了），开机自动去抓一个过期链接只会刷错误日志。
      garminUrl = p.getString('garminUrl') ?? garminUrl;
      garminOn = false;
      coordDatum = p.getString('coordDatum') ?? coordDatum;
      coordFormat =
          coordFormatName(coordFormatOf(p.getString('coordFormat') ?? coordFormat));
      mapCenterCoord = p.getBool('mapCenterCoord') ?? mapCenterCoord;
      darkMode = p.getBool('darkMode') ?? darkMode;
      weatherEnabled = p.getBool('weatherEnabled') ?? weatherEnabled;
      noticeBanner = p.getBool('noticeBanner') ?? noticeBanner;
      locale = p.getString('locale') ?? locale;
      themeColor = p.getString('themeColor') ?? themeColor;
      uiScale = p.getDouble('uiScale') ?? uiScale;
      settingsLayout =
          (p.getString('settingsLayout') == 'classic') ? 'classic' : 'list';
      // 界面材质：认不出的值（改坏 / 将来新增档位）一律回落「关闭」
      uiMaterial = uiMaterialName(
        uiMaterialOf(p.getString('uiMaterial') ?? uiMaterial),
      );
      uiLayout = uiLayoutName(
        uiLayoutOf(p.getString('uiLayout') ?? uiLayout),
      );
      liteMode = p.getBool('liteMode') ?? liteMode;
      lightMode = p.getBool('lightMode') ?? lightMode;
      featuresOff
        ..clear()
        ..addAll(
          (p.getStringList('featuresOff') ?? const <String>[])
              .where((id) => appFeatureById(id) != null),
        );
      mapType = p.getString('mapType') ?? mapType;
      // 离线地图：缓存开关与「仅离线」模式
      tileCacheOn = p.getBool('tileCacheOn') ?? tileCacheOn;
      offlineOnly = p.getBool('offlineOnly') ?? offlineOnly;
      updateChannel = p.getString('updateChannel') ?? updateChannel;
      updateChannelsJson = p.getString('updateChannelsJson') ?? updateChannelsJson;
      updateChannelsAt = p.getInt('updateChannelsAt') ?? updateChannelsAt;
      _channelCfg = null;
      updatePkgAction = p.getString('updatePkgAction') ?? updatePkgAction;
      if (!updatePkgActions.contains(updatePkgAction)) updatePkgAction = 'ask';
      updatePkgJson = p.getString('updatePkgJson') ?? updatePkgJson;
      updatePkgAsked = p.getString('updatePkgAsked') ?? updatePkgAsked;
      updatePkgWelcomeSeen =
          p.getString('updatePkgWelcomeSeen') ?? updatePkgWelcomeSeen;
      strongNoticeJson = p.getString('strongNoticeJson') ?? strongNoticeJson;
      strongNoticeAt = p.getInt('strongNoticeAt') ?? strongNoticeAt;
      strongNoticeSeen = p.getString('strongNoticeSeen') ?? strongNoticeSeen;
      adifMode = p.getString('adifMode') ?? adifMode;
      adifSubMode = p.getBool('adifSubMode') ?? adifSubMode;
      adifBand = p.getString('adifBand') ?? adifBand;
      adifFreq = p.getString('adifFreq') ?? adifFreq;
      adifStripSsid = p.getBool('adifStripSsid') ?? adifStripSsid;
      locationMode = p.getString('locationMode') ?? locationMode;
      loc.mode = locationMode;
      gpsIntervalSec = p.getInt('gpsIntervalSec') ?? gpsIntervalSec;
      k10AutoFollow = p.getBool('k10AutoFollow') ?? k10AutoFollow;
      final mode = p.getString('k10Mode');
      k10Mode = mode == 'app' ? 'app' : 'radio';
      k10AutoFeed = p.getBool('k10AutoFeed') ?? k10AutoFeed;
      k10AutoIntervalSec =
          (p.getInt('k10AutoIntervalSec') ?? k10AutoIntervalSec).clamp(30, 3600);
      gpsAdaptive = p.getBool('gpsAdaptive') ?? gpsAdaptive;
      autoPerfMode = p.getBool('autoPerfMode') ?? autoPerfMode;
      clockMode = ClockModeConfig.fromJson(p.getString('clockModeJson'));
      if (!autoPerfMode) {
        _perfGuard.reset();
        C.perfMode = false;
      }
      // 认不出的档位夹回默认，并把值交给定位服务（启动时就要带上）。
      if (!gpsSampleChoices.contains(gpsIntervalSec)) gpsIntervalSec = 1;
      powerSave = p.getBool('powerSave') ?? powerSave;
      powerSaveNotice = p.getBool('powerSaveNotice') ?? powerSaveNotice;
      lowBatteryAsk = p.getBool('lowBatteryAsk') ?? lowBatteryAsk;
      loc.samplingMs = effectiveGpsIntervalSec * 1000;
      // 云同步：开关、账号、令牌与三类数据的上次时间。令牌不进备份。
      syncMode = p.getString('syncMode') ?? syncMode;
      if (!syncModes.contains(syncMode)) syncMode = 'off';
      syncAccount = p.getString('syncAccount') ?? syncAccount;
      syncPassword = p.getString('syncPassword') ?? syncPassword;
      syncToken = p.getString('syncToken') ?? syncToken;
      syncDeviceId = p.getString('syncDeviceId') ?? syncDeviceId;
      syncCall = p.getString('syncCall') ?? syncCall;
      syncMsgAt = p.getInt('syncMsgAt') ?? syncMsgAt;
      syncPullAt = p.getInt('syncPullAt') ?? syncPullAt;
      syncTrackAt = p.getInt('syncTrackAt') ?? syncTrackAt;
      syncMsgAllDone = p.getBool('syncMsgAllDone') ?? syncMsgAllDone;
      syncTrackSig = p.getString('syncTrackSig') ?? syncTrackSig;
      syncServerSig = p.getString('syncServerSig') ?? syncServerSig;
      syncAutoMinutes = p.getInt('syncAutoMinutes') ?? syncAutoMinutes;
      if (!syncAutoChoices.contains(syncAutoMinutes)) syncAutoMinutes = 5;
      syncMessagesOn = p.getBool('syncMessagesOn') ?? syncMessagesOn;
      syncTracksOn = p.getBool('syncTracksOn') ?? syncTracksOn;
      useSimLocation = p.getBool('useSimLocation') ?? useSimLocation;
      filterLat = p.getDouble('filterLat') ?? filterLat;
      filterLng = p.getDouble('filterLng') ?? filterLng;
      filterRadius = p.getInt('filterRadius') ?? filterRadius;
      heatLevel = (p.getInt('heatLevel') ?? heatLevel).clamp(0, 2);
      mapLabelsAlways = p.getBool('mapLabelsAlways') ?? mapLabelsAlways;
      mapRecentHours = p.getInt('mapRecentHours') ?? mapRecentHours;
      mapFollowMode = (p.getInt('mapFollowMode') ?? mapFollowMode).clamp(0, 2);
      // 台站筛选：启动后保持上次那一套（含脏值回落，见 StationFilter.fromJson）
      try {
        final sf = p.getString('stationFilterJson');
        if (sf != null && sf.isNotEmpty) {
          stationFilter = StationFilter.fromJson(jsonDecode(sf));
        }
      } catch (_) {}
      applyFilterToMap = p.getBool('applyFilterToMap') ?? applyFilterToMap;
      mapOnlyOnAir = p.getBool('mapOnlyOnAir') ?? mapOnlyOnAir;
      // 地图图层筛选：认不出的类型名直接丢掉（改坏 / 将来改名都不该崩）
      try {
        final hid = p.getStringList('mapHiddenTypes');
        if (hid != null) {
          mapHiddenTypes
            ..clear()
            ..addAll(hid.map(typeGroupByName).whereType<TypeGroup>());
        }
      } catch (_) {}
      final savedSort = p.getString('stationSort');
      if (savedSort != null && stationSorts.contains(savedSort)) {
        stationSort = savedSort;
      }
      maxStations = p.getInt('maxStations') ?? maxStations;
      maxPackets = p.getInt('maxPackets') ?? maxPackets;
      // 常用文本：过滤空串 / 去重 / 截断 / 超条数截掉，坏数据不带到界面上
      final quick = p.getStringList('quickTexts');
      if (quick != null) {
        final out = <String>[];
        for (final raw in quick) {
          final t = raw.trim();
          if (t.isEmpty) continue;
          final clipped =
              t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
          if (out.contains(clipped)) continue;
          out.add(clipped);
          if (out.length >= kQuickTextMax) break;
        }
        quickTexts = out;
      }
      onlineWindowMin = p.getInt('onlineWindowMin') ?? onlineWindowMin;
      // 同步到模型层，供 effectiveStatus / 地图绘制使用
      _applyOnlineWindow();
      maxTrackPts = p.getInt('maxTrackPts') ?? maxTrackPts;
      stationRetentionDays =
          p.getInt('stationRetentionDays') ?? stationRetentionDays;
      filterFollow = p.getBool('filterFollow') ?? filterFollow;
      // 按国家接收
      try {
        final ctr = p.getStringList('receiveCountries');
        if (ctr != null)
          receiveCountries
            ..clear()
            ..addAll(ctr);
      } catch (_) {}
      receiveOthers = p.getBool('receiveOthers') ?? receiveOthers;
      // 功能引导已读集合（见 lib/guide.dart）
      try {
        final gseen = p.getStringList('guideSeen');
        if (gseen != null) guideSeen..clear()..addAll(gseen);
      } catch (_) {}
      // 输入框历史（搜索词 / 服务器地址，见 lib/input_history.dart）
      try {
        final ps = p.getStringList('packetSearchHistory');
        if (ps != null) packetSearchHistory..clear()..addAll(ps);
      } catch (_) {}
      try {
        final sh = p.getStringList('serverHistory');
        if (sh != null) serverHistory..clear()..addAll(sh);
      } catch (_) {}
      labLandscape = p.getBool('labLandscape') ?? labLandscape;
      sensorAssist = p.getBool('sensorAssist') ?? sensorAssist;
      oobeDone = p.getBool('oobeDone') ?? oobeDone;
      aprs.server = p.getString('server') ?? aprs.server;
      aprs.port = p.getInt('port') ?? aprs.port;
      aprs.passcode = p.getString('passcode') ?? aprs.passcode;
      aprs.account = p.getString('aprsAccount') ?? aprs.account;
      aprs.password = p.getString('aprsPassword') ?? aprs.password;
      // 副链路的账号口令与开关。老版本把这几格放在主连接卡里、存在
      // aprsAccount/aprsPassword 下：那时只有在主连接就是 APRSNETCN 时才会显示，
      // 所以那两个值可以无歧义地当作副链路的账号口令搬过来（只搬一次，之后
      // 以 acn* 为准）。
      // 老版本的「同时连接 APRSNETCN」是一个独立开关（acnOn），新版本把它
      // 并进 enabledSources：读到旧值就补一条来源，之后只听 enabledSources。
      final legacyAcnOn = p.getBool('acnOn') ?? false;
      acnServer = p.getString('acnServer') ?? acnServer;
      acnPort = p.getInt('acnPort') ?? acnPort;
      rigOn = p.getBool('rigOn') ?? rigOn;
      rigHost = p.getString('rigHost') ?? rigHost;
      rigPort = p.getInt('rigPort') ?? rigPort;
      rigKeyTx = p.getBool('rigKeyTx') ?? rigKeyTx;
      rigTxFreqHz = p.getInt('rigTxFreqHz') ?? rigTxFreqHz;
      rigTxMode = p.getString('rigTxMode') ?? rigTxMode;
      rigLocalOn = p.getBool('rigLocalOn') ?? rigLocalOn;
    rigReuseExisting = p.getBool('rigReuseExisting') ?? rigReuseExisting;
      rigLocalModel = p.getInt('rigLocalModel') ?? rigLocalModel;
      rigLocalDevice = p.getString('rigLocalDevice') ?? rigLocalDevice;
      rigLocalBaud = p.getInt('rigLocalBaud') ?? rigLocalBaud;
      rigLocalPttType = p.getString('rigLocalPttType') ?? rigLocalPttType;
      rigLocalPort = p.getInt('rigLocalPort') ?? rigLocalPort;
      onAirOn = p.getBool('onAirOn') ?? onAirOn;
      onAirFreq = p.getString('onAirFreq') ?? onAirFreq;
      onAirMode = p.getString('onAirMode') ?? onAirMode;
      onAirExtra = p.getString('onAirExtra') ?? onAirExtra;
      onAirLegacyCompat =
          p.getBool('onAirLegacyCompat') ?? onAirLegacyCompat;
      onAirTtlMinutes = p.getInt('onAirTtlMinutes') ?? onAirTtlMinutes;
      onAirMaxKm = p.getInt('onAirMaxKm') ?? onAirMaxKm;
      satQsoOn = p.getBool('satQsoOn') ?? satQsoOn;
      satName = p.getString('satName') ?? satName;
      satPassIndex = p.getInt('satPassIndex') ?? satPassIndex;
      satTleText = p.getString('satTleText') ?? satTleText;
      satCustomTles = p.getStringList('satCustomTles') ?? satCustomTles;
      satSyncedAt = p.getString('satSyncedAt') ?? satSyncedAt;
      satelliteMode = p.getBool('satelliteMode') ?? satelliteMode;
      satPath = p.getString('satPath') ?? satPath;
      satTone = p.getString('satTone') ?? satTone;
      satUpMhz = p.getDouble('satUpMhz') ?? satUpMhz;
      satDownMhz = p.getDouble('satDownMhz') ?? satDownMhz;
      satFavorites = p.getStringList('satFavorites') ?? satFavorites;
      satAutoDoppler = p.getBool('satAutoDoppler') ?? satAutoDoppler;
      final miniRaw = p.getStringList('miniItems');
      if (miniRaw != null) {
        final seen = <String>{};
        miniItems = <String>[];
        for (final id in miniRaw) {
          if (!kMiniItemIds.contains(id) || !seen.add(id)) continue;
          miniItems.add(id);
        }
        miniItems.sort(
            (a, b) => _miniItemOrder(a).compareTo(_miniItemOrder(b)));
      }
      final miniSt = p.getString('miniStyle');
      if (miniSt != null && kMiniStyles.contains(miniSt)) miniStyle = miniSt;
      final httpPort = p.getInt('acnHttpPort') ?? acnHttpPort;
      if (httpPort > 0 && httpPort <= 65535) acnHttpPort = httpPort;
      acnPasscode = p.getString('acnPasscode') ?? acnPasscode;
      acnAccount = p.getString('acnAccount') ??
          (aprs.server.trim() == kAcnServerHost ? aprs.account : '');
      acnPassword = p.getString('acnPassword') ??
          (aprs.server.trim() == kAcnServerHost ? aprs.password : '');
      dataSource = p.getString('dataSource') ?? dataSource;
      dataSourceMsg = p.getString('dataSourceMsg') ?? dataSource;
      // 容错：非法/旧值一律回落 APRS-IS，避免多来源判断失配。
      // pkwdwpl 是**只读**来源，即使旧配置里存了它也不能当发射来源。
      if (dataSource == srcK10 || !canTransmit(dataSource)) {
        dataSource = srcAprsIs;
      }
      if (dataSourceMsg == srcK10 || !canTransmit(dataSourceMsg)) {
        dataSourceMsg = dataSource;
      }
      final savedSrcs = p.getStringList('enabledSources');
      enabledSources.clear();
      if (savedSrcs != null && savedSrcs.isNotEmpty) {
        for (final v in savedSrcs) {
          final n = _normalizeSrc(v);
          if (n != srcK10) enabledSources.add(n);
        }
      } else {
        enabledSources.add(dataSource);
      }
      if (legacyAcnOn) enabledSources.add(srcAcn);
      if (enabledSources.isEmpty) enabledSources.add(srcAprsIs);
      // 发射来源必须落在已启用集合里，否则启动后永远连不上。
      // 注意不能直接取 first：集合里可能只有 pkwdwpl（只读），那样发射就没有落点。
      if (!enabledSources.contains(dataSource)) {
        dataSource = enabledSources.firstWhere(
          canTransmit,
          orElse: () => srcAprsIs,
        );
      }
      // 消息那条同样要落在已启用集合里：落空就退回位置那条。
      if (!enabledSources.contains(dataSourceMsg)) {
        dataSourceMsg = dataSource;
      }
      // 「同时发」的额外链路：只留还在启用、还能发射、且不是主链路的那几个。
      posTxExtra = (p.getStringList('posTxExtra') ?? <String>[])
          .map(_normalizeSrc)
          .where((s) =>
              s != dataSource && enabledSources.contains(s) && canTransmit(s))
          .toSet()
          .toList();
      advChannels = p.getBool('advChannels') ?? advChannels;
      igateEnabled = p.getBool('igateEnabled') ?? igateEnabled;
      igateTwoWay = p.getBool('igateTwoWay') ?? igateTwoWay;
      igateAllowOwn = p.getBool('igateAllowOwn') ?? igateAllowOwn;
      await tnc.load();
      await audio.load();
      await pkwdwpl.load();
      await nmeaGps.load();
      await box.load();
      await k10.load();
      // 远程限制名单：启动就查一次（放在配置载入之后 —— 要用到 myFullCall）。
      // ⚠ 用 timeout 把"等它"限制在 400ms：只有 prefs 读 + 缓存比对这么快。
      // 联网那份**不会**被取消（超时只是不再等它），会在后台跑完并自己通知 ——
      // 于是野外弱网/断网时启动画面不会被一次最长 8 秒的连接拖住，而"命中后
      // 离线也拦"的语义也不受影响。
      await recheckBlacklist()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      // 官网要求的最低版本：同样启动就查一次，同样只等 400ms（联网那份后台跑完）。
      await recheckMinVersion()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      // 智能体授权名单：同样启动就查一次，也用 400ms 上限（联网请求会后台跑完）。
      await recheckAgentAllow()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      // 更新渠道清单（官网下发）：6 小时一次。拉不到就用缓存/内置那份，
      // 更新这条路不受影响，所以同样只等 400ms。
      await refreshUpdateChannels()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      // 强提醒（官网下发）：同样启动就查一次、同样只等 400ms。
      await refreshStrongNotice()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      final savedLat = p.getDouble('myLat');
      final savedLng = p.getDouble('myLng');
      if (savedLat != null && savedLng != null) {
        myLat = savedLat;
        myLng = savedLng;
        myHasFix = true;
        // ⚠ 这只是「上次保存的位置」，**不是本轮的定位** —— 记上这一笔，
        // 让上报闸（myPositionReportable）在收到真实定位前一直关着。
        // 否则定位没开、坐标还是旧的，就会把这个错位置当成「我在哪」发出去。
        _pendingSavedPos = true;
        locStatus = '已保存位置';
      }
      if (useSimLocation && savedLat != null && savedLng != null) {
        _pendingSavedPos = false;
        locStatus = '模拟位置';
        _syncFilterToPosition(); // 过滤中心跟随手动坐标（filterFollow 时）
      }
      // 注意：devMode 不持久化，启动始终为干净的演示关闭状态
      // 加载消息
      final msgsJson = p.getString('messages');
      if (msgsJson != null && msgsJson.isNotEmpty) {
        try {
          final list = jsonDecode(msgsJson) as List;
          messages.clear();
          messages.addAll(
            list.map((j) => AprsMsg.fromJson(j as Map<String, dynamic>)),
          );
        } catch (_) {}
      }
      // 加载群聊
      final groupsJson = p.getString('chatGroups');
      if (groupsJson != null && groupsJson.isNotEmpty) {
        try {
          final list = jsonDecode(groupsJson) as List;
          chatGroups.clear();
          chatGroups.addAll(
            list.map((j) => ChatGroup.fromJson(j as Map<String, dynamic>)),
          );
        } catch (_) {}
      }
      // 加载策略地图元素
      final stratJson = p.getString('strategyItems');
      if (stratJson != null && stratJson.isNotEmpty) {
        try {
          final list = jsonDecode(stratJson) as List;
          strategyItems.clear();
          for (final j in list) {
            final it = StrategyItem.fromJson(j as Map<String, dynamic>);
            strategyItems[it.key] = it;
          }
        } catch (_) {}
      }
      // 加载会话已读时间点
      final readJson = p.getString('readAt');
      if (readJson != null && readJson.isNotEmpty) {
        try {
          final map = jsonDecode(readJson) as Map<String, dynamic>;
          _readAt.clear();
          map.forEach((k, v) {
            _readAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
          });
        } catch (_) {}
      }
      // 加载群聊已读时间点
      final groupReadJson = p.getString('groupReadAt');
      if (groupReadJson != null && groupReadJson.isNotEmpty) {
        try {
          final map = jsonDecode(groupReadJson) as Map<String, dynamic>;
          _groupReadAt.clear();
          map.forEach((k, v) {
            _groupReadAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
          });
        } catch (_) {}
      }
      _recalcUnread();
      // 加载本地屏蔽台站
      ignoredStations
        ..clear()
        ..addAll(p.getStringList('ignoredStations') ?? const []);
      // 加载订阅规则与命中记录（坏了就当没有，不影响启动）
      final subRaw = p.getString('subscriptions');
      if (subRaw != null && subRaw.isNotEmpty) {
        final d = decodeSubscriptions(subRaw);
        subscriptions
          ..clear()
          ..addAll(d.rules);
        subHits
          ..clear()
          ..addAll(d.hits);
        _subJson = subRaw;
      }
      await ThemeController.instance.load(p);
      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
      unawaited(_loadStationsSoon(p));
      // 「本机 rigctld」开着就顺手起一份：开关是用户的意图，不该每次开软件
      // 都回来再点一次。起不来只在电台控制页说一句，不影响别的。
      if (rigLocalOn) unawaited(startRigDaemon());
    } catch (_) {
      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
    }
  }

  /// 首帧之后补加载台站：几千条 JSON 解析不再挡启动画面。
  Future<void> _loadStationsSoon(SharedPreferences p) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (_disposed) return;
    await _loadStations(p);
    _autoPruneStations();
    _bumpStationsVersion();
    _notify();
  }

  /// 保存当前设置到本地（重启后保留）。
  ///
  /// 100ms 合并：设置页连着改几项只落一次盘，别每敲一下都写一遍；
  /// 不做更长是因为「改完立刻杀进程」的窗口得小，退出时也会强制 flush。
  void persist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 100), () {
      _persistTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
    _notify();
  }

  /// 保存当前设置并**等到写入调用完成**。
  ///
  /// 与 [persist] 的区别：那个是「调用即返回」的顺手保存，适合 UI 上的每次改动；
  /// 这个可以被 await —— 备份导出前必须用它。SharedPreferences 的 setX 会同步
  /// 更新内存缓存（磁盘写入才是异步的），所以 await 到这里，导出读到的就一定是新值。
  /// 少了这一步，刚改完设置就导出会**静默导出旧值**——比报错难发现得多。
  Future<void> persistNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      await _writePrefs(p);
    } catch (_) {}
  }

  /// [persistNow] 的真正写入口（抽出来是为了让「导出前落盘」与「顺手保存」共用同一份键列表）
  Future<void> _writePrefs(SharedPreferences p) async {
    await p.setString('myCall', myCall);
    await p.setString('mySsid', mySsid);
    await p.setString('mySymbol', mySymbol);
    await p.setString('myComment', myComment);
    await p.setBool('beacon', beaconEnabled);
    await p.setBool('beaconAutoAsked', beaconAutoAsked);
    await p.setBool('dataNoticeAccepted', dataNoticeAccepted);
    await p.setBool('agentNoticeAccepted', agentNoticeAccepted);
    await p.setInt('beaconInterval', beaconInterval);
    await p.setInt('beaconNetInterval', beaconNetInterval);
    _ensureSmartTiers();
    await p.setBool('smartBeaconOn', smartBeaconEnabled);
    await p.setString(
        'smartTiers',
        jsonEncode(smartTiers.map((t) => t.toJson()).toList()));
    await p.setBool('beaconIncludeSpeed', beaconIncludeSpeed);
    await p.setBool('beaconIncludeCourse', beaconIncludeCourse);
    await p.setBool('beaconIncludeBattery', beaconIncludeBattery);
    // 手填的位置报文数据扩展（留空 = 不发）
    //
    // ⚠ 留空时必须**删掉键**，不能只是「跳过写入」：跳过等于把上一次的值
    // 永久留在磁盘上 —— 用户清空输入框、重启后旧值又回来了，看起来就是
    // 「这些附加项一旦设过就删不掉」（用户报的就是这个）。
    // null 在 SharedPreferences 里没有对应类型，所以用 remove 表达
    // 「没有这一项」；[SharedPreferences.remove] 对不存在的键是安全的。
    if (beaconPowerW != null) {
      await p.setDouble('beaconPowerW', beaconPowerW!);
    } else {
      await p.remove('beaconPowerW');
    }
    if (beaconAntennaHeightFt != null) {
      await p.setDouble('beaconAntennaHeightFt', beaconAntennaHeightFt!);
    } else {
      await p.remove('beaconAntennaHeightFt');
    }
    if (beaconGainDb != null) {
      await p.setDouble('beaconGainDb', beaconGainDb!);
    } else {
      await p.remove('beaconGainDb');
    }
    if (beaconAltOverrideM != null) {
      await p.setDouble('beaconAltOverrideM', beaconAltOverrideM!);
    } else {
      await p.remove('beaconAltOverrideM');
    }
    await p.setString('aprsStatusText', aprsStatusText);
    await p.setBool('beaconIncludeHr', beaconIncludeHr);
    await p.setBool('beaconBarDetailed', beaconBarDetailed);
    await p.setBool('trackLogOn', trackLogOn);
    await p.setBool('closeToTray', closeToTray);
    await p.setString('networkSymbol', networkSymbol);
    await p.setBool('extGpsStandby', extGpsStandby);
    await p.setBool('hrAlarmEnabled', hrAlarmEnabled);
    await p.setInt('hrAlarmHigh', hrAlarmHigh);
    await p.setInt('hrAlarmLow', hrAlarmLow);
    await p.setBool('crashDetectEnabled', crashDetectEnabled);
    await p.setString('crashSensitivity', crashSensitivity);
    await p.setString('emergencyTel', emergencyTel);
    await p.setBool('beaconIncludeSteps', beaconIncludeSteps);
    await p.setBool('beaconIncludeSats', beaconIncludeSats);
    await p.setBool('beaconIncludeDeskLoad', beaconIncludeDeskLoad);
    await p.setBool('acceptOtherSsidMsgs', acceptOtherSsidMsgs);
    await p.setBool('msgResend', msgResend);
    await p.setInt('msgResendGapSec', msgResendGapSec);
    await p.setInt('msgResendTimes', msgResendTimes);
    await p.setBool('subsNotify', subsNotify);
    await p.setInt('beaconAmbiguity', beaconAmbiguity);
    await p.setString('notifStyle', notifStyle);
    await p.setString('notifLiveText', notifLiveText);
    await p.setBool('installMarkSent', installMarkSent);
    await p.setInt('stepsBaseline', _stepsBaseline);
    await p.setString('stepsDayKey', _stepsDayKey);
    await p.setInt('stepsCarry', _stepsCarry);
    await p.setInt('stepsToday', stepsToday);
    await p.setBool('beaconIncludeTripMileage', beaconIncludeTripMileage);
    await p.setBool('beaconIncludeTotalMileage', beaconIncludeTotalMileage);
    await p.setDouble('totalMileageKm', totalMileageKm);
    await p.setBool('beaconForceCoarse', beaconForceCoarse);
    await p.setInt('autoStartMode', autoStartMode);
    await p.setString('bleHrId', bleHrId);
    await p.setString('bleHrName', bleHrName);
    await p.setString('garminUrl', garminUrl);
    await p.setString('coordDatum', coordDatum);
    await p.setString('coordFormat', coordFormat);
    await p.setBool('mapCenterCoord', mapCenterCoord);
    await p.setBool('darkMode', darkMode);
    await p.setBool('weatherEnabled', weatherEnabled);
    await p.setBool('noticeBanner', noticeBanner);
    await p.setString('locale', locale);
    await p.setString('themeColor', themeColor);
    await p.setDouble('uiScale', uiScale);
    await p.setString('settingsLayout', settingsLayout);
    await p.setString('uiMaterial', uiMaterial);
    await p.setString('uiLayout', uiLayout);
    await p.setBool('liteMode', liteMode);
    await p.setBool('lightMode', lightMode);
    await p.setStringList('featuresOff', featuresOff.toList()..sort());
    await p.setString('mapType', mapType);
    await p.setBool('tileCacheOn', tileCacheOn);
    await p.setBool('offlineOnly', offlineOnly);
    await p.setString('updateChannel', updateChannel);
    await p.setString('updateChannelsJson', updateChannelsJson);
    await p.setInt('updateChannelsAt', updateChannelsAt);
    await p.setString('updatePkgAction', updatePkgAction);
    await p.setString('updatePkgJson', updatePkgJson);
    await p.setString('updatePkgAsked', updatePkgAsked);
    await p.setString('updatePkgWelcomeSeen', updatePkgWelcomeSeen);
    await p.setString('strongNoticeJson', strongNoticeJson);
    await p.setInt('strongNoticeAt', strongNoticeAt);
    await p.setString('strongNoticeSeen', strongNoticeSeen);
    await p.setString('adifMode', adifMode);
    await p.setBool('adifSubMode', adifSubMode);
    await p.setString('adifBand', adifBand);
    await p.setString('adifFreq', adifFreq);
    await p.setBool('adifStripSsid', adifStripSsid);
    await p.setString('locationMode', locationMode);
    await p.setInt('gpsIntervalSec', gpsIntervalSec);
    await p.setBool('gpsAdaptive', gpsAdaptive);
    await p.setBool('autoPerfMode', autoPerfMode);
    await p.setString('clockModeJson', jsonEncode(clockMode.toJson()));
    await p.setBool('k10AutoFollow', k10AutoFollow);
    await p.setString('k10Mode', k10Mode);
    await p.setBool('k10AutoFeed', k10AutoFeed);
    await p.setInt('k10AutoIntervalSec', k10AutoIntervalSec);
    await p.setBool('powerSave', powerSave);
    await p.setBool('powerSaveNotice', powerSaveNotice);
    await p.setBool('lowBatteryAsk', lowBatteryAsk);
    await p.setString('syncMode', syncMode);
    await p.setString('syncAccount', syncAccount);
    await p.setString('syncPassword', syncPassword);
    await p.setString('syncToken', syncToken);
    await p.setString('syncDeviceId', syncDeviceId);
    await p.setString('syncCall', syncCall);
    await p.setInt('syncMsgAt', syncMsgAt);
    await p.setInt('syncPullAt', syncPullAt);
    await p.setInt('syncTrackAt', syncTrackAt);
    await p.setBool('syncMsgAllDone', syncMsgAllDone);
    await p.setString('syncTrackSig', syncTrackSig);
    await p.setString('syncServerSig', syncServerSig);
    await p.setInt('syncAutoMinutes', syncAutoMinutes);
    await p.setBool('syncMessagesOn', syncMessagesOn);
    await p.setBool('syncTracksOn', syncTracksOn);
    await p.setBool('useSimLocation', useSimLocation);
    await p.setDouble('filterLat', filterLat);
    await p.setDouble('filterLng', filterLng);
    await p.setInt('filterRadius', filterRadius);
    await p.setInt('heatLevel', heatLevel);
    await p.setBool('mapLabelsAlways', mapLabelsAlways);
    await p.setInt('mapRecentHours', mapRecentHours);
    await p.setInt('mapFollowMode', mapFollowMode);
    await p.setString('stationFilterJson', jsonEncode(stationFilter.toJson()));
    await p.setBool('applyFilterToMap', applyFilterToMap);
    await p.setBool('mapOnlyOnAir', mapOnlyOnAir);
    await p.setStringList(
        'mapHiddenTypes', mapHiddenTypes.map((g) => g.name).toList());
    await p.setString('stationSort', stationSort);
    await p.setInt('maxStations', maxStations);
    await p.setInt('maxPackets', maxPackets);
    await p.setStringList('quickTexts', quickTexts);
    await p.setInt('onlineWindowMin', onlineWindowMin);
    await p.setInt('maxTrackPts', maxTrackPts);
    await p.setInt('stationRetentionDays', stationRetentionDays);
    await p.setBool('filterFollow', filterFollow);
    await p.setStringList('receiveCountries', receiveCountries);
    await p.setStringList('guideSeen', guideSeen.toList());
    await p.setStringList('packetSearchHistory', packetSearchHistory);
    // 订阅规则 + 命中记录（合成一条 JSON，省得逐条写键）
    await p.setString(
        'subscriptions', _subJson ?? encodeSubscriptions(subscriptions, subHits));
    await p.setStringList('serverHistory', serverHistory);
    await p.setBool('receiveOthers', receiveOthers);
    await p.setBool('labLandscape', labLandscape);
    await p.setBool('sensorAssist', sensorAssist);
    await p.setBool('oobeDone', oobeDone);
    await p.setString('server', aprs.server);
    await p.setInt('port', aprs.port);
    await p.setString('passcode', aprs.passcode);
    await p.setString('aprsAccount', aprs.account);
    await p.setString('aprsPassword', aprs.password);
    await p.setString('acnPasscode', acnPasscode);
    await p.setString('acnServer', acnServer);
    await p.setInt('acnPort', acnPort);
    await p.setInt('acnHttpPort', acnHttpPort);
    await p.setString('acnAccount', acnAccount);
    await p.setString('acnPassword', acnPassword);
    // Session-only K10 TX routes must not restart on cold boot.
    await p.setString('dataSource', dataSource == srcK10 ? _k10PreviousPos ?? srcAprsIs : dataSource);
    await p.setString('dataSourceMsg', dataSourceMsg == srcK10 ? _k10PreviousMsg ?? srcAprsIs : dataSourceMsg);
    await p.setStringList('posTxExtra', (dataSource == srcK10 ? _k10PreviousExtras ?? <String>[] : posTxExtra).where((s) => s != srcK10).toList());
    await p.setBool('advChannels', advChannels);
    await p.setStringList('enabledSources', enabledSources.where((s) => s != srcK10).toList());
    // 老版本只认这一个开关（它没有 enabledSources）：照当前的启用状态同步
    // 写一份，免得磁盘上留着的旧 true 在下次启动时把已经关掉的链路又补回来。
    await p.setBool('acnOn', acnOn);
    await p.setBool('rigOn', rigOn);
    await p.setString('rigHost', rigHost);
    await p.setInt('rigPort', rigPort);
    await p.setBool('rigKeyTx', rigKeyTx);
    await p.setInt('rigTxFreqHz', rigTxFreqHz);
    await p.setString('rigTxMode', rigTxMode);
    await p.setBool('rigLocalOn', rigLocalOn);
    await p.setBool('rigReuseExisting', rigReuseExisting);
    await p.setInt('rigLocalModel', rigLocalModel);
    await p.setString('rigLocalDevice', rigLocalDevice);
    await p.setInt('rigLocalBaud', rigLocalBaud);
    await p.setString('rigLocalPttType', rigLocalPttType);
    await p.setInt('rigLocalPort', rigLocalPort);
    await p.setBool('onAirOn', onAirOn);
    await p.setString('onAirFreq', onAirFreq);
    await p.setString('onAirMode', onAirMode);
    await p.setString('onAirExtra', onAirExtra);
    await p.setBool('onAirLegacyCompat', onAirLegacyCompat);
    await p.setInt('onAirTtlMinutes', onAirTtlMinutes);
    await p.setInt('onAirMaxKm', onAirMaxKm);
    await p.setBool('satQsoOn', satQsoOn);
    await p.setString('satName', satName);
    await p.setInt('satPassIndex', satPassIndex);
    await p.setString('satTleText', satTleText);
    await p.setStringList('satCustomTles', satCustomTles);
    await p.setString('satSyncedAt', satSyncedAt);
    await p.setBool('satelliteMode', satelliteMode);
    await p.setString('satPath', satPath);
    await p.setString('satTone', satTone);
    await p.setDouble('satUpMhz', satUpMhz);
    await p.setDouble('satDownMhz', satDownMhz);
    await p.setStringList('satFavorites', satFavorites);
    await p.setBool('satAutoDoppler', satAutoDoppler);
    await p.setStringList('miniItems', miniItems);
    await p.setString('miniStyle', miniStyle);
    await p.setBool('igateEnabled', igateEnabled);
    await p.setBool('igateTwoWay', igateTwoWay);
    await p.setBool('igateAllowOwn', igateAllowOwn);
    if (myHasFix && myLat != null && myLng != null) {
      p.setDouble('myLat', myLat!);
      p.setDouble('myLng', myLng!);
    }
    // 保存消息
    final msgsJson = jsonEncode(messages.map((m) => m.toJson()).toList());
    await p.setString('messages', msgsJson);
    // 保存群聊
    final groupsJson = jsonEncode(
      chatGroups.map((g) => g.toJson()).toList(),
    );
    await p.setString('chatGroups', groupsJson);
    // 保存策略地图元素
    final stratJson = jsonEncode(
      strategyItems.values.map((e) => e.toJson()).toList(),
    );
    await p.setString('strategyItems', stratJson);
    // 主题（含用户自建的全部主题与当前激活项）
    await ThemeController.instance.saveTo(p);
  }

  /// 仅保存消息列表到本地
  void _saveMessages() {
    unawaited(_saveMessagesNow());
  }

  /// 消息列表 + 两套已读时间点落盘（可 await，供备份导出前强制刷新）
  Future<void> _saveMessagesNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      final json = jsonEncode(messages.map((m) => m.toJson()).toList());
      p.setString('messages', json);
      final readJson = jsonEncode(
        _readAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      p.setString('readAt', readJson);
      final groupReadJson = jsonEncode(
        _groupReadAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      p.setString('groupReadAt', groupReadJson);
    } catch (_) {}
  }

  /// 初始化官方 APRS 设备识别库：内置快照/本地缓存先行，随后静默拉取官方更新。
  /// 就绪/更新完成后刷新台站版本，让列表设备标签与设备类别筛选生效。
  void _initDeviceDb() {
    AprsDevice.instance.onReady = () {
      if (_disposed) return;
      _bumpStationsVersion();
      _notify();
    };
    unawaited(AprsDevice.instance.ensureLoaded());
  }

  AppState() : stations = <Station>[], messages = <AprsMsg>[] {
    _initDeviceDb();
    // 历史库延后到首帧后打开：单元测试不 pump 帧，就不会去碰 SQLite 插件；
    // App 正常启动时首帧后立刻接回历史。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) unawaited(_initPacketHistory());
    });
    _startPerfGuard();
    // 翻译配置（接口、密钥、语言、每会话偏好）在启动时载入：
    // 消息页可能在用户还没进设置前就要用它（自动翻译）。
    unawaited(TranslateService.instance.load());
    // 智能体配置与聊天历史同样在启动时载入：用户可能一进界面就用它。
    // 载入后**再查一次授权**：load 是异步的，若配置里 enabled=true 而本机未授权，
    // 上面的兜底强制关闭会等这次检查落地（否则可能被"配置晚到"绕过）。
    unawaited(AgentService.instance.load().then((_) {
      if (!_disposed) unawaited(recheckAgentAllow());
    }));
    // 翻译的「我的语言」默认跟随界面语言（见 TranslateService.uiLocale）
    TranslateService.instance.setUiLocale(locale);
    unawaited(ensureMembersLoaded());
    unawaited(AchievementCenter.instance.ensureLoaded());
    _loadPrefs();
    loc.onFix = _onFix;
    loc.onStatus = (s) {
      if (_disposed) return;
      locStatus = s;
      _notify();
    };
    // 通知栏"连接/断开"按钮 → 切换服务器连接
    loc.onToggleConnect = () {
      if (_disposed) return;
      toggleConnect();
    };
    aprs.onLine = (l) => _onAprsLine(l, rf: false, source: srcAprsIs);
    aprs.onDisconnected = () {
      if (_disposed) return;
      _setLinkUp(srcAprsIs, false);
      final manual = _userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostServer,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开连接' : '连接意外断开，8 秒后自动重连',
      );
      _notify();
      _updateNotification();
      // 意外断开自动重连
      if (!_userDisconnected) _scheduleReconnect();
    };
    _wireTnc();
    _wireAudio();
    _wirePkwdwpl();
    _wireBox();
    _wireK10();
    _wireNmeaGps();
    _wireAcnLink();
    // 蓝牙心率带：状态变化只影响 UI 与信标备注，通知一次即可。
    bleHr.onChanged = () {
      if (_disposed) return;
      // **必须把读数同步到 `myHr`**：地图上的心率胶囊、上报横杠上的 ❤、以及信标
      // 备注里的 `HR=` 读的都是 `myHr`；而设置页那张卡直接读 `bleHr.bpm`。
      // 这里如果只 `_notify()`，就会出现「设置页显示已连接、也有读数，**主屏幕却
      // 一直没有心率、信标也不带 HR**」—— 用户实测报的就是这个（同步漏了一处）。
      //
      // 优先级：胸带（BLE）比手表准，所以**它有读数时优先用它**；没有读数且已断开时，
      // 若佳明没在供数据就清空（避免主屏一直显示一个过期读数）。
      final b = bleHr.bpm;
      if (b != null && b > 0) {
        myHr = b;
        myHrAt = DateTime.now();
      } else if (!bleHr.connected && !(garmin.on && garmin.fresh)) {
        myHr = null;
      }
      _checkHrAlarm();
      _checkCrash();
      _notify();
    };
    // 佳明 LiveTrack：每个新点都当作一次「自己」的定位（见 _onGarminPoint）。
    garmin.onPoint = _onGarminPoint;
    garmin.onChanged = () {
      if (_disposed) return;
      _notify();
    };
    // 「分享给 APRSlocus」：佳明 App 把 LiveTrack 链接分享进来 → 存下并直接开跑。
    shareIn.onShared = _onSharedIncoming;
    unawaited(shareIn.ensureInit());
    _simTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (devMode) _simTick();
    });
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      // 外接 GPS 的静默检测（连着但久久没有字节 → 状态转 silent）。
      // 它刻意不自起 Timer：已经在跑的秒 tick 就是天然的心跳。
      nmeaGps.heartbeat();
      _tickK10Beacon();
      // 消息重发：没收到回执的私聊按设定的间隔与次数重试（开关在设置里）。
      _tickMsgResend(DateTime.now());
      // 电台控制：启动后自己连一次，连着时每 3 秒读一次读数。
      _tickRig();
      // 自动定时上报仅在链路可用时进行；未连接不发送（避免误以为在上报）。
      // TNC 模式下还需用户显式开启「射频信标」（见 canAutoBeacon）。
      // 上报判据：**定时到了，或者走够了**（智能信标的距离打点）。
      //   * 定时那条是老行为，保证「哪怕原地不动也定期报个平安」；
      //   * 距离那条专治「走得快时两点之间被拉成直线、拐弯全被抹平」——
      //     走得快就按距离补点，停下来距离不动、自然退回纯定时。
      // 两条都不成立时什么都不做（不空转、不 notify）。
      //
      // myPositionReportable 而不是 myHasFix：后者含「上次保存的位置」，
      // 用它会在**本轮还没拿到定位**时就报一个旧坐标（见 canAutoBeacon 条件③）。
      if (canAutoBeacon && myPositionReportable) {
        final sinceSec =
            DateTime.now().difference(_lastBeacon).inSeconds.toDouble();
        final dueByTime = sinceSec >= beaconIntervalNow;
        final minDistM = beaconMinDistNow;
        final dueByDist = minDistM > 0 && beaconDistMovedM >= minDistM;
        final minTurn = beaconMinTurnNow;
        // 转弯那条额外两道闸（缺一个都会变成「每个点都发」）：
        //   * **行驶中才算**（≥5 km/h）：停着不动时航向本来就是噪声，
        //     而指南针/多普勒在低速下的抖动足以越过 45°；
        //   * **距上次至少 20 秒**：连续发卡弯上 30° 阈值可能几秒就满足一次，
        //     不设最小间隔会把信道刷满 —— 各家智能信标都带速率上限正是这个原因。
        final dueByTurn = minTurn > 0 &&
            sinceSec >= _kTurnMinGapSec &&
            (mySpeed ?? 0) >= _kTurnMinSpeedKmh &&
            beaconTurnDeg >= minTurn;
        if (dueByTime || dueByDist || dueByTurn) _sendBeaconNow();
      }
      // 台站“有效状态”翻转（如超 5 分钟变离线、移动→静止）时才推进版本并通知，
      // 否则不触发任何页面重建；无翻转只刷新秒级 UI（tick）。
      if (_bumpStatusVersionIfChanged()) _notify();
      if (notifLiveUpdates &&
          notifLiveText == 'beacon' &&
          (beaconPhase == BeaconPhase.counting ||
              beaconPhase == BeaconPhase.coarseForced) &&
          beaconSecondsLeft > 0 &&
          beaconSecondsLeft % 5 == 0) {
        _updateNotification();
      }
      // 其余读数（速度 / 海拔 / 心率 / 电量 / 里程 / 未读 / 附近台站）都不是
      // 秒级量，5 秒一次就够。真正的出口是 LocService 的按内容去重：值没变时
      // 那次调用根本不会发通知，所以这里多调几次不构成「反复弹」。
      if (++_notifPollTick >= 5) {
        _notifPollTick = 0;
        if (notifLiveUpdates &&
            notifLiveText != 'default' &&
            notifLiveText != 'beacon') {
          if (notifLiveText == 'batt') {
            // 电量是**异步读**的：先读，读到再刷，否则这一刷永远比读数早一步，
            // 胶囊总是落后一个节拍（30 秒）。
            unawaited(_refreshBattery().then((_) {
              if (!_disposed) _updateNotification();
            }));
          } else {
            _updateNotification();
          }
        }
      }
      _checkStationAchievement();
      // 碰撞/摔倒（issue #26）：它**不能**只挂在定位回调上 —— 事件可能在没开定位、
      // 或定位很慢（静止后系统常常不再给点）的时候发生，而那正是这个功能要管的场景。
      //
      // 每 2 秒拉一次原生快照：`refresh()` 是一次平台通道往返，每秒一次没必要
      // （判据里「静止 12 秒」的粒度本来就粗），而 2 秒足够让告警在十几秒内出来。
      if (crashDetectEnabled) {
        // 没在跑就起一个：碰撞检测不该依赖「用户是否开了定位」
        if (!MotionService.instance.running) {
          unawaited(MotionService.instance.start(motion: true));
        }
        if (++_crashPollTick >= 2) {
          _crashPollTick = 0;
          unawaited(MotionService.instance.refresh().then((_) {
            if (!_disposed) _checkCrash();
          }));
        }
      }
      // 远程限制名单：启动后一次 + 每 30 分钟做一次"到点了没"的廉价判断
      // （真正的网络请求在 recheckBlacklist 里按 6 小时节流）。
      if (_blacklistNext == null || DateTime.now().isAfter(_blacklistNext!)) {
        _blacklistNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckBlacklist());
      }
      // 官网要求的最低版本：同一个节拍（30 分钟一次"到点了没"，真正的拉取按 6 小时节流）。
      if (_minVersionNext == null || DateTime.now().isAfter(_minVersionNext!)) {
        _minVersionNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckMinVersion());
      }
      // 智能体授权名单：同一个节拍（30 分钟一次"到点了没"，真正的拉取按 6 小时节流）。
      if (_agentAllowNext == null || DateTime.now().isAfter(_agentAllowNext!)) {
        _agentAllowNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckAgentAllow());
      }
      // 手机电量：与定位解耦，自己按时间刷（30 秒一次，见 _refreshBattery）。
      // 盒子那边的「APRSLOCUS」页显示它，所以必须保证这个数**不是几小时前的**。
      unawaited(_refreshBattery());
      // 外置 GPS（佳明）与手机 GPS 的启停对齐（issue #21-4）：很便宜，
      // 只在状态翻转时做事，不需要再开一个定时器。
      _syncPhoneGps();
      // 盒子推送：把**手机这侧看到的东西**给盒子（速度/方位/海拔/未读 + 附近台站）。
      // 与"喂位置"是两件事：这个只写盒子的屏幕，不上射频。
      if (boxOn && box.config.pushStatus && box.connected) {
        final now = DateTime.now();
        if (_lastBoxPushApp == null ||
            now.difference(_lastBoxPushApp!).inSeconds >= 5) {
          _lastBoxPushApp = now;
          box.pushApp(
            fix: myHasFix,
            isUp: isUp(srcAprsIs),
            unread: unreadMessages,
            speedKmh: mySpeed,          // km/h（与盒子 APP 命令同一单位）
            courseDeg: myCourse,
            altM: myAlt,                // 米
          );
          // 实时状态（盒子的「APRSLOCUS」仪表盘页）：心率/电量/里程/上报倒计时/
          // 步数/精度/守护。跑步骑车时手机在包里 —— 这些必须不掏手机也能看到。
          box.pushTel(
            hr: myHr,
            bat: _battery >= 0 ? _battery : null,
            tripKm: tripMileageKm,
            odoKm: totalMileageKm,
            nextSec: _boxUploadInSec(),
            ivalSec: beaconIntervalNow,
            steps: stepsToday > 0 ? stepsToday : null,
            accM: myAccuracy > 0 ? myAccuracy : null,
            guard: crashDetectEnabled,
          );
        }
        if (_lastBoxPushNear == null ||
            now.difference(_lastBoxPushNear!).inSeconds >= 15) {
          _lastBoxPushNear = now;
          _pushBoxNearby();
        }
      }
      // 盒子喂位置：每秒看一眼，**15 秒**才真发一次（盒子侧 60 秒内算新鲜）。
      // 开关关着、没定位、没连上时什么都不做（不空转、不 notify）。
      // myPositionReportable：别把「上次保存的位置」当成现在的位置喂给盒子。
      if (boxOn && box.config.feedPos && box.connected && myPositionReportable) {
        final now = DateTime.now();
        if (_lastBoxFeed == null ||
            now.difference(_lastBoxFeed!).inSeconds >= 15) {
          _lastBoxFeed = now;
          box.feedPos(
            lat: myLat!,
            lon: myLng!,
            altM: myAlt,                       // 米（app 与盒子同一单位）
            speedMps: (mySpeed ?? 0) / 3.6,    // app 是 km/h，盒子要 m/s
            courseDeg: myCourse,
          );
        }
      }
      // APRSNETCN 副链路掉线后的重连：到点了就重连一次。
      // 走这条 1 秒 tick 而不是自己的 Timer —— 应用在后台时不该多一个定时器，
      // 副链路也不该抢主链路的 8/16/32/60 秒重连节奏。
      if (acnOn && !acnConnected && !_acnConnecting && !_userDisconnected) {
        final due = _acnRetryAt;
        if (due != null && DateTime.now().isAfter(due)) {
          _acnRetryAt = null;
          unawaited(_connectAcn());
        }
      }
      // 电脑负载（CPU / 内存）：开了才采样，内部自己节流到 60 秒一次。
      // 放在 tick 里而不是信标里：采样要开进程（Windows），不能卡在发送路径上。
      if (beaconIncludeDeskLoad) {
        unawaited(
            DesktopMetrics.refresh(minGap: const Duration(seconds: 60)));
      }
      // 云同步（自动档）：每 5 分钟一轮，跑在秒 tick 上而不是另起定时器
      _syncAutoTick();
      // 每秒刷新：只通知“秒级 UI”（信标倒计时/收包速率），
      // 不再全量 _notify() 重建整个页面树
      tick.value++;
    });
    // 连接保活：APRS-IS 空闲超时约 30s，无发送时发状态帧防止被踢
    _keepaliveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      // TNC（射频）模式下**不发保活帧**：射频频段是全共享资源，
      // 每 15 秒播一次客户端版本号纯属占用信道（且与「信标」语义不同，
      // 会被其他台站当成无意义报文），故仅在 APRS-IS 下生效。
      // 判据是「APRS-IS 是否启用」而不是「发射来源是否射频」：
      // 多选模式下可能是「APRS-IS + TNC」且发射走 TNC，此时 IS 链接
      // 仍然需要保活帧，否则会被服务器踢掉（网关也就跟着断了）。
      if (!aprsIsOn) return;
      if (!connected || _userDisconnected) return;
      // 上次自定义状态帧被吞了：无视发报门槛，立刻重发它（不重复发 CONNECT，
      // 免得又把状态栏顶回 CONNECT 文本）。成功即清除标记。
      final lost = _customStatusLost;
      if (!lost && DateTime.now().difference(_lastTx).inSeconds < 25) return;
      if (lost) {
        final re = _customStatusFrame();
        if (re == null) {
          _customStatusLost = false; // 用户已清空文本，没什么可补的
        } else if (_sendAprs(re)) {
          _customStatusLost = false;
          _lastTx = DateTime.now();
          _updateNotification();
          return;
        } else {
          return; // 仍然发不出去：下个 tick（15s 后）再试
        }
      }
      // 保活：**只发一帧**状态报文 —— 谁有内容发谁：
      final frame = _customStatusFrame();
      if (frame != null) {
        // 写失败（socket 抖动/半开）就记下来：这帧没进链路。下个 tick 由上面的
        // 自愈分支重发，直到成功。
        _customStatusLost = !_sendAprs(frame);
      } else {
        // 没填自定义文本：发内置默认帧保活（与上线那帧同文，见 [_defaultStatusFrame]）。
        _sendAprs(_defaultStatusFrame());
      }
      _lastTx = DateTime.now();
      _updateNotification(); // 定期刷新通知内容（台站数/收包数）
    });
    // 启动后自动获取定位：仅在 OOBE 已完成（非首次）时进行；
    // 首次启动的权限请求移到 OOBE 完成后由 _requestLocationAfterOobe 触发。
    Future.delayed(const Duration(milliseconds: 900), () async {
      if (_disposed) return;
      await _waitInitialized();
      if (!initialized) return; // 加载卡到 30 秒上限：这一轮不自动起定位
      if (!oobeDone) return;
      if (useSimLocation) {
        // 模拟位置不读 GPS，但要**对称地**把保活前台服务拉起来：GPS 模式启动就
        // 有服务在跑，模拟位置若只在「应用坐标」时才起，重启后切后台连接会被冻结、
        // 信标定时器也停摆（用户会以为「模拟位置后台不上报」）。
        await startTracking();
        _updateNotification();
        return;
      }
      for (int i = 0; i < 15; i++) {
        final ok = await startTracking();
        if (ok) break;
        await Future.delayed(const Duration(seconds: 1));
      }
      _updateNotification();
    });
    // 启动后按用户设置自动起步（见 [autoStartMode]）：默认「不做操作」，
    // 用户开过才会真的走到连接 / 上报。比上面那块晚 300ms，免得两条路同时
    // 去推连接状态与前台服务。
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (_disposed) return;
      unawaited(autoStartOnLaunch());
    });
  }

  /// 等 [_loadPrefs] 跑完（`initialized` 转真）。
  ///
  /// 为什么要等而不是睡固定时长：见构造器里「启动自动定位」那段的说明 ——
  /// 固定等待一旦短于真实加载时间，自动定位就静默失效，界面永远停在
  /// 「已保存位置」，只有手动切一次模拟位置再切回来才恢复。
  /// 上限 30 秒：加载卡死时也不能把后面的启动流程挂住。
  Future<void> _waitInitialized() async {
    for (var i = 0; i < 300; i++) {
      if (_disposed || initialized) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// 回到前台时补一次「定位到底起没起」（幂等，很便宜）。
  ///
  /// 起因：启动那条自动定位路径只要有一次没走到（权限弹窗还没答、启动竞态、
  /// 前台服务被系统掐掉），界面就会一直停在「已保存位置」或「定位失败」，
  /// 而**没有任何东西**会自己恢复它 —— 用户只能去「模拟位置」再切回来
  /// （用户报的正是这个）。切回前台是最自然的补一次时机。
  Future<void> ensureLocationRunning() async {
    if (_disposed || !initialized || !oobeDone) return;
    if (useSimLocation) return; // 模拟位置由保活服务兼顾，切换时机另有路径
    if (_phoneGpsPaused) return; // 外置源供位期间手机侧本就该待机
    if (loc.running) {
      // 服务说自己在跑，可能只是 Dart 侧的标记：真被系统掐过时，界面会停在
      // 「已保存位置」而再也没有定位。问一次原生（仅 Android 有这个服务）。
      if (defaultTargetPlatform == TargetPlatform.android &&
          !await loc.serviceAlive()) {
        _log(LogLevel.warn, '定位', '前台服务已不在，回到前台时重新启动');
        loc.stop();
        await startTracking();
      }
      return;
    }
    await startTracking();
  }

  /// OOBE 完成后的定位引导：请求定位权限并启动定位，失败不阻塞（可手动再开）
  Future<void> _requestLocationAfterOobe() async {
    if (_disposed || useSimLocation) return;
    for (int i = 0; i < 6; i++) {
      final ok = await startTracking();
      if (ok) break;
      await Future.delayed(const Duration(seconds: 1));
    }
  }


  /// 判断并触发“是否自动上报位置”的首次询问。
  /// 由主界面在挂载后调用（防连接成功早于界面绑定的竞态漏弹）。
  /// 用户做出选择前不会置位，避免“弹不出来但已标记问过”的永久丢失。
  void maybeAskBeaconAuto() {
    if (_disposed) return;
    if (beaconAutoAsked) return;
    if (!connected) return;
    if (!beaconEnabled) return; // 用户已主动关过自动上报则不打扰
    onAskBeaconAuto?.call();
  }

  /// 用户已在询问弹窗中做出选择后调用（UI 层在选完时调用）
  void beaconAutoAnswered() {
    beaconAutoAsked = true;
    persist();
  }

  /// 切换开发者模式：开启后加载并模拟演示台站/数据包
  void setDevMode(bool v) {
    devMode = v;
    if (v) {
      final demo = makeStations();
      for (final s in demo) {
        if (!stations.any((x) => x.call == s.call)) {
          stations.add(s);
        }
        _demoCalls.add(s.call);
      }
      if (messages.isEmpty) {
        messages.addAll(makeMessages());
      }
    } else {
      stations.removeWhere((s) => _demoCalls.contains(s.call));
      _demoCalls.clear();
    }
    _bumpStationsVersion();
    persist();
    _notify();
  }

  /// 手动「退出应用」前的清理：保存设置、停止定位服务、断开 APRS-IS。
  /// 与 dispose() 的区别：不销毁通知器/控制器（调用后立即退出进程，无需再重建）。
  Future<void> shutdownForExit() async {
    _clearRfSession();
    k10.stopAutoBeacon();
    unawaited(k10.disconnect(manual: false));
    _simTimer?.cancel();
    _tickTimer?.cancel();
    loc.stop();
    aprs.disconnect();
    // 射频链路也要断开（原先只断 APRS-IS）：退出后蓝牙 socket / 串口句柄
    // 应当立即释放，不能等进程被杀 —— BluetoothSocket 不关会占住电台，
    // 下次打开应用重连会失败。
    unawaited(pkwdwpl.disconnect(manual: false));
    unawaited(nmeaGps.disconnect(manual: false));
    unawaited(box.disconnect(manual: false));
    unawaited(tnc.disconnect(manual: false));
    unawaited(audio.disconnect(manual: false));
    // 本机 rigctld 也要停：子进程不会跟着进程一起走，留着就占着串口。
    unawaited(rigDaemon.stop());
    if (_stationsDirty) _saveStations();
    persist();
    // 个人历史台账也要落盘：手动「退出应用」是原生直接结束进程，
    // dispose() **不会被调用** —— 台账的落盘节流是 8 秒，不在这里 flush，
    // 最后一段轨迹就丢了。
    await TrackLogStore.instance.flush();
    // 留出时间让 SharedPreferences / 台站文件写入落盘
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    final timings = _timingsCallback;
    if (timings != null) {
      SchedulerBinding.instance.removeTimingsCallback(timings);
      _timingsCallback = null;
    }
    C.perfMode = false;
    unawaited(packetStore.close());
    _persistTimer?.cancel();
    _persistTimer = null;
    unawaited(persistNow());
    _disposed = true;
    _clearK10Acks();
    _simTimer?.cancel();
    _tickTimer?.cancel();
    _keepaliveTimer?.cancel();
    _stopK10Reconnect();
    _reconnectTimer?.cancel();
    _rxNotifyTimer?.cancel();
    _subSaveTimer?.cancel();
    tick.dispose();
    _stationsCtrl.close();
    loc.stop();
    // 把内存里攒着、还没到节流时间的台账落盘（退出后不丢最后几个点）
    unawaited(TrackLogStore.instance.flush());
    aprs.disconnect();
    acnLink.disconnect();
    // 射频链路也要收尾（原先只释放了 APRS-IS）：
    // pkwdwpl 的传输层持有一个 EventChannel 订阅，不释放会一直挂在平台通道上；
    // TNC 同样有 reader/writer 线程与 socket。
    unawaited(pkwdwpl.disconnect(manual: false));
    nmeaGps.dispose();
    k10.dispose();
    unawaited(box.disconnect(manual: false));
    unawaited(tnc.disconnect(manual: false));
    unawaited(audio.disconnect(manual: false));
    unawaited(rigDaemon.stop());
    // 退出前保存台站列表
    if (_stationsDirty) _saveStations();
    super.dispose();
  }

  int _reconnectAttempt = 0; // 连续失败次数（用于渐进重试）

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    // 渐进式重试：8s → 16s → 32s → 60s 封顶
    final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
    _reconnectAttempt++;
    _reconnectTimer = Timer(Duration(seconds: backoff), () {
      if (_disposed || _userDisconnected) return;
      // 全部连上（或因设备冲突不可能连上）才算不需要重连
      // —— 多选模式下只连上一半也要继续补；但被冲突拦下的链路要跳过，
      //    否则永远达不到「都连上」而变成无限重连。
      if (_allExpectedLinksUp) return;
      _connect(autoRetry: true);
    });
  }

  bool get _canRetryK10 => !_disposed && !_userDisconnected &&
      k10On && k10.config.autoReconnect && !k10.connected &&
      !_permanentlyDown(srcK10);

  void _stopK10Reconnect() {
    _k10ReconnectTimer?.cancel();
    _k10ReconnectTimer = null;
    _k10ReconnectWindow?.cancel();
    _k10ReconnectWindow = null;
  }

  void _startK10Reconnect() {
    if (!_canRetryK10 || _k10ReconnectWindow != null) return;
    final device = k10.device;
    final window = Timer(const Duration(minutes: 2), _stopK10Reconnect);
    _k10ReconnectWindow = window;

    bool eligible() => identical(_k10ReconnectWindow, window) &&
        _canRetryK10 && identical(k10.device, device);

    void schedule(int attempt) {
      if (!identical(_k10ReconnectWindow, window)) return;
      if (!eligible()) {
        _stopK10Reconnect();
        return;
      }
      final seconds = [8, 16, 32][attempt.clamp(0, 2)];
      _k10ReconnectTimer = Timer(Duration(seconds: seconds), () async {
        if (eligible() && !_connectingAll && !k10.connecting) {
          try {
            await _connectK10(allowed: eligible);
          } catch (error) {
            if (eligible()) _log(LogLevel.warn, 'K10', '重连失败：$error');
          }
        }
        schedule(attempt + 1);
      });
    }

    schedule(0);
  }

  /// 把 TNC 链路接入既有报文管线。
  ///
  /// 关键点：TNC 收到的报文直接交给 [_onAprsLine] —— 与 APRS-IS 完全同一条
  /// 解析路径。这样台站上图、消息收发、过滤、成就等逻辑无需为 TNC 再写一套，
  /// 也不会出现两个来源行为不一致的分叉。
  void _wireTnc() {
    tnc.onRawAprsFrame = (frame) => _digiFrame(frame, srcTnc);
    tnc.onSessionEnded = () => _rfSessionEnded(srcTnc);
    tnc.onLine = (l) => _onAprsLine(l, rf: true, source: srcTnc);
    tnc.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcTnc);
      _setLinkUp(srcTnc, false);
      final manual = _userDisconnected;
      // ⚠️ 重连绝不能被「要不要改横幅」的条件挡住。
      //
      // 原写法在这里 `if (!usingTnc && !multiSource) return;` 直接返回，把
      // 后面的 _scheduleReconnect() 一起跳过了 —— 而**默认配置正好命中这个
      // 条件**（只启用 APRS-IS，dataSource=aprsis）。后果是 TNC 链路一旦断开
      // 就**静默地永不重连**：不写日志、不改连接状态、不重连，用户只能看到
      // 「收不到报文了」，而界面上找不到任何线索。
      //
      // 那个条件的本意只是：横幅表达的是「发射来源通不通」，一条非发射来源
      // 断了不必去改横幅。所以它只应该影响日志/状态文案，而不是整个流程。
      final bannerRelevant = usingTnc || multiSource;
      if (bannerRelevant) {
        setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostTnc,
            seconds: 8);
        _log(
          manual ? LogLevel.info : LogLevel.warn,
          '连接',
          manual ? '已手动断开 TNC' : 'TNC 链路断开，稍后自动重连',
        );
      } else if (!manual) {
        // 非发射来源也要留日志：这条链路静默死掉过，日志是唯一能回溯的证据。
        _log(LogLevel.warn, '连接', 'TNC 链路断开（当前不是发射来源），稍后自动重连');
      }
      // 诊断：链路是不是**刚发射完就断**。射频频段上这个相关性很关键 ——
      // 要么是模块在半双工切换时掉线（硬件/供电），要么是写失败后
      // socket 被关闭（此时 lastTxError 会写明原因）。把证据落到日志里，
      // 就不用靠猜「有概率」到底发生在哪一步。
      final ack = tnc.lastTxAckAt;
      if (!manual && ack != null) {
        final gap = DateTime.now().difference(ack);
        if (gap.inSeconds <= 5) {
          _log(LogLevel.warn, '连接',
              '链路在发射后 ${gap.inMilliseconds}ms 断开'
              '（累计发 ${tnc.txFrames} 帧 / 确认写出 ${tnc.txAckedBytes} 字节'
              '${tnc.txErrors > 0 ? ' / 写失败 ${tnc.txErrors} 次' : ''}'
              '${tnc.lastTxError.isEmpty ? '' : ' / 最后错误：${tnc.lastTxError}'}）');
        }
      }
      _notify();
      _updateNotification();
      if (!_userDisconnected && tnc.config.autoReconnect) _scheduleReconnect();
    };
    // TNC 的接收计数/状态由 TncLink 自行维护（rxFrames/txFrames），
    // 这里只做 UI 节流刷新，避免每个字节都全量重建页面。
    tnc.onStateChanged = () {
      if (_disposed) return;
      if (usingTnc) _notifyRx();
    };
  }

  // ─── 网关（iGate）───

  /// RF → IS：把射频上收到的报文送上 APRS-IS。
  ///
  /// 判据与改写都在 [Igate] 里（纯函数、有测试），这里只负责
  /// 「取条件 → 去重 → 发送 → 计账」。**去重是必须的**：同一帧会经不同
  /// 中继路径多次到达，不去重会让互联网上出现多条一模一样的报文。
  bool _gateRfToIs(String line, {String? source}) {
    if (_disposed || !igateRfUp) return false;
    igateRfSeen++;
    if (!igateEnabled || !isUp(srcAprsIs) ||
        !hasConsent(ConsentScope.igate) || !hasConsent(ConsentScope.rf)) {
      return false;
    }
    if (!_igateIsVerified || passcodeInvalid) {
      igateLastRfReject = 'is-unverified';
      return false;
    }
    final d = Igate.toIs(
      tnc2: line,
      myFullCall: myFullCall,
      allowOwn: igateAllowOwn,
    );
    if (!d.ok) {
      igateLastRfReject = d.reason;
      // 环路相关的拒绝要留痕：如果日志里频繁出现 from-is / has-q-construct，
      // 说明有人在射频上重放互联网报文，值得用户知道
      if (d.reason == 'from-is' || d.reason == 'has-q-construct') {
        if (igateBlocked++ % 20 == 1) {
          _log(LogLevel.debug, '网关', '拒绝转递（${d.reason}）：${_trunc(line)}');
        }
      } else if (d.reason == 'own-packet') {
        // 这条单独计数并**第一次就记日志**：它是「电台自己的信标上不了网」
        // 的唯一软件原因。原先它和 malformed 挤在同一个 `% 50 == 1` 的
        // debug 节流里，用户实际根本看不到 —— 排查时只能靠猜。
        igateOwnDropped++;
        if (igateOwnDropped == 1 || igateOwnDropped % 10 == 0) {
          _log(
            LogLevel.warn,
            '网关',
            '未转递（own-packet）· 源呼号等于本机呼号 $myFullCall，'
            '射频已收 $igateRfSeen 条：${_trunc(line)}',
          );
        }
      } else if (_igateRejectLog++ % 50 == 1) {
        _log(LogLevel.debug, '网关',
            '未转递（${d.reason}）· 射频已收 $igateRfSeen 条：${_trunc(line)}');
      }
      return false;
    }
    final out = Igate.toIsLine(
      tnc2: line,
      myFullCall: myFullCall,
      twoWay: igateTwoWay && rfRelayReady && source == rfRelaySource,
    );
    if (out == null) return false;
    final key = Igate.dedupeKey(out);
    if (!_igateDedupe.accept(key, window: Igate.dedupeWindow)) {
      igateDupDropped++;
      return false;
    }
    if (!_sendAprs(out)) {
      _igateDedupe.forget(key);
      igateLastRfReject = 'send-failed';
      return false;
    }
    igateLastRfReject = '';
    igateGated++;
    _lastTx = DateTime.now();
    if (_packetsGatedLog++ % 10 == 1) {
      _log(LogLevel.info, '网关', '已转递 $igateGated 条 → APRS-IS');
    }
    return true;
  }

  /// 累计被拒的 RF→IS 转递数（含环路拒收），仅用于日志节流与诊断
  int igateBlocked = 0;
  int _packetsGatedLog = 0;

  /// RF→IS 的「未转递」日志节流计数（与 IS→RF 的 [_gateRejectLog] 分开：
  /// 合用一个的话，两个方向的报文会互相抢节流额度）
  int _igateRejectLog = 0;

  /// IS → RF：把 APRS-IS 上发往「刚在射频上听到过」的台站的消息送到射频。
  ///
  /// **会真实发射**，所以需要 [igateTwoWay] 显式打开。只转点对点消息
  /// （位置/天气等广播报文转了只会占满信道，判据见 [Igate.toRf]）。
  /// 最近一次 IS→RF 未转递的原因（供界面显示，避免「静默不工作」）
  String igateLastReject = '';

  /// 「射频听到过」的台站数（界面用来判断 heard 列表是否为空）
  int get igateHeardCount => _heardActive().length;

  /// 「听到过」集合缓存。
  ///
  /// 追加 `t/m` 之后会收到**全球**消息，如果每来一条就重建一次
  /// 「听到过」集合（`HeardList.active()` 是 O(n)），流量大时纯属浪费。
  /// 这里按秒缓存：1 秒的滞后对「最近听到过」的语义毫无影响。
  Set<String> _heardCache = {};
  DateTime _heardCacheAt = DateTime.fromMillisecondsSinceEpoch(0);

  Set<String> _heardActive() {
    final now = DateTime.now();
    if (now.difference(_heardCacheAt).inMilliseconds > 1000) {
      _heardCache = _heard.active();
      _heardCacheAt = now;
    }
    return _heardCache;
  }

  void _gateIsToRf(String line) {
    if (!igateEnabled || !igateTwoWay || !_igateIsVerified || passcodeInvalid ||
        !hasConsent(ConsentScope.igate)) return;
    final source = rfRelaySource;
    if (!rfRelayReady) {
      igateLastReject = 'no-rf-link';
      return;
    }
    _gatePacket(line, source);
  }

  /// 记录射频上听到的台站（IS→RF 转递的依据）
  void _noteHeard(String line, [String? source]) {
    final gt = line.indexOf('>');
    if (gt <= 0) return;
    final call = line.substring(0, gt).trim();
    _heard.heard(call);
    final internetGate = Igate.internetThirdParty(line) || Igate.directInternet(line);
    if (internetGate) _internetHeard.heard(call);
    // Conservative local coverage: direct or at most one used RF hop.
    if (!internetGate && Igate.rfHops(line) <= 1 && source != null &&
        RfRelay.validCall(call.toUpperCase())) {
      (_rfHeard[source] ??= HeardList(ttl: const Duration(minutes: 30)))
          .heard(call);
    }
    // 立刻反映到缓存：否则「刚听到就有一条发给它的消息」会因为缓存
    // 还是旧的而被判成 addressee-not-heard
    _heardCache = {..._heardCache, call.toUpperCase()};
    _heardCacheAt = DateTime.now();
  }

  /// 开关网关
  void setIgateEnabled(bool v) {
    // 网关往射频转就是代表他人在发射 → 先过单独同意（附件一第三项，
    // 并同时需要第二项「射频发射」）。
    if (v && !ensureIgateConsent(() => setIgateEnabled(true))) return;
    igateEnabled = v;
    if (!v) _rfEpoch++;
    if (!v) igateTwoWay = false; // 网关关了就不该还留着「往射频转」的开关
    if (v) {
      // 三种「开了也白开」的情形要分开说：只报「没勾选」是不够的 ——
      // 勾了但链路没连上（线速不对 / 设备没开机 / IS 掉线）同样转不了，
      // 而那时的界面与日志与「已正常工作」完全一样（统计一直是 0）。
      if (!igateReady) {
        _log(LogLevel.warn, '网关',
            '未启用射频来源（TNC / 音频），网关没有可转递的射频链路');
      } else if (!igateRfUp) {
        _log(LogLevel.warn, '网关',
            '射频来源已勾选但链路未连上（TNC / 音频），网关暂时转递不了任何报文');
      }
      if (!aprsIsOn) {
        _log(LogLevel.warn, '网关', '未启用 APRS-IS，网关没有可转递的目标网络');
      } else if (!isUp(srcAprsIs)) {
        _log(LogLevel.warn, '网关',
            'APRS-IS 未连上，网关暂时没有可转递的目标网络');
      }
      if (igateActive) {
        _log(LogLevel.info, '网关', '网关条件已齐：射频接收 → APRS-IS 开始转递');
      }
      _igateDedupe.clear();
      _heard.clear();
    }
    _log(LogLevel.info, '网关', v ? '已启用网关' : '已停用网关');
    persist();
    _notify();
    _updateNotification();
    _refreshFilter();
  }

  /// 开关双向网关（IS→RF，会真实发射）
  void setIgateTwoWay(bool v) {
    if (v && !ensureIgateConsent(() => setIgateTwoWay(true))) return;
    igateTwoWay = v;
    if (!v) _rfEpoch++;
    if (v && !igateEnabled) igateEnabled = true;
    _log(LogLevel.info, '网关',
        v ? '已启用双向网关（会向射频转递消息）' : '已关闭双向网关（仅 RF→IS）');
    persist();
    _notify();
    _updateNotification();
    // 过滤器跟着变了（双向网关会追加 t/m）→ 必须让服务器重新下发，
    // 否则用户得自己想到「手动重连一次」才能真正生效。
    _refreshFilter();
  }

  /// 打开/关闭「允许本机呼号的射频报文上传」。
  ///
  /// 不涉及发射、也不改 APRS-IS 过滤器，所以不需要重连；下一次收到的
  /// 报文立刻按新规则判定。
  void setIgateAllowOwn(bool v) {
    if (igateAllowOwn == v) return;
    igateAllowOwn = v;
    _log(
      LogLevel.info,
      '网关',
      v
          ? '已允许源呼号为本机呼号（$myFullCall）的射频报文上传 APRS-IS'
          : '已恢复：源呼号等于本机呼号的射频报文不再上传（own-packet）',
    );
    persist();
    _notify();
    _updateNotification();
  }

  /// 清空网关统计
  void resetIgateStats() {
    igateGated = 0;
    igateToRf = 0;
    igateDupDropped = 0;
    igateRfSeen = 0;
    igateBlocked = 0;
    igateOwnDropped = 0;
    igateLastReject = '';
    igateLastRfReject = '';
    _igateDedupe.clear();
    _notify();
  }

  /// 把音频链路接入既有报文管线（与 [_wireTnc] 同一套做法）。
  ///
  /// 关键点同 TNC：音频解出的报文直接交给 [_onAprsLine]，三个数据来源
  /// 共用同一条解析路径，因此不会出现「音频模式下台站不上图」这类分叉。
  void _wireAudio() {
    audio.onRawAprsFrame = (frame) => _digiFrame(frame, srcAudio);
    audio.onSessionEnded = () => _rfSessionEnded(srcAudio);
    audio.onLine = (l) => _onAprsLine(l, rf: true, source: srcAudio);
    audio.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcAudio);
      _setLinkUp(srcAudio, false);
      if (!usingAudio && !multiSource) return;
      final manual = _userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostAudio,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开音频链路' : '音频采集被中断，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && audio.config.autoReconnect) _scheduleReconnect();
    };
    // 接收计数/电平由 AudioLink 自行维护，这里只做 UI 节流刷新
    audio.onStateChanged = () {
      if (_disposed) return;
      if (usingAudio) _notifyRx();
    };
    audio.onTxKey = _rigKeyForTx;
    audio.onTxUnkey = _rigUnkey;
  }

  /// 把 PKWDWPL 链路接入既有台站管线。
  ///
  /// 与 TNC/音频的**根本差别**：那些链路解出来的是 APRS 报文（TNC2 文本），
  /// 所以能直接丢给 `_onAprsLine` 共用整套解析；而 PKWDWPL 是 Kenwood 自己的
  /// NMEA 语句，字段与 APRS 报文不同构，所以这里把它**转成 `ParsedPos`** 后
  /// 走同一个 `_upsertStation` —— 台站上图、筛选、台账、成就全部共用，
  /// 不会出现「另一个来源的台站不上图」这类分叉。
  ///
  /// 只收不发：本函数里没有任何 `_sendVia` 调用，且 [AppState.dataSource]
  /// 永远不会是 pkwdwpl（见 [canTransmit]）。
  /// 盒子链路的接线。
  ///
  /// 与 PKWDWPL 的差别只有一处：**它不参与收报文**（没有 onFix），
  /// 所以只需要「掉线 → 排重连」「有变化 → 刷新界面」两件事。
  void _wireBox() {
    box.onClosed = () {
      _setLinkUp(srcBox, false);
      if (!_userDisconnected && box.config.autoReconnect) {
        _scheduleReconnectIfNeeded();
      }
    };
    box.onStateChanged = () {
      if (boxOn) _notifyRx();
    };
    box.onEvent = (kind, text) {
      // 事件原文已经进盒子自己的日志；这里只把**错误**升到应用日志 ——
      // 那才是需要跨页面看到的（例如 ERR not-logged-in beacon-not-sent）。
      if (kind == 'ERR') _log(LogLevel.warn, '盒子', 'ERR $text');
    };
  }

  /// K10 Pro 只读链路的接线：报文直接进 APRS 解析管线。
  ///
  /// `rf: true` 让「台站已听到」、RF→IS 网关等逻辑与 TNC 完全一致；
  /// `_rxSource` 只用于日志归属，不会把 K10 当成可发射来源。
  void _wireK10() {
    k10.onRawAprsFrame = (frame) => _digiFrame(frame, srcK10);
    k10.onSessionEnded = () => _rfSessionEnded(srcK10);
    k10.onLine = (line) {
      if (_disposed) return;
      _onAprsLine(line, rf: true, source: srcK10);
    };
    k10.onTextLine = (line) {
      if (_disposed) return;
      _onAprsLine(line, rf: false, source: srcK10);
    };
    k10.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcK10);
      _setLinkUp(srcK10, false);
      final retry = _canRetryK10;
      _log(
        _userDisconnected ? LogLevel.info : LogLevel.warn,
        'K10',
        retry ? 'K10 Pro 链路断开，稍后自动重连' : 'K10 Pro 链路断开',
      );
      _notify();
      _updateNotification();
      if (retry) _startK10Reconnect();
    };
    k10.onStateChanged = () {
      if (_disposed) return;
      if (usingK10) _refreshConnected();
      if (k10On) _notifyRx();
    };
  }

  void _wirePkwdwpl() {
    pkwdwpl.onFix = (fix) {
      if (_disposed) return;
      _onPkwdwplFix(fix);
    };
    pkwdwpl.onClosed = () {
      if (_disposed) return;
      _setLinkUp(srcPkwdwpl, false);
      // PKWDWPL 从不参与发射，所以它断了不影响「发射来源」是否可用：
      // 不要在这里改 connStatus，否则会把 TNC/APRS-IS 的正常状态盖掉。
      final manual = _userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开航点链路' : '航点链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && pkwdwpl.config.autoReconnect) {
        // 用 IfNeeded 而不是直接重连：因**设备冲突**被主动断开时不该再排程重连
        // —— 它永远连不上，只会反复写「稍后自动重连」的日志骗人。
        _scheduleReconnectIfNeeded();
      }
    };
    pkwdwpl.onStateChanged = () {
      if (_disposed) return;
      if (pkwdwplOn) _notifyRx();
    };
  }

  /// 外接 GPS 链路的接线。
  ///
  /// 与其它链路最大的不同：**它不进台站管线**（没有 `_upsertStation`）。
  /// 它供的是「我的位置」，所以只在 [_onNmeaGpsFix] 里处理。
  void _wireNmeaGps() {
    nmeaGps.onFix = (fix) {
      if (_disposed) return;
      _onNmeaGpsFix(fix);
    };
    nmeaGps.onClosed = () {
      if (_disposed) return;
      _setLinkUp(srcNmeaGps, false);
      // 只读链路与 PKWDWPL 同理：断了不改 ConnPhase，
      // 否则会把「发射来源」的正常状态文案盖掉。
      final manual = _userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开外接 GPS 链路' : '外接 GPS 链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && nmeaGps.config.autoReconnect) {
        _scheduleReconnectIfNeeded();
      }
    };
    nmeaGps.onStateChanged = () {
      if (_disposed) return;
      if (nmeaGpsOn) _notifyRx();
    };
  }

  /// 外接 GPS 的一条定位 → 「我」的位置。
  ///
  /// 与佳明走同一个 [_ingestExternalFix]（轨迹/台账/里程/过滤中心都在那里），
  /// 差别只在本函数提供的三个来源字段（海拔/速度航向/精度）。
  void _onNmeaGpsFix(NmeaFix fix) {
    final prev = _lastNmeaFix;
    _lastNmeaFix = fix;
    final first = _ingestExternalFix(
      fix.lat,
      fix.lng,
      status: '外接 GPS（蓝牙）',
      altM: fix.altM,
      speedKmh: fix.speedKmh,
      courseDeg: fix.courseDeg,
      // 模组只发 GGA/GLL 时没有航向 → 用前后两点算（见 _ingestExternalFix）
      prevLat: prev?.lat,
      prevLng: prev?.lng,
      // 精度由 HDOP 估算（见 NmeaFix.accuracyM）；没有 HDOP 时是 null → 0 = 未知
      accuracyM: fix.accuracyM ?? 0,
      // 卫星数：模组 GGA 里的「参与定位的颗数」（不发 GGA 的模组就是 null）
      satellites: fix.satellites,
    );
    // 日志只打两次：本进程首个点、以及**每次连接的首条定位** ——
    // 每条都打会把日志页刷满（模组每秒 1~10 条），而这两条才是排查时真正要看的。
    if (first || nmeaGps.fixes == 1) {
      _log(
        LogLevel.info,
        '外接 GPS',
        '收到定位：${fix.lat.toStringAsFixed(5)}, '
            '${fix.lng.toStringAsFixed(5)}'
            '${fix.satellites == null ? '' : ' · ${fix.satellites} 颗星'}'
            '${fix.accuracyM == null ? '' : ' · ±${fix.accuracyM!.toStringAsFixed(0)}m'}',
      );
    }
  }

  /// 一条 `$PKWDWPL` 语句 → 台站 + 报文记录。
  void _onPkwdwplFix(PkwdwplFix fix) {
    final p = ParsedPos(
      lat: fix.latitude,
      lng: fix.longitude,
      symbol: fix.symbolCode,
      symbolTable: fix.symbolTable,
      comment: fix.comment,
      course: fix.courseDegrees,
      alt: fix.altitudeMeters,
      format: 'pkwdwpl',
    );
    _upsertStation(
      fix.callsign,
      p,
      // raw 原样存：详情页要能看到原始 NMEA 语句（排查电台输出格式用）
      raw: fix.raw,
      path: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      toCall: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      via: srcPkwdwpl,
    );
    _pushPacket(Packet(
      fix.raw,
      fix.callsign,
      'WPL',
      'position',
      DateTime.now(),
      source: srcPkwdwpl,
      info: '${fix.latitude.toStringAsFixed(4)}, '
          '${fix.longitude.toStringAsFixed(4)}'
          '${fix.courseDegrees == null ? '' : ' · ${fix.courseDegrees!.toStringAsFixed(0)}°'}'
          '${fix.checksumValid ? '' : ' · 校验不符'}',
    ));
    // 航点 → 网关：与 TNC/音频同一条 RF→IS 路径（q 构造、去重、本机呼号
    // 规则都照旧）。只发原始坐标与符号，不追加网关备注。
    if (fix.statusValid && igateEnabled) {
      final key = '${fix.callsign}|${fix.latitude.toStringAsFixed(5)}|'
          '${fix.longitude.toStringAsFixed(5)}';
      if (!_gatedWaypoints.contains(key)) {
        final line = Igate.waypointTnc2(
          callsign: fix.callsign,
          lat: fix.latitude,
          lng: fix.longitude,
          symbolTable: fix.symbolTable,
          symbolCode: fix.symbolCode,
        );
        if (line != null && _gateRfToIs(line)) {
          if (_gatedWaypoints.length > 2000) _gatedWaypoints.clear();
          _gatedWaypoints.add(key);
        }
      }
    }
    if (!fix.statusValid) {
      _log(LogLevel.debug, '航点', '${fix.callsign} 状态为 V（GPS 未定位）');
    }
    _notify();
  }

  /// 当前来源是否已打开「射频信标」。
  ///
  /// APRS-IS 无此概念（恒为 true）；TNC / 音频各自独立配置 —— 声卡接手持台
  /// 与蓝牙接车台的中继策略、发射许可常常不同，共用一个开关会互相干扰。
  bool get rfBeaconEnabled => usingK10 ? k10GlobalTxReady :
      (!usingRf || (usingTnc ? tnc.config.rfBeacon : audio.config.rfBeacon));

  /// 射频来源下「信标开着、但射频信标没开」——即倒计时不会走动、也不会发射。
  ///
  /// 单独抽出来是因为三个界面（设置页/地图胶囊/沉浸页）都要用它来决定
  /// 「显示倒计时还是显示原因 + 开启入口」；各写一遍必然漂移。
  bool get beaconNeedsRfEnable => beaconEnabled && usingRf && !rfBeaconEnabled;

  /// 打开当前来源的「射频信标」。供「倒计时不动」的提示条一键修复用。
  ///
  /// 刻意做成**显式动作**而不是收到定位就自动打开：射频发射需要持照操作，
  /// 必须由用户点这一下才算知情同意（见 canAutoBeacon 的注释）。
  Future<void> enableRfBeacon() async {
    // 射频发射（附件一第二项）：没同意就先签，签完再打开。
    if (!ensureRfConsent(() => unawaited(enableRfBeacon()))) return;
    if (usingTnc) {
      tnc.config.rfBeacon = true;
      await tnc.persistConfig();
    } else if (usingAudio) {
      audio.config.rfBeacon = true;
      await audio.save();
    }
    _log(LogLevel.info, '信标', '已打开射频信标（${_sourceName(dataSource)}）');
    _notify();
    _updateNotification();
  }

  /// 一键切换「自动上报」总开关（地图状态栏 / 我的面板 / 沉浸页共用）。
  ///
  /// 打开时若卡在**射频信标**这一关（[beaconNeedsRfEnable]），顺手把它一起
  /// 打开 —— 否则用户点了「开启」却因为射频信标没开而什么都不发，正是
  /// 「点了没反应」的老毛病。返回实际发生了什么，供界面如实提示。
  ///
  /// **不动**智能分档 / 距离 / 转弯这些细节开关：那些是「怎么发」，由设置页管；
  /// 这里只回答「发不发」。手动「立即上报」不经过本方法（永远是独立动作）。
  Future<AutoReportResult> toggleAutoReport() async {
    if (beaconEnabled) {
      setBeaconEnabled(false);
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    // 打开前先过单独同意：没签就弹同意书，勾完再接着把开关真的打开。
    if (!ensureConsent(beaconConsentScopes,
        then: () => unawaited(toggleAutoReport()))) {
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    setBeaconEnabled(true);
    final needRf = beaconNeedsRfEnable;
    if (needRf) await enableRfBeacon();
    // 刚打开自动上报时，如果已经有本轮定位，立刻补发一次让用户马上在地图上
    // 看到自己（否则要干等一个间隔）。没有本轮定位则由上报闸挡住，不误发。
    if (myPositionReportable) sendBeacon();
    return AutoReportResult(on: true, rfEnabled: needRf);
  }

  /// 是否允许**自动**周期上报。
  ///
  /// 「会不会真的自动发出去」只有这一个出口 —— 散在两处必然漂移（见
  /// [beaconPhase] 的注释）。缺一不可的条件：
  ///
  ///   ① 链路可用（[connected]）；
  ///   ② 信标开着（[beaconEnabled]）；
  ///   ③ **本轮已重新拿到定位**（[myPositionReportable]）；
  ///   ④ **本次连接已由用户确认「开始上报」**（[beaconArmed]）；
  ///   ⑤ **当前定位不是粗定位**（[myFixCoarse]）；
  ///   ⑥ 射频来源（TNC/音频）还需用户显式开启「射频信标」。
  ///
  /// ── 条件 ④：为什么连上还不算数（本次改动）──
  ///
  /// 用户要求：无论用哪种方式定位，连上服务器后**都不要自动上报**，必须由用户
  /// 手动点一下「开始上报」、确认坐标有效之后才开始。否则一连上就抢在用户看清
  /// 坐标之前把位置发出去。它每次连接都会复位（见 [_setLinkUp]）。
  ///
  /// ── 条件 ③：为什么「有位置」还不够（本次改动）──
  ///
  /// 系统（GPS 或网络）**每次启动都会把上一次的位置默认交回来**，磁盘上还存着
  /// 上次的 myLat/myLng。于是「定位根本没开」时 [myHasFix] 就已经是 true、坐标
  /// 是旧的 —— 拿它上报，等于在没有任何新定位的情况下向全网宣告一个错位置
  /// （用户报的正是这个）。所以必须等**重新获取到位置**才允许上报；旧的保存位置
  /// 只用于显示、不发出去。
  ///
  /// ── 为什么粗定位（网络/基站/被动）不自动上报（v1.6.163）──
  ///
  /// 自动上报是「我在这里」的公开宣告，而粗点常年偏几百米、还会原地漂 ——
  /// 报出去的是个错坐标，收端（igate / 其他台站）看到的是一条乱跳的轨迹。
  /// 网络定位从此只用来「在地图上给个大概位置」，不进入信道；GPS 一回来
  /// 就自动恢复（倒计时按 [_lastBeacon] 算，所以那一刻会立刻补报一次）。
  /// **手动「立即上报」不受影响**：那是用户的显式动作，知情且即时
  /// （但仍受条件 ③ 约束 —— 用户点的是「上报**现在**的位置」，而当前还没有
  /// 本轮定位时那个位置就是错的，见 [_sendBeaconNow]）。
  ///
  /// 唯一的例外是 [beaconForceCoarse]：用户明确选择了「就要发网络定位」
  /// （没有 GPS 的设备）时才放开条件 ⑤ —— 它是**用户自己的决定**，
  /// 而不是代码替他默认。它**不**放开条件 ③/④：强制的是「网络点也发」，
  /// 不是「没有新定位也发」，也不是「不用确认就发」。
  bool get canAutoBeacon => connected &&
      beaconEnabled &&
      myPositionReportable &&
      beaconArmed &&
      // 单独同意（用户协议 V2.0 附件一）：撤回任意一项就变假，
      // 与发送口子里的那道闸同一个判据。
      consentSatisfied &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network') &&
      rfBeaconEnabled;

  /// 连接**所有已启用**来源（多选）。
  ///
  /// 顺序 await 而不是并发：蓝牙与音频都会占用有限的系统资源，
  /// 并发发起时先成功的那条容易被后一条的初始化打断；
  /// 顺序连接虽然慢一点，但每条的成败都能单独判定与重试。
  Future<void> _connect({bool autoRetry = false}) async {
    // 重入保护：重连定时器、手动点连接、切来源可能在同一瞬间发起，
    // 两次连接会互相拆掉对方刚建好的链路（表现为「刚连上就断」）。
    if (_connectingAll) return;
    _connectingAll = true;
    try {
      // 只连**当前没连着**的链路。
      //
      // 这一步是防「反复重建」的关键闸门：重连定时器按「还有链路没上」触发，
      // 但真正要重试的只是那条掉线的链路，已连上的不应当被拆掉重连。
      //
      // 注意这里**不**用 `_permanentlyDown` 做跳过 —— 那个只用来决定
      // 「要不要再排重连」（见 [_allExpectedLinksUp]）。若在这里也跳过，
      // _connectPkwdwpl 里那段「记录 device-in-use 错误」的代码就永远
      // 到不了，用户点连接会没任何反馈。它的代价只是几个提前 return，
      // 不会造成空转。
      if (aprsIsOn && !isUp(srcAprsIs)) await _connectAprsIs();
      if (acnOn && !acnConnected) await _connectAcn();
      if (tncOn && !isUp(srcTnc)) await _connectTnc();
      if (audioOn && !isUp(srcAudio)) await _connectAudio();
      if (pkwdwplOn && !isUp(srcPkwdwpl)) await _connectPkwdwpl();
      if (nmeaGpsOn && !isUp(srcNmeaGps)) await _connectNmeaGps();
      if (boxOn && !box.connected) await _connectBox();
      if (!autoRetry && k10On && !k10.connected) await _connectK10();
    } finally {
      _connectingAll = false;
    }
  }

  bool _connectingAll = false;

  /// 把 APRSNETCN 副链路的报文接进同一条解析管线。
  ///
  /// 与 TNC 的做法一样：不另写一套解析，只多传一个 `fromAcn`，让台站标记成
  /// 「来源 APRSNETCN」、并且**不做网关转递**（两条链路可能收到同一条报文，
  /// 都转一遍就是重复占用射频时隙）。
  ///
  /// 副链路上的 `logresp` 不能进主链路那套状态：两条链路各有自己的 passcode，
  /// 拿副链路的 unverified 去把主横幅变黄是错的。
  void _wireAcnLink() {
    acnLink.onLine =
        (l) => _onAprsLine(l, rf: false, source: srcAcn, fromAcn: true);
    acnLink.onDisconnected = () {
      if (_disposed) return;
      _setLinkUp(srcAcn, false);
      acnLogin = null;
      _log(LogLevel.warn, 'APRSNETCN', '链路断开，稍后自动重连');
      _scheduleAcnRetry();
      _notify();
    };
  }

  /// 连 APRSNETCN 的第二条链路。
  ///
  /// 副链路不需要账号口令：服务器在 compat 模式下只按 passcode 判定能否发，
  /// 收报文不需要验证。填了账号口令就随登录行发 `auth`，换一个 verified。
  Future<void> _connectAcn() async {
    // Web 上没有 TCP，副链路连的是一台只有明文 14580 的服务器，重试也只是
    // 每 8 秒刷一条失败日志（设置页在 Web 上不显示这个开关）。
    if (kIsWeb) return;
    if (!acnOn || acnConnected || _acnConnecting || _disposed) return;
    if (_userDisconnected) return;
    final host = acnServer.trim();
    if (host.isEmpty || acnPort <= 0) {
      if (!_acnConfWarned) {
        _acnConfWarned = true;
        _log(LogLevel.error, 'APRSNETCN', '没有填服务器地址，先填好再连');
        _notify();
      }
      return;
    }
    _acnConfWarned = false;
    _acnConnecting = true;
    acnLogin = null;
    _log(LogLevel.info, 'APRSNETCN', '正在连接 $host:$acnPort…');
    _notify();
    acnLink.server = host;
    acnLink.port = acnPort;
    acnLink.callsign = myFullCall;
    acnLink.passcode =
        acnPasscode.trim().isEmpty ? aprs.passcode : acnPasscode.trim();
    acnLink.account = acnAccount.trim();
    acnLink.password = acnPassword;
    // 与 APRS-IS 同一套过滤规则（用户：「netcn 的过滤规则与 aprsis 共同」）。
    acnLink.filter = filterString;
    // 与 APRS-IS 一样：注册帧的正文先算好，连上就立刻发（这条链路上它是单独一帧）。
    final markText = await _installMarkPreview();
    final ok = await acnLink.connect();
    _acnConnecting = false;
    _setLinkUp(srcAcn, ok);
    if (ok) {
      _acnAttempt = 0;
      _acnRetryAt = null;
      _log(LogLevel.info, 'APRSNETCN', '第二条链路已连接');
      // 装好后第一次连上 APRSNETCN 也算「第一次连到 APRS 服务器」：单独发一帧
      // 注册帧。这条链路平时不发 CONNECT 帧，注册帧就是这条链路上唯一的那一帧。
      if (markText != null &&
          acnLink.send('$myFullCall>APALOC,TCPIP*:>$markText')) {
        _commitInstallMark(markText);
      }
      // 24 小时台站不在连上时拉：那要再发一次 HTTP 请求，还要把账号口令再发
      // 一遍，等用户点了设置页的「立即同步」才做这件事。
    } else {
      _log(LogLevel.error, 'APRSNETCN', '连接失败，稍后重试');
      _scheduleAcnRetry();
    }
    _notify();
  }

  /// 排一次副链路重连（渐进：8s → 16s → 32s → 60s 封顶）。
  ///
  /// 用 1 秒 tick 里的 [DateTime] 判断，不另起 Timer：副链路掉了不该抢主链路的
  /// 重连节奏，也不该在应用进后台时多一个定时器。
  void _scheduleAcnRetry() {
    // 用户自己按了断开就不要再排：否则 8 秒后它自己又连上去，
    // 界面成了「断了又自己连」，与其它链路的口径也不一致。
    if (!acnOn || _userDisconnected || _disposed) return;
    final backoff = [8, 16, 32, 60][_acnAttempt.clamp(0, 3)];
    _acnAttempt++;
    _acnRetryAt = DateTime.now().add(Duration(seconds: backoff));
  }

  /// 开/关 APRSNETCN 这条链路。
  ///
  /// 与 APRS-IS 的开关走同一条路（[toggleSource]）：启用只是「允许连」，
  /// 真连上要等「连接」按钮或已经在收报文时自动跟上；关掉立刻断开。
  void setAcnOn(bool v) {
    if (acnOn == v) return;
    unawaited(toggleSource(srcAcn, v));
  }

  /// 断开 APRSNETCN（[toggleSource] 关闭时、以及全断开时用）。
  void _dropAcn() {
    _setLinkUp(srcAcn, false);
    acnLogin = null;
    _acnRetryAt = null;
    _acnAttempt = 0;
    acnLink.disconnect();
  }

  /// 立刻把副链路重连一次（账号口令改过之后用）。
  ///
  /// 先断开再连，不走 [_scheduleAcnRetry] 的 8 秒等待：用户刚刚点的是
  /// 「重新连接」，等 8 秒他会以为按钮没反应。
  Future<void> reconnectAcn() async {
    if (!acnOn || _disposed) return;
    _setLinkUp(srcAcn, false);
    _acnAttempt = 0;
    _acnRetryAt = null;
    await persistNow();
    acnLink.disconnect();
    // 给 socket 一点时间真的关掉：同一台服务器上两个连接同时挂着，服务器
    // 那边会把同一个呼号当成重连（旧连接先被踢），偶尔把新连接也一起断掉。
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed || !acnOn) return;
    await _connectAcn();
  }

  // ─── 电台控制（Hamlib / rigctld）──

  /// hamlib 的 rigctld 默认端口：本机那份没单独填端口时用它。
  static const int kRigDefaultPort = 4532;

  /// 本机那份 rigctld 监听的端口。
  int get rigListenPort => rigLocalPort > 0 ? rigLocalPort : kRigDefaultPort;

  /// 真正连的地址：本机那份在管这台电台就用回环，否则用用户填的地址。
  String get rigEffHost => rigLocalOn ? '127.0.0.1' : rigHost.trim();

  /// 真正连的端口。
  int get rigEffPort => rigLocalOn ? rigListenPort : rigPort;

  /// 「地址:端口」。没填就是空串，界面据此显示「未填」。
  String get rigAddr {
    final h = rigEffHost;
    final port = rigEffPort;
    return h.isEmpty || port <= 0 ? '' : '$h:$port';
  }

  void setRigHost(String v) {
    final t = v.trim();
    if (rigHost == t) return;
    rigHost = t;
    persist();
    _notify();
  }

  void setRigPort(int v) {
    if (rigPort == v) return;
    rigPort = v;
    persist();
    _notify();
  }

  void setRigLocalModel(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalModel == n) return;
    rigLocalModel = n;
    persist();
    _notify();
    _maybeStartRigDaemon();
  }

  void setRigLocalDevice(String v) {
    final t = v.trim();
    if (rigLocalDevice == t) return;
    rigLocalDevice = t;
    persist();
    _notify();
    _maybeStartRigDaemon();
  }

  void setRigLocalBaud(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalBaud == n) return;
    rigLocalBaud = n;
    persist();
    _notify();
  }

  void setRigLocalPttType(String v) {
    final t = v.trim().toUpperCase();
    if (rigLocalPttType == t) return;
    rigLocalPttType = t.isEmpty ? 'RIG' : t;
    persist();
    _notify();
  }

  void setRigLocalPort(int v) {
    final n = v > 65535 ? 0 : (v < 0 ? 0 : v);
    if (rigLocalPort == n) return;
    rigLocalPort = n;
    persist();
    _notify();
  }

  /// 本机 rigctld 是否已经具备启动条件（型号 + 串口；dummy=1 不需要串口）。
  bool get _rigLocalReady =>
      rigLocalModel > 0 &&
      (rigLocalDevice.trim().isNotEmpty || rigLocalModel == 1);

  /// 型号/串口填齐后自动起 rigctld：用户不用再找「启动」按钮。
  void _maybeStartRigDaemon() {
    if (!rigLocalOn || rigDaemon.running || !_rigLocalReady || _disposed) return;
    unawaited(startRigDaemon(connect: rigOn));
  }

  /// 「由 APRSLocus 起一份 rigctld」。开就起，关就停。
  Future<void> setRigLocalOn(bool v) async {
    if (rigLocalOn == v) return;
    rigLocalOn = v;
    rigDaemonError = RigDaemonError.none;
    persist();
    _notify();
    if (v) {
      // 还没选型号/串口时先不启动：否则会先报一次「没型号」，
      // 用户选完型号还得再点一次重启，体验很差。
      if (_rigLocalReady) await startRigDaemon();
      return;
    }
    await rigDaemon.stop();
    rigDaemonError = RigDaemonError.none;
    if (rigOn) await reconnectRig();
    _notify();
  }

  /// 起本机那份 rigctld。已经有在跑就直接复用。
  ///
  /// 起好之后如果「电台控制」开着，顺手连上去 —— 用户点的是一次，不是两次。
  /// [connect] 为 false 时不顺手连：调用方自己接着连（`setRigOn` 就是这样，
  /// 否则两条路径各连一次，中间还夹一个 disconnect）。
  Future<bool> startRigDaemon({bool connect = true}) async {
    if (kIsWeb || _disposed) return false;
    if (rigDaemon.running) return true;
    if (!rigDaemon.supported) {
      rigDaemonError = RigDaemonError.unsupported;
      _notify();
      return false;
    }
    if (rigLocalModel <= 0) {
      rigDaemonError = RigDaemonError.noModel;
      _notify();
      return false;
    }
    rigDaemonBusy = true;
    rigDaemonError = RigDaemonError.none;
    _notify();
    final cfg = RigDaemonConfig(
      model: rigLocalModel,
      device: rigLocalDevice,
      baud: rigLocalBaud,
      port: rigListenPort,
      pttType: rigLocalPttType,
    );
    final ok = await rigDaemon.start(cfg, reuseExisting: rigReuseExisting);
    if (_disposed) return ok;
    rigDaemonBusy = false;
    rigDaemonError = ok ? RigDaemonError.none : rigDaemon.error;
    _log(
      ok ? LogLevel.info : LogLevel.warn,
      '电台控制',
      ok
          ? '已起本机 rigctld（型号 $rigLocalModel，端口 $rigListenPort）'
          : '起不来本机 rigctld：${rigDaemon.error.name}'
              '${rigDaemon.log.isEmpty ? '' : ' ${rigDaemon.log}'}',
    );
    _notify();
    if (ok && connect && rigOn) await _connectRig();
    return ok;
  }

  /// 停本机那份（改了型号 / 串口之后要重起时也走它）。
  Future<void> stopRigDaemon() async {
    rigDaemonBusy = true;
    _notify();
    await rigDaemon.stop();
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    _notify();
  }

  /// 打开/关闭「复用已有 rigctld」。
  Future<void> setRigReuseExisting(bool v) async {
    if (rigReuseExisting == v) return;
    rigReuseExisting = v;
    persist();
    _notify();
    if (v) {
      if (rigLocalOn && !rigDaemon.running) {
        await startRigDaemon(connect: rigOn);
      }
    } else if (rigDaemon.reused) {
      await stopRigDaemon();
      if (rigOn) await reconnectRig();
    }
  }

  /// 开 / 关电台控制。开就先连一次，关就断开并清掉读数。
  Future<void> setRigOn(bool v) async {
    if (rigOn == v) return;
    rigOn = v;
    persist();
    if (v) {
      // 「本机 rigctld」开着而进程没在跑：先起一份再连。两条开关都在用户
      // 手里，但先后顺序不该让他自己排。
      if (rigLocalOn && !rigDaemon.running) await startRigDaemon(connect: false);
      await _connectRig();
    } else {
      _dropRig('');
    }
    _notify();
  }

  /// 重新连接（改过地址、或者 rigctld 重启过之后点它）。
  Future<void> reconnectRig() async {
    _dropRig('');
    if (!rigOn) return;
    await _connectRig();
  }

  void _dropRig(String why) {
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (why.isNotEmpty) rigError = why;
    _notify();
  }

  Future<void> _connectRig() async {
    if (kIsWeb || _disposed) return;
    final host = rigEffHost;
    final port = rigEffPort;
    if (host.isEmpty || port <= 0) {
      rigConnected = false;
      rigError = 'no-address';
      _notify();
      return;
    }
    rigBusy = true;
    rigError = '';
    _notify();
    final ok = await rigLink.connect(host, port);
    if (_disposed) return;
    rigBusy = false;
    rigConnected = ok;
    if (ok) {
      rigError = '';
      _log(LogLevel.info, '电台控制', '已连上 rigctld $host:$port');
      await _refreshRig();
    } else {
      rigError = rigLink.lastError;
      _log(LogLevel.warn, '电台控制', '连不上 rigctld：${rigLink.lastError}');
    }
    _notify();
  }

  /// 读回型号、频率、模式。连着的时候每 3 秒一次（见 1 秒 tick）。
  Future<void> _refreshRig() async {
    if (!rigConnected || _disposed) return;
    final beforeF = rigFreqHz;
    final beforeM = rigMode;
    final beforeI = rigInfo;
    final st = await rigLink.status();
    if (_disposed || !rigConnected) return;
    if (st != null) {
      if (st.freqHz != null) rigFreqHz = st.freqHz;
      if (st.mode.isNotEmpty) rigMode = st.mode;
      if (st.info.isNotEmpty) rigInfo = st.info;
    }
    // 只有读数真的变了才重建界面：rigctld 每 3 秒轮询一次，
    // 没变还 notify 会让设置页/电台页在滚动时每 3 秒抖一下。
    if (beforeF != rigFreqHz || beforeM != rigMode || beforeI != rigInfo) {
      _notify();
    }
  }

  Future<void> rigSetFreq(int hz) async {
    final ok = await rigLink.setFreq(hz);
    if (ok) rigFreqHz = hz;
    _notify();
  }

  Future<void> rigSetMode(String mode) async {
    final ok = await rigLink.setMode(mode);
    if (ok) rigMode = mode;
    _notify();
  }

  Future<void> rigSetPtt(bool on) async {
    final ok = await rigLink.setPtt(on);
    rigPtt = ok && on;
    _notify();
  }

  /// 发报时是否由电台按键（默认开）。关掉就回到「手动点 PTT 测试」。
  void setRigKeyTx(bool v) {
    if (rigKeyTx == v) return;
    rigKeyTx = v;
    persist();
    _notify();
  }

  /// 发报前要切到的频率（Hz）。0 = 不动电台当前的频率。
  void setRigTxFreq(int hz) {
    final v = hz < 0 ? 0 : hz;
    if (rigTxFreqHz == v) return;
    rigTxFreqHz = v;
    persist();
    _notify();
  }

  /// 发报前要切到的模式（Hamlib 名称）。空 = 不改变。
  void setRigTxMode(String mode) {
    final v = mode.trim().toUpperCase();
    if (rigTxMode == v) return;
    rigTxMode = v;
    persist();
    _notify();
  }

  /// 音频发射前的一步：切频率与模式，再按下 PTT（见 `AudioLink.onTxKey`）。
  ///
  /// 电台控制没开、没连上，或用户关了「发报时按下 PTT」，都直接放行 ——
  /// 这时候音频照旧播出去，与没有电台控制时完全一样。
  ///
  /// 返回 false = **这条别发**：按键失败还播音频，对方听见的只有噪音，
  /// 而我们这边会把它记成一次成功的发射。
  Future<bool> _rigKeyForTx() async {
    if (!rigKeyTx || !rigOn || !rigConnected) return true;
    _rigPreTxFreq = rigFreqHz;
    _rigPreTxMode = rigMode;
    var changed = false;
    if (rigTxFreqHz > 0 && rigFreqHz != rigTxFreqHz) {
      if (await rigLink.setFreq(rigTxFreqHz)) {
        rigFreqHz = rigTxFreqHz;
        changed = true;
      }
    }
    // 发射模式由用户选：APRS 语音/数据常用 PKTFM / PKTUSB，
    // 线性转发器用 USB/LSB；不填时保持旧行为（有发射频率才切 FM）。
    var txMode = rigTxMode.trim().toUpperCase();
    if (txMode.isEmpty && rigTxFreqHz > 0) txMode = 'FM';
    if (txMode.isNotEmpty && rigMode.toUpperCase() != txMode) {
      if (await rigLink.setMode(txMode)) {
        rigMode = txMode;
        changed = true;
      }
    }
    if (!changed) {
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
    }
    if (_disposed || !rigConnected) return false;
    final ok = await rigLink.setPtt(true);
    rigPtt = ok;
    if (!ok) {
      rigError = rigLink.lastError;
      _log(LogLevel.warn, '电台控制',
          'PTT 没按下去（${rigLink.lastError}），这条没有发');
      // 按键失败别把电台留在发射频率/模式上。
      await _rigRestoreRx();
    }
    _notify();
    return ok;
  }

  /// 发完把电台切回发射前的频率/模式（只恢复这次改过的）。
  Future<void> _rigRestoreRx() async {
    final f = _rigPreTxFreq;
    final m = _rigPreTxMode;
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (!rigConnected) return;
    if (f != null && rigFreqHz != f) {
      if (await rigLink.setFreq(f)) rigFreqHz = f;
    }
    if (m.isNotEmpty && rigMode.toUpperCase() != m.toUpperCase()) {
      if (await rigLink.setMode(m)) rigMode = m;
    }
    _notify();
  }

  /// 发完放开 PTT。播放失败、超时也走这里（`AudioLink` 的 finally）。
  Future<void> _rigUnkey() async {
    if (!rigPtt) return;
    if (!rigConnected) {
      rigPtt = false;
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
      return;
    }
    final ok = await rigLink.setPtt(false);
    rigPtt = false;
    if (!ok) {
      _log(LogLevel.warn, '电台控制', '放开 PTT 失败（${rigLink.lastError}）');
    }
    await _rigRestoreRx();
    _notify();
  }

  /// 测试钩子：单独跑一次「发报前按键」（真发报要音频设备，CI 里没有）。
  Future<bool> debugRigKeyForTx() => _rigKeyForTx();

  /// 测试钩子：单独跑一次「发完放开」。
  Future<void> debugRigUnkey() => _rigUnkey();


  Future<void> _connectAprsIs() async {
    // 已经连着就别重建。
    //
    // 重连定时器每次 tick 都会走 [_connect]，而它无条件调本方法 ——
    // 若一条**别的**链路始终连不上，定时器就会反复重建 APRS-IS：
    // 每次新建一个 TCP socket、丢掉当前连接、重发过滤器与身份帧。
    // 旧实现甚至会把旧 socket 变成孤儿（见 `net/aprs_io.dart` 的注释），
    // 导致报文被重复处理、越用越卡。
    if (isUp(srcAprsIs)) return;
    if (connecting) return;
    connecting = true;
    setConnStatus(ConnPhase.connectingServer,
        arg: '${aprs.server}:${aprs.port}');
    _log(LogLevel.info, '连接', '正在连接 ${aprs.server}:${aprs.port}…');
    _notify();
    _updateNotification();
    aprs.callsign = myFullCall;
    aprs.filter = filterString;
    // 注册帧的正文连接前先算好（见 [_installMarkPreview]）：连上之后要立刻单独发
    // 一帧，中间不能再停下来等偏好读完。
    final markText = await _installMarkPreview();
    _igateIsVerified = false;
    final ok = await aprs.connect();
    connecting = false;
    _setLinkUp(srcAprsIs, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0; // 连接成功，重置重试计数
      passcodeInvalid = false; // 连接成功后重置，等待服务器验证
      _lastTx = DateTime.now();
      _lastFilter = aprs.filter; // 记录本次连接的过滤器
      setConnStatus(ConnPhase.online, arg: myCall);
      _log(LogLevel.info, '连接', '已连接 · $myCall 在线 (过滤: $filterString)');
      if (markText != null &&
          _sendAprs('$myFullCall>APALOC,TCPIP*:>$markText')) {
        // 真发出去了才记账：socket 刚建好就抖动的那一次，留给下次上线重报。
        _commitInstallMark(markText);
      }
      // ② 身份状态帧（APRS 惯例：上报在线/客户端标识）。
      _sendAprs(_defaultStatusFrame());
      // ③ 再把断线期间攒下的消息补发出去。
      _flushPendingTx();
      // 这是 CONNECT 帧唯一的自动发送点：保活帧只在没填自定义文本时才用它兜底。
      // 紧接着补一帧自定义状态（issue #31）：上面那帧会把 aprs.fi 上「台站状态」
      // 改写成 CONNECT 文本，不补就等于「一连上服务器，用户自己设的状态立刻被
      // 内置文本顶掉」。保活路径现在直接发自定义帧、不再先发 CONNECT，
      // 所以只有这条「上线」路径还需要补一帧（见 [_keepaliveTimer]）。
      // 这一帧若写失败（socket 刚建好就抖动），aprs.fi 会停在 CONNECT 上；记下
      // 失败标记，交给 [_keepaliveTimer] 的自愈分支补发（射频模式没有保活，
      // 但射频也不发 CONNECT 帧，不存在这个覆盖问题）。
      final customFrame = _customStatusFrame();
      if (customFrame != null) _customStatusLost = !_sendAprs(customFrame);
      // 24 小时台站是用户点了设置页的「立即同步」才会去拉的（见
      // [syncAcnStations]）：连上就发一次 HTTP 请求、带上账号口令，那种
      // 副作用得由用户自己按下去。拉回来的那份只在本地列表里**补空**，
      // 已经收到的呼号一律不动（见 [mergeAcnStations]）。
      // 连接成功：**不再**自动弹「是否自动上报」询问。
      // 用户要求：连上后不自动上报，界面给一个正式的「开始上报」按钮，由用户
      // 手动确认（见 [beginReporting] / [BeaconPhase.needConfirm]）。
      // 保留 beaconAutoAsked / onAskBeaconAuto 字段仅为兼容旧备份，不再触发。
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryServer, seconds: backoff);
      _log(LogLevel.error, '连接', '连接失败，${backoff} 秒后自动重试');
    }
    _notify();
    _updateNotification();
    // 失败继续自动重连
    _scheduleReconnectIfNeeded();
  }

  /// TNC（射频）连接。与 APRS-IS 的关键差异：
  ///   - 不发送 `>APRSlocus CONNECT` 身份帧（射频上发客户端版本号毫无意义，
  ///     只占信道；且它不是位置也不是消息，其他台站无法利用）；
  ///   - 不注册过滤器（过滤是 APRS-IS 服务端能力，射频频段只能全收）；
  ///   - passcode 不适用（RF 不过 APRS-IS 登录）。
  Future<void> _connectTnc() async {
    // 设备冲突：TNC 是发射链路，**优先级更高**。
    //
    // 两条链路连同一台设备会把**接收**字节流瓜分（串口两个句柄各读一部分、
    // 蓝牙第二条 RFCOMM 顶掉第一条）——症状正是「能发不能收」：发送走得通，
    // 所以从界面上完全看不出原因。这里主动把 PKWDWPL 让出来，而不是连上去
    // 之后让用户面对「收不到报文」。
    if (tncPkwdwplConflict) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
    }
    connecting = true;
    final name = tnc.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingTnc, arg: name);
    _log(LogLevel.info, '连接', '正在连接 TNC：$name');
    _notify();
    _updateNotification();
    final ok = await tnc.connect();
    connecting = false;
    _setLinkUp(srcTnc, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      _lastTx = DateTime.now();
      setConnStatus(ConnPhase.tncConnected, arg: name);
      _log(LogLevel.info, '连接', 'TNC 已连接 · $name（KISS 参数已下发）');
      _flushPendingTx();
      if (beaconEnabled && !tnc.config.rfBeacon) {
        _log(LogLevel.warn, '信标',
            'TNC 模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）');
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryTnc,
          arg: tnc.lastError, seconds: backoff);
      _log(LogLevel.error, '连接',
          'TNC 连接失败（${tnc.lastError}），${backoff} 秒后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  /// 音频 / WLAN 电台直连连接。
  Future<void> _connectAudio() async {
    final isIcom = audio.config.source == AudioSource.icomLan;
    final radioName = audio.config.icomLan.model.id;
    connecting = true;
    setConnStatus(ConnPhase.connectingAudio,
        arg: isIcom ? '$radioName 直连' : audio.backendName);
    _log(
      LogLevel.info,
      '连接',
      isIcom
          ? '正在连接 $radioName 电台（${audio.config.icomLan.host.isNotEmpty ? audio.config.icomLan.host : "未配IP"}）…'
          : '正在打开音频采集（${audio.backendName}）…',
    );
    _notify();
    _updateNotification();
    final ok = await audio.connect();
    connecting = false;
    _setLinkUp(srcAudio, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      _lastTx = DateTime.now();
      final rate = audio.config.afsk.sampleRate;
      setConnStatus(ConnPhase.audioConnected,
          arg: isIcom ? '$radioName 直连' : '${rate}Hz');
      _log(
        LogLevel.info,
        '连接',
        isIcom
            ? '$radioName 直连链路已建立（${audio.config.icomLan.host}:${audio.config.icomLan.controlPort}）'
            : '音频链路已建立 · AFSK 1200 @${rate}Hz（${audio.backendName}）',
      );
      _flushPendingTx();
      if (beaconEnabled && !audio.config.rfBeacon) {
        _log(LogLevel.warn, '信标',
            '${isIcom ? radioName : "音频"}模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）');
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryAudio,
          arg: audio.lastError, seconds: backoff);
      _log(
        LogLevel.error,
        '连接',
        isIcom
            ? '$radioName 连接失败（${audio.lastError}），$backoff 秒后自动重试'
            : '音频链路打开失败（${audio.lastError}），$backoff 秒后自动重试',
      );
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  /// PKWDWPL（Kenwood 航点语句）连接。
  ///
  /// 与其他射频链路一样：不发身份帧、不注册过滤器、passcode 不适用。
  /// 差别是它连上后什么都不用下发 —— 电台自己会持续输出语句，
  /// 我们只需要静静地分帧、校验、解析。
  /// 盒子链路连接（手动与自动都走这里）。
  ///
  /// 与报文链路最大的不同：**它连不上不影响应用工作**（报文照走
  /// APRS-IS/TNC），所以这里不设 ConnPhase、不弹横幅，只在日志留痕，
  /// 失败原因由设备页如实显示。
  Future<void> _connectBox() async {
    if (box.connected) return;
    final conflict = await guardDeviceConnect(srcBox);
    if (conflict != null) {
      box.lastError = conflict;
      _log(LogLevel.warn, '盒子', '设备被别的链路占用，盒子暂不连接。');
      return;
    }
    final ok = await box.connect();
    _setLinkUp(srcBox, ok);
    if (ok) {
      _log(LogLevel.info, '盒子', '已连接 ${box.device?.label ?? ''}');
    }
  }

  /// 自动连接 K10 Pro（只读，不影响 APRS-IS/TNC 的收发）。
  Future<void> _connectK10({bool Function()? allowed}) async {
    if (k10.connected || k10.connecting) return;
    final conflict = await guardDeviceConnect(srcK10);
    if (_disposed || allowed?.call() == false) return;
    if (conflict != null) {
      k10.lastError = conflict;
      k10.lastDetail = conflict;
      _setLinkUp(srcK10, false);
      _log(LogLevel.warn, 'K10', '设备被其它链路占用，暂时不连接 K10 Pro');
      return;
    }
    final ok = await k10.connect();
    if (_disposed) return;
    _setLinkUp(srcK10, ok);
    if (ok) {
      _log(LogLevel.info, 'K10', '已连接 ${k10.device?.label ?? ''}，只读接收 APRS');
    } else {
      _log(LogLevel.warn, 'K10', '连接失败：${k10.lastError}');
    }
    _notify();
  }

  Future<void> _connectPkwdwpl() async {
    // 与 TNC 抢同一台设备时拒绝连接：TNC 是发射链路，让它先。
    // 两条链路同时连会瓜分接收字节流（症状：TNC 能发不能收）。
    if (tncPkwdwplConflict) {
      pkwdwpl.lastError = 'device-in-use';
      // lastDetail 也要写：设备页的错误提示读的是 lastDetail，
      // 只设 lastError 会让 Toast 变成「连接失败，请检查配置：」后面空白。
      pkwdwpl.lastDetail = 'device-in-use';
      _setLinkUp(srcPkwdwpl, false);
      _log(
        LogLevel.warn,
        '连接',
        '航点链路与 TNC 绑定了同一台设备（${tnc.device?.label}），已拒绝连接：'
            '两条链路同时连会互相抢走接收数据（发送正常、收不到报文）。'
            '请到设备页给航点链路换一台设备。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = pkwdwpl.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingPkwdwpl, arg: name);
    _log(LogLevel.info, '连接', '正在连接航点链路：$name');
    _notify();
    _updateNotification();
    final ok = await pkwdwpl.connect();
    connecting = false;
    _setLinkUp(srcPkwdwpl, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      setConnStatus(ConnPhase.pkwdwplConnected, arg: name);
      _log(LogLevel.info, '连接', '航点链路已建立 · $name（只收不发）');
    } else {
      // 只读链路失败不应占用「发射来源」的连接状态文案：
      // 记日志 + 自己的状态码就够了（界面上链路那行会显示红点）。
      _log(LogLevel.error, '连接',
          '航点连接失败（${pkwdwpl.lastError}），稍后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  /// 连接外接 GPS（蓝牙 SPP）。
  ///
  /// 与 PKWDWPL 同类的**只读**链路，但优先级更低：它不供报文、只供位置，
  /// 所以遇到设备冲突就退（让它自己报 device-in-use，不抢别人的设备），
  /// 也**不占 ConnPhase** —— 连不上只影响定位来源，不影响报文工作。
  Future<void> _connectNmeaGps() async {
    if (nmeaGps.connected) return;
    final owner = deviceBoundBy(nmeaGps.device?.id);
    if (owner != null && owner != srcNmeaGps) {
      nmeaGps.lastError = 'device-in-use';
      // lastDetail 也要写：设备页的错误提示读的是 lastDetail
      nmeaGps.lastDetail = 'device-in-use';
      _setLinkUp(srcNmeaGps, false);
      _log(
        LogLevel.warn,
        '连接',
        '${nmeaGps.device?.label} 正被 ${_sourceName(owner)} 占用，'
            '外接 GPS 暂不连接（两条链路同时连会互相抢走接收数据）。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = nmeaGps.device?.label ?? '未绑定设备';
    _log(LogLevel.info, '连接', '正在连接外接 GPS：$name');
    _notify();
    _updateNotification();
    final ok = await nmeaGps.connect();
    connecting = false;
    _setLinkUp(srcNmeaGps, ok);
    if (ok) {
      _log(LogLevel.info, '连接', '外接 GPS 链路已建立 · $name（只收定位）');
    } else {
      _log(LogLevel.error, '连接',
          '外接 GPS 连接失败（${nmeaGps.lastError}），稍后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  /// 往 APRS-IS 发一行。
  ///
  /// 走哪条互联网链路由**发射来源**决定（见 [_sendVia]）：两条互不退让，
  /// 选中哪条就从哪条走，另一条不在线也不会偷偷顶上来。
  bool _sendAprs(String raw) {
    final ok = aprs.send(raw);
    if (!ok) {
      _log(LogLevel.warn, '连接', 'APRS-IS 没有发出：${_trunc(raw)}');
    }
    return ok;
  }

  /// 统一发送入口：按当前数据来源路由到 APRS-IS / TNC / 音频。
  ///
  /// 所有发报路径都必须经过它 —— 否则 TNC 模式下会出现
  /// 「界面上报成功、实际报文走 APRS-IS 发出」这类静默错误。
  ///
  /// 这一条是**位置与状态报文**（信标、状态帧、测试帧、手打报文）。消息
  /// （私聊 / 群发 / 位置点 / ack）走 [_sendRawMsg]，两条来源可以不同。
  void _sendRaw(String raw) {
    for (final src in posTxTargets) {
      if (_sendVia(src, lineForLink(src, raw)) == null && src != srcK10) packetsTx++;
    }
  }

  /// 发一条**消息**：走用户给消息单独选的那条链路。
  String? _sendRawMsg(String raw, {void Function(bool)? onK10Result}) =>
      _sendVia(dataSourceMsg, lineForLink(dataSourceMsg, raw),
          onK10Result: onK10Result);

  String? _sendVia(String src, String raw, {void Function(bool)? onK10Result}) {
    // 只读链路：明确拒绝并留日志，而不是静默丢弃 ——
    // 「以为发出去了其实没发」比报错难查得多。
    if (!canTransmit(src)) {
      _log(LogLevel.warn, _sourceName(src), '该链路为只读，已拒绝发送：${_trunc(raw)}');
      return 'read-only';
    }
    if (src == srcK10) {
      if (!k10GlobalTxReady) return 'not-connected';
      final snapshot = k10.aprsSettings.lastSnapshot!;
      final colon = raw.indexOf(':');
      if (colon < 0 || RfRelay.source(raw) != myFullCall.toUpperCase() ||
          raw.contains('\r') || raw.contains('\n')) return 'bad-format';
      final info = raw.substring(colon + 1);
      if (info.isEmpty || info.startsWith('}')) return 'bad-format';
      if (info.startsWith(':')) {
        if (info.length < 11 || info[10] != ':' ||
            utf8.encode(info.substring(11).split('{').first).length > tncMaxMsgLen) {
          return 'too-long';
        }
      }
      try {
        final packet = K10AprsTx.raw(snapshot.config, info);
        final position = RfRelay.position(packet.preview);
        final epoch = _rfEpoch;
        final future = k10.aprsSettings.scheduleTransmit(
          snapshot, packet.bytes,
          priority: position ? K10TxPriority.beacon :
              (info.startsWith(':') ? K10TxPriority.message : K10TxPriority.manual),
          lifetime: Duration(seconds: position ? 15 : 65),
          key: position ? 'beacon' : packet.preview,
          allowed: () => k10GlobalTxReady && _rfEpoch == epoch &&
              (position ? dataSource == srcK10 :
                  (dataSource == srcK10 || dataSourceMsg == srcK10)),
        );
        _recordRfRelay('tx-queued');
        unawaited(future.then((_) {
          if (_disposed) return;
          onK10Result?.call(true);
          noteK10Tx(packet.preview,
              kind: position ? 'position' : (info.startsWith(':') ? 'message' : 'status'),
              info: l10n.k10RfTxAccepted);
          _recordRfRelay('tx-accepted');
          if (position) beaconsSent++;
        }).catchError((Object error) {
          if (_disposed) return;
          onK10Result?.call(false);
          _recordRfRelay('tx-error');
          _log(LogLevel.warn, 'K10', '${l10n.k10RfTxUnconfirmed}: $error');
        }));
        return null; // Queue admission, not RF delivery.
      } on K10AprsFailure catch (error) {
        _log(LogLevel.warn, 'K10', 'TX: ${error.name}');
        return error == K10AprsFailure.busy ? 'busy' : 'send-failed';
      } on K10AprsInputError {
        return 'bad-format';
      } on FormatException {
        return 'too-long';
      }
    }
    if (src == srcTnc) {
      final err = tnc.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, 'TNC', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _noteRfTx(raw);
      }
      return err;
    }
    if (src == srcAudio) {
      // 音频发射是异步的（先 CSMA 再播放整段音频），这里只做「能否接受」
      // 的同步校验；真正的失败由 AudioLink 记日志并通过 onStateChanged 通知
      final err = audio.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, '音频', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _noteRfTx(raw);
      }
      return err;
    }
    if (src == srcAcn) {
      // APRSNETCN 是独立的一条链路：没连着就说没连，**不退回** APRS-IS。
      if (!acnConnected || !acnLink.connected) {
        _log(LogLevel.warn, 'APRSNETCN', '链路没在线，这条没有发：${_trunc(raw)}');
        return 'not-connected';
      }
      final ok = acnLink.send(raw);
      if (!ok) {
        _log(LogLevel.warn, 'APRSNETCN', '发送失败：${_trunc(raw)}');
        return 'send-failed';
      }
      return null;
    }
    if (!_sendAprs(raw)) return 'send-failed';
    return null;
  }

  /// 测试发射：发一条**状态**报文（`>` 开头，不含坐标）。
  ///
  /// 为什么用状态包而不是位置包：测试不该改变本台站在 aprs.fi 等地图上的
  /// 位置，但不影响验证 —— 对方/网关的原始报文里能看到它，足以确认链路通。
  /// 返回 null 表示已交给链路，否则返回错误码（供 UI 本地化）。
  String? sendTestFrame() {
    if (!connected) return 'not-connected';
    final raw = LinkDiag.testFrame(myFullCall, txPath, appVersion);
    if (usingK10) return _sendVia(srcK10, raw);
    // 一律走统一入口：APRSNETCN 同样是可发射链路，这里若只认射频和 APRS-IS，
    // 就会出现「发射来源选的是它、测试帧却从 APRS-IS 出去」。
    final err = _sendVia(dataSource, raw);
    if (err != null) return err;
    _lastTx = DateTime.now();
    _log(LogLevel.info, '测试', '已发出测试帧：${_trunc(raw)}');
    _pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: dataSource,
      info: '链路测试',
    ));
    _notify();
    return null;
  }

  /// 报头里的目的呼号（不含中继列表）。
  /// 消息/ack 包用它 —— 收件人写在信息字段，报头目的呼号仍应是 toCall。
  String get _destHeader {
    final p = txPath;
    final comma = p.indexOf(',');
    return comma < 0 ? p : p.substring(0, comma);
  }

  /// 发送一帧**独立状态报文**（DTI `>`），返回整条报文原文（供 UI 回显）。
  ///
  /// 状态报文与位置报文是两种东西，这里必须分清楚：
  ///   * 位置报文带上坐标 → 会移动你在 aprs.fi 等地图上的位置；
  ///   * 状态报文不含坐标 → 只更新「台站状态」那一栏。
  ///
  /// 所以这个方法是**安全的**：即使在没有定位（`myHasFix == false`）时也能发，
  /// 不会把台站扔到某个坐标上；这也是 [LinkDiag.testFrame] 当初选状态包做链路
  /// 自检的原因，这里沿用同一形状。
  ///
  /// 文本留空时发内置的 APRSlocus 在线帧（`>APRSlocus CONNECT vX.Y.Z 平台`）——
  /// 那正是连接成功时自动发的那一帧，用户手动发一次等价于「重新宣告我在线」。
  ///
  /// 超过 [statusMaxLen] 会被截断而不是拒发：APRS101 限 62 字符，截断能保住
  /// 「状态可见」，而拒发只会让用户以为按钮坏了。
  String sendStatus() {
    var text = aprsStatusText.trim();
    if (text.isEmpty) {
      text = _defaultStatusText;
    }
    if (text.length > statusMaxLen) {
      text = text.substring(0, statusMaxLen);
    }
    // 信息字段以 `>` 开头；换行会破坏 TNC2 单行结构，一律换成空格
    text = text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    final raw = '$myFullCall>$_destHeader:>$text';
    if (usingK10) {
      _sendVia(srcK10, raw);
      return raw;
    }
    _pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: dataSource,
      info: text,
    ));
    _sendRaw(raw);
    _lastTx = DateTime.now();
    _log(LogLevel.info, '状态', '已发出状态报文：${_trunc(text)}');
    // 状态报文有自己的三档：这条帧不含坐标，写成「位置已上报」会骗人
    // （用户会以为位置包也发出去了）。
    setConnStatus(
      usingTnc
          ? ConnPhase.statusSentTnc
          : (usingAudio ? ConnPhase.statusSentAudio : ConnPhase.statusSent),
      arg: myCall,
    );
    _notify();
    _updateNotification();
    return raw;
  }

  /// 内置默认状态**文本**（不含报文头）：`APRSlocus CONNECT vX.Y.Z 平台`。
  ///
  /// [sendStatus] 文本留空、以及没填自定义文本时的保活帧都用它。版本号会随它
  /// 发到空中（见仓库 AGENT.md「版本号会发射」一节）。
  static String get _defaultStatusText =>
      'APRSlocus CONNECT v$appVersion $platformTag';

  /// APRS-IS 上的内置默认**状态帧**（头 + [_defaultStatusText]）。
  ///
  /// 两个用途：连接成功时上报在线的那**一帧**（见 [_connectAprsIs]），以及**没填
  /// 自定义状态文本时的保活帧**（见 [_keepaliveTimer]，仅 APRS-IS）。射频不发
  /// CONNECT 帧（见 [_connectTnc]）。
  String _defaultStatusFrame() =>
      '$myFullCall>APALOC,TCPIP*:>$_defaultStatusText';

  /// 算好「首次上线那帧注册帧」的正文，但**不**记账。
  ///
  /// 连接前就把它算好：连上之后要立刻发出去，中间不能停在那里等偏好读完 —— 那是
  /// 异步的，等待期间别的报文会插到前面。正文只有应用名与安装标识
  /// （`APRSlocus ID:xxxxxxxxxxxx`），不塞进任何别的报文里（用户 2026-11-13：
  /// 「直接改成发送单独注册一帧」）。已经报过 / 取不到安装标识时返回 null。
  Future<String?> _installMarkPreview() async {
    if (installMarkSent) return null;
    final mark = InstallMark.of(await Blacklist.deviceId());
    if (mark == null) return null;
    return InstallMark.text('APRSlocus', mark, max: statusMaxLen);
  }

  /// 记账：这一帧真的发出去了才算报过。
  ///
  /// 先占位再返回，两条链路同时上线也只有一个能记账（另一个的下一次预览读不到）；
  /// 连接失败、或发送失败没发出去的都不记账，下次连上重算。
  bool _commitInstallMark(String text) {
    if (installMarkSent) return false;
    installMarkSent = true;
    persist();
    _log(LogLevel.info, '连接', '首次上线：单独发一帧注册帧 $text');
    return true;
  }

  /// 首次上线那帧注册帧的**正文**；已经报过 / 取不到时为 null。
  ///
  /// 注册帧是独立的一帧状态报文（DTI `>`），不是位置报文的备注，也不挂在身份
  /// 状态帧上：备注是跟着位置发的那句人话，状态报文另算（用户对这两者的区分很在意）。
  Future<String?> _installMarkStatusText() async {
    final text = await _installMarkPreview();
    if (text == null) return null;
    return _commitInstallMark(text) ? text : null;
  }

  /// 测试用：跑一次「首次上线要报的标识」判定（不碰网络，也不记账）。
  @visibleForTesting
  Future<String?> debugInstallMarkPreview() => _installMarkPreview();

  /// 测试用：跑一次完整的「首次上线要报的标识」判定（不碰网络，会记账）。
  @visibleForTesting
  Future<String?> debugInstallMarkText() => _installMarkStatusText();

  /// 当前自定义状态文本对应的状态帧原文（DTI `>`）；未填自定义文本时返回 null。
  ///
  /// 唯一用途：连接成功时，紧跟在上线上报帧之后**补一帧**（issue #31）。那帧会把
  /// aprs.fi 上「台站状态」那一栏改写成内置的 CONNECT 文本，不补就等于「一连上
  /// 服务器，用户自己设的状态立刻被内置文本顶掉」。保活帧现在直接发自定义帧
  /// （不再先发 CONNECT，见 [_keepaliveTimer]），所以只有「上线」这条路要补。
  /// 只组帧，不碰连接状态、不写日志、不 _notify()。
  String? _customStatusFrame() {
    final custom = aprsStatusText.trim();
    if (custom.isEmpty) return null;
    var txt = custom.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    if (txt.length > statusMaxLen) txt = txt.substring(0, statusMaxLen);
    return '$myFullCall>$_destHeader:>$txt';
  }

  /// 是否自动回复 ack。TNC 模式下可由用户在设备页关闭 ——
  /// 射频信道上每个 ack 都是一次真实发射，共用信道时需要能关掉。
  bool get _autoAckEnabled => dataSourceMsg == srcK10 ? false :
      !usingRfMsg || (dataSourceMsg == srcTnc ? tnc.config.autoAck : audio.config.autoAck);

  // ─── TNC（射频）模式的消息能力限制 ───

  /// APRS101 规定单条消息文本上限（字符）
  static const int tncMaxMsgLen = 67;

  /// 当前数据来源下单条消息的长度上限；0 表示不限
  int get msgLenLimit => usingRfMsg ? tncMaxMsgLen : 0;

  int get k10MessageByteLimit {
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return tncMaxMsgLen;
    try {
      final overhead = K10AprsTx.raw(snapshot.config, ':N0CALL   :{00000').bytes.length;
      return math.min(tncMaxMsgLen, K10AprsTx.maxFrameLength - overhead);
    } on K10AprsInputError {
      return tncMaxMsgLen;
    } on FormatException {
      return tncMaxMsgLen;
    }
  }

  /// 当前射频来源的 AX.25 单帧字节上限（TNC / 音频各自可配）。
  ///
  /// 手写报文（数据包控制台）也要按它提示 —— 超限在射频上是直接拒发，
  /// 而 APRS-IS 那边是按 512 字节整行算，两者的限制不是一回事。
  int get rfMaxFrame => usingK10 ? K10AprsTx.maxFrameLength :
      (usingTnc ? tnc.config.maxFrame : audio.config.maxFrame);

  /// 群聊是否可用。
  bool get groupChatAllowed => true;

  /// 当前是否处于「有实际发射能力」的状态（用于 UI 提示）
  bool get rfActive => usingRf && connected;

  bool _disposed = false;

  bool get isDisposed => _disposed;

  /// 安全通知：dispose 后不再触发
  // ── 自动性能模式 ──
  final PerfGuard _perfGuard = PerfGuard();

  /// 用户是否允许按真实掉帧自动降级渲染（默认开）。
  bool autoPerfMode = true;

  TimingsCallback? _timingsCallback;

  void _startPerfGuard() {
    if (_timingsCallback != null) return;
    _timingsCallback = _onFrameTimings;
    SchedulerBinding.instance.addTimingsCallback(_timingsCallback!);
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (_disposed || !autoPerfMode) return;
    var changed = false;
    final now = DateTime.now();
    for (final t in timings) {
      final ms = t.totalSpan.inMicroseconds / 1000.0;
      if (_perfGuard.add(ms, now)) changed = true;
    }
    if (!changed) return;
    C.perfMode = _perfGuard.bad;
    _log(
      LogLevel.info,
      '性能',
      C.perfMode ? '掉帧偏多，已关闭磨砂与脉冲动画' : '帧率恢复，已回到常规渲染',
    );
    _notify();
  }

  void setAutoPerfMode(bool v) {
    if (autoPerfMode == v) return;
    autoPerfMode = v;
    if (!v) {
      _perfGuard.reset();
      C.perfMode = false;
    }
    persist();
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    super.notifyListeners();
  }

  // 收包路径节流通知：APRS-IS 数据洪峰时每秒可能几十个包，
  // 每包一次全 UI 重建会卡顿 → 250ms 内合并成一次重建（台站多时降频保流畅）
  bool _rxNotifyPending = false;
  Timer? _rxNotifyTimer;

  void _notifyRx() {
    if (_disposed) return;
    if (_rxNotifyPending) return;
    _rxNotifyPending = true;
    _rxNotifyTimer?.cancel();
    // 桌面端把整页刷新压到约 1.2Hz：APRS-IS 繁忙时每 250ms 重建一次
    // 地图/台站列表，拖动和滚动会明显发涩。手机仍保留 250ms 的实时感。
    final desktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    _rxNotifyTimer = Timer(
      Duration(milliseconds: desktop ? 800 : 250),
      () {
        _rxNotifyPending = false;
        if (!_disposed) super.notifyListeners();
      },
    );
  }

  /// 台站数据版本：位置新增/变化时自增，地图据此立即刷新标记
  int stationsVersion = 0;

  /// 台站数据流：每次台站版本推进时推送新版本号。
  /// 台站列表页等只关心台站数据的页面订阅此流，避免被全量 AppState 通知反复重建。
  /// 异步投递（非 sync）：add() 不会在调用栈中同步触发监听者，杜绝重入类异常。
  final StreamController<int> _stationsCtrl = StreamController<int>.broadcast();
  Stream<int> get stationsStream => _stationsCtrl.stream;

  /// 台站版本推进的唯一出口：自增版本并向流推送（台站列表/地图据此刷新）
  /// 只有存在监听者（台站页已挂载）时才 add，且异常不外抛，
  /// 避免 OOBE 等无监听场景下 add() 的任何重入/异常导致界面卡死。
  void _bumpStationsVersion() {
    stationsVersion++;
    try {
      if (!_stationsCtrl.isClosed && _stationsCtrl.hasListener) {
        _stationsCtrl.add(stationsVersion);
      }
    } catch (_) {}
  }

  int _statusSig = 0;
  bool _statusSigInit = false;

  /// 台站“有效状态”签名：仅当某个台站状态翻转（在线/离线/移动/静止）时变化，
  /// 用于每秒 tick 低成本地发现状态变化并推进 stationsVersion。
  int _computeStatusSig() {
    var h = 0;
    for (final s in stations) {
      h = h * 31 + s.effectiveStatus.index;
    }
    return h;
  }

  /// 若台站在线/离线/移动/静止状态发生变化，推进 stationsVersion（触发地图/列表刷新）
  /// 返回是否发生变化（变化时调用方应 _notify()）
  bool _bumpStatusVersionIfChanged() {
    final sig = _computeStatusSig();
    if (!_statusSigInit) {
      _statusSigInit = true;
      _statusSig = sig;
      return false;
    }
    if (sig != _statusSig) {
      _statusSig = sig;
      _bumpStationsVersion();
      return true;
    }
    return false;
  }

  // 台站统计缓存：按 stationsVersion 惰性重建，
  // 避免每次重建/每秒 tick 对几百个台站做多次全量扫描
  int _statVersion = -1;
  int _onlineCount = 0, _movingCount = 0, _stoppedCount = 0;
  void _refreshStats() {
    if (_statVersion == stationsVersion) return;
    _statVersion = stationsVersion;
    var o = 0, m = 0, s = 0;
    for (final x in stations) {
      switch (x.effectiveStatus) {
        case St.moving:
          m++;
          o++;
          break;
        case St.stopped:
          s++;
          o++;
          break;
        case St.online:
          o++;
          break;
        default:
          break; // offline 不计入在线
      }
    }
    _onlineCount = o;
    _movingCount = m;
    _stoppedCount = s;
  }

  // 信标定时器（每秒检查）
  int get online {
    _refreshStats();
    return _onlineCount;
  }

  int get moving {
    _refreshStats();
    return _movingCount;
  }

  int get stoppedCount {
    _refreshStats();
    return _stoppedCount;
  }

  // ─── 定位 ───
  Future<bool> startTracking() async {
    if (useSimLocation) {
      // 模拟位置不读 GPS，但**仍要启动前台服务保活**：
      // 否则切到后台后 APRS-IS 连接会被冻结、信标定时器停摆。
      // 该调用不需要定位权限（Android 侧 keepalive 模式已豁免）。
      // 非 Android 平台没有这个服务，返回 false —— 状态文案要如实反映，
      // 不能在没有服务时说"后台保活"。
      final alive = await loc.startKeepAlive();
      locStatus = alive ? '模拟位置 · 后台保活' : '模拟位置';
      _notify();
      return true;
    }
    final ok = await loc.start();
    if (!ok) {
      locStatus = '定位失败';
      _log(LogLevel.error, '定位', '定位启动失败');
      _notify();
    } else {
      _log(LogLevel.info, '定位', '定位服务已启动');
      // 「启动调用发出去了」不等于服务真的在跑：原生被系统挡下或崩掉时，
      // Dart 这边拿到的仍然是成功。三秒后问一次原生，没起来就重试（有限次），
      // 否则界面显示「定位中」而常驻通知一条都没有。
      _verifyServiceUp();
      // 传感器与定位同生共死：没有定位就不需要判「在不在动」
      // 计步与碰撞检测都要这个监听器，所以**无论传感器辅助开没开**都要起：
      // motion 参数只决定加速度计/指南针那部分要不要注册（issue #23）。
      unawaited(MotionService.instance.start(motion: _needMotion));
      // 起来之后立刻拉一次：界面不必等到下一次定位回调才有步数/权限状态
      unawaited(MotionService.instance.refresh().then((_) {
        if (!_disposed) _syncSteps();
      }));
    }
    return ok;
  }

  /// 服务起来后确认一下：三秒后问原生「你真的在跑吗」。
  ///
  /// 不在就重试启动（有限次）。前台服务没起来时，界面照样显示「定位中」，
  /// 常驻通知却一条都没有 —— 这个组合最容易让人以为是通知坏了。
  int _serviceUpRetry = 0;

  void _verifyServiceUp() {
    Future.delayed(const Duration(seconds: 3), () async {
      if (_disposed || !loc.running) return;
      if (await loc.serviceAlive()) {
        _serviceUpRetry = 0;
        return;
      }
      if (_serviceUpRetry >= 3) {
        locStatus = '定位失败';
        _log(LogLevel.error, '定位', '前台服务三次都没起来');
        _notify();
        return;
      }
      _serviceUpRetry++;
      _log(LogLevel.error, '定位', '前台服务没起来，第 $_serviceUpRetry 次重试');
      _notify();
      await startTracking();
    });
  }

  void stopTracking() {
    loc.stop();
    // 监听器**不无条件停**：碰撞/摔倒检测（issue #26）是安全网，它不该因为
    // 「用户关了定位」就一起失效 —— 关定位往往正是为了省电出门骑车。
    // 其余情况照旧停掉（传感器是真实耗电项，用户关了定位就该安静下来）。
    if (crashDetectEnabled) {
      unawaited(MotionService.instance.start(motion: true));
    } else {
      unawaited(MotionService.instance.stop());
    }
    myHasFix = false;
    _resetSelfFix();
    locStatus = '定位已停止';
    _log(LogLevel.info, '定位', '定位已停止');
    _notify();
  }

  Future<void> _onFix(
    double lat,
    double lng,
    double alt,
    double speed,
    double bearing,
    bool lastKnown,
    double accuracy,
    String source,
    int? satellites,
  ) async {
    if (_disposed) return;
    if (useSimLocation) return; // 模拟位置模式下忽略 GPS 数据
    // ── 外接 GPS 模块在跑且还新鲜时，**手机 GPS 让位**（与佳明同理）──
    //
    // 优先级：sim > 外接 GPS 模块 > 佳明 > 手机（见 [positionSourceNow]）。
    // 这两档没有合并成一句 `externalFixFresh`：哪条源在供位必须能单独看出来
    // （下面佳明那一行还是 CI 钉住的判据）。
    if (nmeaGpsOn && nmeaGps.fresh) return;
    // ── 佳明 LiveTrack 在跑且还新鲜时，**手机 GPS 让位** ──
    //
    // 两路同时在更新「我的位置」会互相打架：手表比手机准，而手机一侧随时可能
    // 给出隧道/城市峡谷里的漂移点，把标记从手表的位置上拽走又拽回来。
    // 只在「佳明还新鲜」（120 秒内有新点）时让位：活动结束、手机没网、
    // 分享链接过期等情况下手机会自动接回来，不至于彻底没有位置。
    if (garmin.on && garmin.fresh) return;

    // ── 第一道（也是最后一道）闸：粗定位点 ──
    //
    // 症状（用户报的）：开着「GPS + 网络辅助」时，地图上的「我」会**飞来飞去**。
    //
    // 为什么原有的两道闸都拦不住它：
    //   ① 精度门控（原生 150m / 网络 80m）看的是**系统自报的 accuracy**，而
    //      基站/Wi-Fi 定位的精度字段经常报得很乐观（自报 20~40m，实际偏 200m+）；
    //   ② 跳变守卫的阈值是 30km —— 那是给「缓存点跨城市」调的，而网络粗点的
    //      漂移是 200m~3km，**整个落在阈值以下**，等于完全没被拦。
    //
    // 所以要按**来源**判，而不是只看精度：
    //   * 非 GPS（网络/基站/被动）的点，在「GPS 刚更新过」时一律丢弃 ——
    //     这才是「飞来飞去」的真正成因：GPS 在城市峡谷里一闪一断，
    //     粗点就在缝里把标记拉走再拉回，来回横跳；
    //   * GPS 真的停了 [_kCoarseHoldSec] 秒以上（室内/隧道）才允许粗点推动标记
    //     —— 宁可把它当「最后的保底」，也不能让它参与每一次抖动；
    final coarse = !lastKnown && (source == 'network' || source == 'passive');
    // ── 粗定位点绝不许覆盖「佳明给的位置」──
    //
    // ⚠ 这一条必须写在 `coarse` **声明之后**：第一版我把它插在 `_onFix` 开头
    // （紧挨着「佳明让位」那条），本机 `dart format` 看不出问题，CI 的 analyze
    // 直接报 `referenced_before_declaration` + `read_potentially_unassigned_final`
    // —— 用到的变量要先声明，这种错误只能靠编译发现，别凭印象插代码。
    //
    // 为什么要挡：佳明**不新鲜**（活动结束 / 链接过期）时手机 GPS 会接回来，这是对的；
    // 但**粗定位**不行 —— 它会拿一个偏几百米的基站质心去替换手表给的位置，而此刻
    // 上报横杠多半显示着正常的倒计时（beaconPhase = counting），
    // 用户完全看不出「正在发一个错坐标」。宁可保持上一个（手表的）位置，等真 GPS 接回来。
    if (coarse && garmin.on) return;
    if (coarse) {
      final gapSec = _lastFixTime == null
          ? 1 << 30
          : DateTime.now().difference(_lastFixTime!).inSeconds;
      final jumpKm = _lastFixLat == null
          ? 0.0
          : haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      // ① GPS 仍新鲜 → 粗点是噪声（**这就是「飞来飞去」的主因**）
      // ② GPS 已停更很久，而粗点自己一口气跳出去 [_kCoarseJumpKm] 以上 →
      //    不是一个可信的「原地兜底」，而是换个 Wi-Fi 就跳到街对面基站去了
      if (gapSec < _kCoarseHoldSec || jumpKm > _kCoarseJumpKm) {
        _log(
          LogLevel.debug,
          '定位',
          '忽略粗定位点（来源 $source）：'
          '距上次 GPS ${gapSec}s / 位移 ${jumpKm.toStringAsFixed(2)}km',
        );
        _notify();
        return;
      }
    }

    // 自适应采样：吃原始 GPS 点（速度/位移/精度），静止或低频运动时降频。
    if (!coarse && !lastKnown) {
      _adaptGpsSampling(
        lat: lat,
        lng: lng,
        speed: speed,
        accuracy: accuracy,
      );
      _maybeFeedK10Position();
    }

    // 传感器辅助：拉一次最新的加速度计/指南针状态。
    // 同一次定位只拉这一次 —— 后面的静止判定与航向补正共用它，
    // 不为「用两次」而做两次平台通道往返。
    final motion = sensorAssist
        ? await MotionService.instance.refresh()
        : MotionSample.unknown;
    // 计步（issue #22-2）：步数不是「传感器辅助」的一部分 —— 它不参与定位判定，
    // 但同一次采样里就有，所以在这里顺带同步一次。
    // ⚠ 必须**在 sensorAssist 之外**也拿：关掉传感器辅助的用户同样会想要步数。
    // 这里 await 掉（而不是 unawaited）是为了**确定性**：不 await 的话 `_syncSteps()`
    // 读到的还是上一次的采样，步数会慢一拍（观感上像「计步不灵」）。
    if (!sensorAssist) await MotionService.instance.refresh();
    _syncSteps();

    // ── 位置跳变守卫：不要用「瞬移的点」污染轨迹 ──
    //
    // 症状（用户报的）：轨迹每隔一会儿跳回一个旧位置、再跳回当前位置，来回横画。
    // 根因在 Android 侧（系统缓存的位置被当成实时定位、每 10 秒上报一次），已在那里
    // 修掉；这里守的是同一类问题的**其它来源**（网络定位漂移、IP 定位、跨平台差异）。
    //
    // 判据是「**短时间内**跨很远」：距上一轨迹点不到 [_kFixJumpWindowSec]、位移又超过
    // [_kFixJumpKm] 才算可疑 —— 单看距离会误伤「停车几小时后开出去」这种合法位移。
    // 可疑点先**只更新标记、不写轨迹**，连续 [_kFixConfirmNeed] 次都落在同一处
    // （彼此相距 < [_kFixConfirmKm]）才认账。
    //
    // 为什么用「连续确认」而不是直接丢弃：真的换了地方也必须能恢复，否则轨迹会永远
    // 卡在旧位置。确认后**清空轨迹从新位置重画**，而不是画一条横跨两地的直线 ——
    // 那条线是假的，比没有轨迹更误导。
    // 参照点是**上一次被接受的实时定位**，不是 `myTrack.last`：
    //   * 静止时不再写轨迹点 → myTrack.last 可能已经是几小时前的点，那时
    //     gapSec 必然超窗、守卫**整个失效**（正是本次改动引入的回归）；
    //   * myTrack 为空时（刚启动、清空数据、刚确认过跳变）原本完全没有守卫。
    if (!lastKnown && !coarse && _lastFixLat != null) {
      final dKm = haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      // 「短时间内」跨很远才算跳变：中间本来就隔了很久的话，多半是合法位移
      // （设备刚开、GPS 丢了一阵），那种情况宁可画一条跨越空档的线，也别把轨迹清掉。
      final gapSec = DateTime.now().difference(_lastFixTime!).inSeconds;
      if (dKm > _kFixJumpKm && gapSec < _kFixJumpWindowSec) {
        final nearPending = _pendingFixLat != null &&
            haversine(_pendingFixLat!, _pendingFixLng!, lat, lng) < _kFixConfirmKm;
        if (nearPending) {
          _pendingFixCount++;
        } else {
          _pendingFixLat = lat;
          _pendingFixLng = lng;
          _pendingFixCount = 1;
        }
        if (_pendingFixCount < _kFixConfirmNeed) {
          _log(
            LogLevel.info,
            '定位',
            '疑似跳变，暂不记录：距上次可信位置 ${dKm.toStringAsFixed(1)}km'
                '（第 $_pendingFixCount 次，连续 $_kFixConfirmNeed 次一致才接受）',
          );
          // 标记也不动：先按「上一次可信位置」显示，避免地图上的「我」乱跳
          _notify();
          return;
        }
        _log(
          LogLevel.info,
          '定位',
          '位置确认已变化（${_pendingFixCount} 次一致）：轨迹从新位置重新开始',
        );
        myTrack.clear();
        _pendingFixLat = null;
        _pendingFixLng = null;
        _pendingFixCount = 0;
      } else {
        // 正常位移：清掉疑似计数
        _pendingFixLat = null;
        _pendingFixLng = null;
        _pendingFixCount = 0;
      }
    }

    // ── 最后一道闸：缓存位置只在「还没有过实时定位」时用 ──
    //
    // 原生侧在服务运行期间也会挡缓存点（Android 的 hasLiveFix），但**前台服务
    // 重启后那个标记会归零**（比如系统回收、切回前台重连），于是它可能再次放行
    // 一个几分钟前的缓存位置；而上层如果照收，标记就会被拉回旧位置 ——
    // 症状正是用户报过的「轨迹跳回初始点」。这里记住「已经有过实时定位」，把这条
    // 路径彻底封掉：缓存点此后只用来保证「有东西可显示」，不再改标记。
    if (lastKnown && _hadLiveFix) {
      _log(LogLevel.debug, '定位', '已有实时定位，忽略系统缓存位置');
      return;
    }

    // ── 静止防抖（A+B）：见 lib/pos_quality.dart 的 [SelfFixFilter] ──
    //
    // 定位**源头**只负责「把明显不可信的点丢掉」（Android 侧 150m 精度门控、
    // 网络点只在 GPS 停更时兜底、缓存点只在无实时定位时用）；而「可信但抖」
    // 的点一直没人管 —— 静止时 GPS 在 20~150m 之间飘是常态，轨迹会被画成一小团
    // 毛线球，信标上报的坐标也跟着哆嗦。这里做的就是把「可信但抖」修平。
    //
    // 只对**实时定位**做防抖：缓存位置（lastKnown）不是实时点，IP 定位是城市级
    // 粗点 —— 两者都不该进滑动窗口（会把中位数拉跑），也不该影响静止判定。
    final out = (lastKnown || coarse)
        ? (lat, lng, false)
        : _selfFilter.feed(
            lat,
            lng,
            speed * 3.6,
            accuracy,
            sensorMoving: motion.moving,
          );
    final outLat = out.$1;
    final outLng = out.$2;
    final still = out.$3;

    final first = !myHasFix;
    myLat = outLat;
    myLng = outLng;
    myAlt = alt;
    myHasFix = true;
    // 缓存点（lastKnown）不算「刚定位」，只更新真实点的时间，避免「拿旧点当新定位」。
    if (!lastKnown) myFixAt = DateTime.now();
    // 收到**本轮的**定位（含用户显式选用的网络定位）→ 上报闸打开。
    // ⚠ `lastKnown` 是系统缓存点，不算「重新获取到的位置」：它只让标记有东西
    // 可显示，绝不能据此上报（见 [myPositionReportable] 与用户报的
    // 「定位没开却报出错位置」）。
    if (!lastKnown) _pendingSavedPos = false;
    myFixCoarse = coarse;
    // 粗定位的精度**不能照抄系统自报值**：它常报 20~40m 却实际偏几百米，
    // 于是精度圈画得像 GPS 一样小，反而更骗人。给一个诚实的下限。
    myAccuracy = coarse
        ? (accuracy > _kCoarseAccuracyFloorM ? accuracy : _kCoarseAccuracyFloorM)
        : (accuracy > 0 ? accuracy : 0);
    // 卫星数：只认**实时**定位 —— 缓存点（lastKnown）带的是几小时前那份星数，
    // 把它写进信标等于向全网报一个当下的假数据。null（平台不给）与 0（真没星）
    // 在这里都如实传播，发不发由 _beaconComment 决定（只发 > 0）。
    if (!lastKnown) mySats = satellites;
    if (!lastKnown && !coarse) {
      // 只有实时 **GPS** 才推进参照点与「有过实时定位」标记；
      // 缓存位置与粗定位都不算数（否则粗点会成为后续跳变判断的基准，
      // 把「GPS 回来时归位」也误判成一次跳变）。
      _lastFixLat = outLat;
      _lastFixLng = outLng;
      _lastFixTime = DateTime.now();
      _hadLiveFix = true;
    }
    // 速度 m/s → km/h；方位角度。
    // 静止时 GPS 也返回 speed=0/bearing=0，正常上报（000/000 表示静止）
    //
    // 粗定位**不更新速度与航向**：基站/Wi-Fi 定位没有多普勒，speed 常为 0、
    // bearing 常为 0（或上一次的残值）。照收会让信标误报「静止/朝北」，
    // 也会把沉浸页的航向朝上判定带偏。宁可沿用上一次 GPS 的值。
    if (!coarse) {
      mySpeed = speed * 3.6;
      // 航向：低速时 GPS 的 course 不可信（多普勒解不出方向，常为 0 或不更新），
      // 用指南针补正；正常行驶时仍用 GPS —— 磁力计在城里靠近铁/电机时会被干扰，
      // 高速下反而是 GPS 更可靠。阈值 3km/h：步行/推车/慢骑覆盖，跑步以上交给 GPS。
      if (bearing >= 0) myCourse = bearing;
      if (motion.hasCompass &&
          motion.heading >= 0 &&
          motion.moving &&
          mySpeed! < 3.0) {
        myCourse = motion.heading;
      }
      // 转弯打点的航向样本（见 lib/turn_dot.dart）：只喂**真的在行驶**时的航向 ——
      // 停着不动时 course 是噪声（多普勒解不出方向），喂进去等于给那道物理门送野值。
      // 上报那一刻还有一道独立的速度闸（见 _tickTimer 里的判断），这里先用同一个
      // 门限把样本筛掉 —— 两者是同一个常量，不会漂移。
      if ((mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
        _turnDot.onCourse(myCourse, DateTime.now());
      }
    }
    locStatus = coarse ? '网络定位（粗）' : (still ? '静止' : '已定位');
    // 记录我的轨迹
    //
    // 三道门（缺一道就会出问题）：
    //   ① `lastKnown` 不写 —— 缓存点可能几小时前、甚至在另一个城市；
    //   ② **静止不写** —— 否则 GPS 抖动会被画成一团毛线球（这正是本次要修的）；
    //   ③ 精度太差（> [SelfFixFilter.trackAccuracyLimitM]）不写 ——
    //      弱信号下的点没信息量，只会把轨迹拉得东倒西歪。
    // 抽稀门限**按速度自适应**（见 PosQuality.trackMinDistM）：固定 20m 在步行时
    // 太粗、在高速时又太细。注意这只管**自己**的轨迹 —— 接收台站回到固定 20m
    // 的朴素行为（见 _upsertStation 顶部说明）。
    //
    // 落点判据是**两条任一**（见 PosQuality 里那两个常量）：
    //   * 位移 > 速度门限  → 拐弯不会被切角；
    //   * 距上个点 ≥ 最大间隔且确实挪了  → 慢速也有稳定密度。
    // 只有前一条时，速度越低点越疏（步行 8m 要 5.8s），而慢速正是用户最想
    // 看清细节的时候 —— 那条「保底」就是为此加的。
    final last = myTrack.isEmpty ? null : myTrack.last;
    // 弱信号（卫星少 / 精度差）：开了「强制网络上报」就不管，没开就把点放稀，
    // 精度差到没参考价值时干脆不记 —— 等下一次有效定位再接着画。
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracy);
    final weakGate = weak && !beaconForceCoarse;
    if (!lastKnown &&
        !coarse &&
        !still &&
        accuracy <= SelfFixFilter.trackAccuracyLimitM &&
        !(weakGate && accuracy > PosQuality.weakSkipAccuracyM)) {
      var minDistM = PosQuality.trackMinDistM(speedKmh: speed * 3.6);
      var gapNeed = PosQuality.trackMaxGapSec;
      if (weakGate) {
        minDistM = math.max(minDistM, PosQuality.weakTrackMinDistM);
        gapNeed = PosQuality.weakTrackMinGapSec;
      }
      final movedM = last == null
          ? double.infinity
          : haversine(last.lat, last.lng, outLat, outLng) * 1000;
      final gapSec = last == null
          ? double.infinity
          : DateTime.now().difference(last.time).inSeconds.toDouble();
      final keepAlive =
          gapSec >= gapNeed && movedM >= PosQuality.trackMinMoveM;
      if (last == null || movedM > minDistM || keepAlive) {
        myTrack.add(TrackPt(outLat, outLng, DateTime.now()));
        if (myTrack.length > maxTrackPts) {
          myTrack.removeRange(0, myTrack.length - maxTrackPts);
        }
        // 个人历史台账（按天落盘）与屏幕轨迹分开写：只在「确实在动」时
        // 记，并带上速度/航向/精度，供事后按天统计里程与速度；
        // 有心率读数（心率带 / 佳明）就一并记下，供事后画心率折线（issue #17）。
        // 记录开关默认关（[trackLogOn]）—— 没打开就不往台账里写。
        if (trackLogOn) {
          TrackLogStore.instance.record(
            lat: outLat,
            lng: outLng,
            speedKmh: speed * 3.6,
            course: myCourse,
            alt: alt,
            accuracyM: accuracy,
            hr: myHr,
          );
        }
        // 里程与轨迹点同门限累计（见 _addMileage）：只在有上一个点时才有位移
        if (last != null) _addMileage(movedM / 1000.0);
      }
    }
    // 过滤中心跟随我的位置
    //
    // **粗定位不推动过滤中心**（v1.6.163）：过滤串按 0.01°（约 1.1km）取整，
    // 粗点漂移几百米到 1km 就可能越过一条边界，而过滤串一变就会触发
    // [reconnect]（见 [_refreshFilter]）—— 拿一个几百米精度的点去换一次整条
    // 链路的重连，代价与收益完全不成比例。
    if (filterFollow && !coarse) {
      // 必须用**防抖后**的坐标：写成 `lng`（原始值）会让 APRS-IS 过滤中心
      // 拿「平滑过的纬度 + 未平滑的经度」去算，两轴不同步 —— 过滤中心自己
      // 就会抖，而它会触发重连（见 _refreshFilter）。
      filterLat = outLat;
      filterLng = outLng;
    }
    if (first) {
      _log(
        LogLevel.info,
        '定位',
        '首次定位 ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} 网格 $myGrid',
      );
    }
    _notify();
    _updateNotification();
    // 有定位点时顺手刷一下电量（真正的节流在 _refreshBattery 里）。
    // 注意它**不再**是唯一的刷新点：定位会停，电量不会停。
    unawaited(_refreshBattery());
  }

  // ─── 信标（定位上传） ───
  /// 手动“立即上报”：无论自动信标是否开启都会发送一次
  /// 手动上报提示里的「实际附带了什么」。
  ///
  /// 用户问过「手动上报…没有附带心率？」—— 而提示那时只说网格，看不出带了什么。
  /// 这里如实列出：心率（有读数且开关开）／未附带心率（开关关或没读数）。
  String get beaconAttachedDetail {
    final l = l10n;
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      return l.beaconAttachedHr('$myHr bpm');
    }
    return l.beaconAttachedNone;
  }

  void sendBeacon() {
    _sendBeaconNow(force: true);
  }

  /// [force] 为 true 时忽略信标总开关（仅手动上报用）；
  /// 自动定时上报调用时不带 force，受 beaconEnabled 门控。
  void _sendBeaconNow({bool force = false}) {
    // ⚠ 这里必须是 [myPositionReportable] 而不是 [myHasFix]：后者含着
    // 「上次保存的位置」，用户报的「定位没开却报出错位置」正是它造成的
    // （系统的上次位置 / 磁盘存档都会把它置真）。手动上报也一样 —— 用户点的是
    // 「上报现在的位置」，而当前还没有本轮定位，那个坐标就是错的。
    if (!myPositionReportable) return;
    if (!force && !beaconEnabled) return;
    // 单独同意（协议 5.1 / 5.3）：没有对应范围的同意，一个字节都不发 ——
    // 自动、手动两条路都经过这里，所以这一个闸就够了。
    if (!consentSatisfied) {
      ensureConsent(beaconConsentScopes);
      return;
    }
    final lat = myLat!;
    final lng = myLng!;
    final raw = AprsFmt.position(
      myFullCall,
      lat,
      lng,
      beaconSymbolNow,
      ambiguity: beaconAmbiguity,
      comment: _beaconComment(),
      path: txPath,
    );
    if (usingK10) {
      if (_sendVia(srcK10, raw) == null) {
        _lastBeacon = DateTime.now();
        _lastBeaconLat = lat;
        _lastBeaconLng = lng;
        _turnDot.markSent();
      }
      _notify();
      return;
    }
    _pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'position',
        DateTime.now(),
        source: dataSource,
        info: '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} · 手动上报',
      ),
    );
    if (connected) {
      _sendRaw(raw);
      _lastTx = DateTime.now();
      // 手动上报也跟随：跟随模式的意义就是「App 发我就发」，
      // 不该因为按的是手动按钮就漏掉 K10 这一路。
      _k10FollowBeacon();
      // 记下「这个点真的发出去了」并交给地图标注（见 [beaconMarks]）。
      // 放在 connected 分支内：未连接时只是本地记录，不算「发送到服务器的点」。
      final mark = TrackPt(lat, lng, DateTime.now());
      final prev = beaconMarks.isEmpty ? null : beaconMarks.last;
      // 同一位置反复发（静止档 300s 一次）不必堆重叠标记，隔开才有信息量
      if (prev == null ||
          haversine(prev.lat, prev.lng, lat, lng) * 1000 >= 5) {
        beaconMarks.add(mark);
        if (beaconMarks.length > maxBeaconMarks) {
          beaconMarks.removeRange(0, beaconMarks.length - maxBeaconMarks);
        }
      } else if (beaconMarks.isNotEmpty) {
        // 位置没动：把旧标记的时间刷新成最近一次，避免它看起来「很旧」
        beaconMarks[beaconMarks.length - 1] = mark;
      }
      setConnStatus(
        usingTnc
            ? ConnPhase.positionSentTnc
            : (usingAudio
                ? ConnPhase.positionSentAudio
                : ConnPhase.positionSent),
        arg: myCall,
      );
    } else {
      setConnStatus(ConnPhase.demoBeacon);
    }
    beaconsSent++;
    _lastBeacon = DateTime.now();
    _lastBeaconLat = lat;
    _lastBeaconLng = lng;
    // 基准航向 ← 本次发出去时的**可信**航向，判据归零（见 lib/turn_dot.dart）。
    _turnDot.markSent();
    AchievementCenter.instance.bump('sendCoord'); // 坐标发送·请求打击
    _log(
      LogLevel.info,
      '信标',
      '已上报位置 网格 $myGrid'
          '${mySpeed != null && mySpeed! > 0 ? ' ${mySpeed!.toStringAsFixed(0)}km/h' : ''}'
          '${connected ? ' · 已发送' : ' · 未连接，仅本地记录'}',
    );
    _notify();
    _updateNotification();
  }

  /// 累加里程（公里）。只在**确实写了轨迹点**的两条路径（手机 GPS / 佳明）
  /// 调用 —— 与按天台账同源、同门限，静止抖动不会把里程越加越大。
  void _addMileage(double dKm) {
    if (!dKm.isFinite || dKm <= 0) return;
    tripMileageKm += dKm;
    totalMileageKm += dKm;
    _saveMileageThrottled();
  }

  /// 累计里程落盘节流（≥20s 一次）：定位回调约 1Hz，每次都写盘会抖动。
  void _saveMileageThrottled() {
    final now = DateTime.now();
    if (now.difference(_lastMileageSave).inSeconds < 20) return;
    _lastMileageSave = now;
    unawaited(_persistTotalMileage());
  }

  Future<void> _persistTotalMileage() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setDouble('totalMileageKm', totalMileageKm);
    } catch (_) {}
  }

  /// 本次里程归零（新一次信标上报会话开始时调用）。
  void _resetTripMileage() {
    tripMileageKm = 0;
  }

  /// 里程字段格式：<100km 保留 1 位小数，≥100km 取整
  /// （`TRV:12.3km` / `ODO:1234km`）。不带空格，避免把备注切得太碎。
  String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }

  /// 组装信标备注：高度(/A=英尺) + 速度/方位角 + 电量 + 心率 + 里程 + 自定义备注
  String _beaconComment() {
    // ── APRS 标准数据扩展：**整块紧贴，内部不得有空格** ──
    //
    // APRS101 第 9 章把这些字段规定为「固定长度的数据扩展」，直接拼在符号之后、
    // **彼此之间不用空格分隔**。现网样本也正是这样：
    //   `!3155.21N/12016.69ErPHG1460/A=000071`
    //   `!2155.17N/11052.40Eb000/000/A=000033`
    //   `!2305.90N/11318.59ErPHG4430 GuangZhou APRS Digi …`
    //
    // 一旦在扩展内部插了空格（如用户实测的 `000/000 PHG2130 /A=000033`），
    // 第三方解析器只认得出它前面那一段，**PHG 会被当成普通备注文字丢掉**：
    // 用参考实现 aprslib 解那条报文，结果里 `phg` 完全缺失、`PHG2130` 落进
    // comment；而本机 6 万余条现网报文里「扩展内部带空格」的样本是 **0 条**。
    // 回归测试见 test/beacon_format_test.dart「数据扩展必须整块紧贴」。
    final ext = StringBuffer();
    // 1) CsT：标准 course/speed 格式 ddd/sss（度/节，各 3 位）。
    // 必须位于扩展块**最前**（APRS101 规定），否则 aprs.fi 等第三方地图
    // 不会解析速度/方位角，会把它们当作普通备注文字显示（v1.6.119 踩过）。
    //
    // ⚠ **PHG 在场时 CsT 必须让位**（所以这里只算不写，写入在下面的 PHG 分支）：
    // 「最前」只有一个位置，而解析器只认最前面那一个字段 —— 参考实现 aprslib
    // 的 `parse_data_extentions()` 先匹配 `^\d{3}/\d{3}`，**一旦命中就只再看
    // DF report，根本不再去找 PHG**。实测（aprslib 0.7.2）：
    //   `…Eb000/000PHG2130/A=000033` → `phg` 缺失、`PHG2130` 落进 comment；
    //   `…EbPHG2130/A=000033`        → `phg=2130`、4 W / 6.1 m / omni ✓
    // 注意本函数开头那条「整块紧贴不插空格」并不能救「CsT 在前」这种 ——
    // 那是另一个独立的坑，两个都得满足才行。
    //
    // 取舍（写在这里是因为它是个**真实的功能损失**）：同时开了 PHG 的移动台，
    // aprs.fi 上就没有速度/方位角了。PHG 描述的是固定天线安装，与 CsT（移动台
    // 的速度/方位角）本就不是同一类台站；想要速度/方位角被解析，只能不填 PHG。
    String? cst;
    if (beaconIncludeSpeed &&
        beaconIncludeCourse &&
        myCourse != null &&
        mySpeed != null) {
      final crs = myCourse!.round().clamp(0, 359).toString().padLeft(3, '0');
      final kt = (mySpeed! * 0.539957)
          .round()
          .clamp(0, 999)
          .toString()
          .padLeft(3, '0');
      cst = '$crs/$kt';
    }
    // PHG 数据扩展（**固定 7 字节**）：功率 / 天线有效高度 / 增益 / 方向性。
    //
    // ⚠ **位置**：PHG 属于数据扩展块，必须与 CsT、`/A=` **紧贴**（无空格）地
    // 排在符号之后。标准报文形如
    //   `BI7KZM-13>APAVT7,WIDE1-1,qAS,BI7KZM-10:!2216.45N/11113.90ErPHG5950`
    // —— `!坐标/符号` 之后**紧接着**就是 `PHG5950`。第三方解析器（aprs.fi /
    // aprslib）只在「注释开头的数据扩展」位置上认 PHG，中间插空格或备注文字
    // 都会让 PHG 读不出来（用户报的「PHG 格式不规范」即此）。
    //
    // 为什么三项里填任一项就得连高度、方向性一起发：`PHGphgd` 在规范里是
    // **一个**字段，四个码位不可拆 —— 没有「只报功率」的写法。所以只要
    // [hasPhg] 成立，就按 [AprsPhg] 的量化表把四位一次编全；未填的项落在
    // 0 档（功率 0 W、高度 10 英尺），设置页会把该档实际值回显出来。
    if (hasPhg) {
      // PHG 占扩展块首位 —— 这是第三方唯一认它的位置（CsT 已在上面让位）。
      ext.write(AprsPhg.encode(
        watts: beaconPowerW ?? 0,
        heightFeet: beaconAntennaHeightFt ?? 0,
        gainDb: beaconGainDb ?? 0,
      ));
    } else if (cst != null) {
      ext.write(cst);
    }
    // 高度：数据扩展 `/A=aaaaaa`（**英尺**，APRS101 第 6 章原文：
    // "The comment may contain an altitude value, in the form /A=aaaaaa,
    //  where aaaaaa is the altitude in feet"）。
    //
    // 取 [effectiveAltM]：手填海拔优先，否则跟随定位 —— 单一出口，
    // 与设置页的回显同源，不会「显示一个值、发另一个」。
    final alt = effectiveAltM;
    if (alt != null && alt >= 0) {
      final ft = (alt / 0.3048).round().clamp(0, 999999);
      ext.write('/A=${ft.toString().padLeft(6, '0')}');
    }

    // 扩展块整块作为**第一段**，之后才是可读备注（APRS 没有标准字段的那些：
    // 电量 / 心率 / 里程 / 用户备注）—— 它们之间照常用空格分隔。
    final parts = <String>[];
    if (ext.isNotEmpty) parts.add(ext.toString());
    if (onAirOn && onAirFreq.isNotEmpty) {
      final token = onAirInfo.encode();
      if (token.isNotEmpty) {
        // 兼容 2.1.5 及更早：它们只认 `OAF:` 私有段。
        // 标准 AFRS 段仍在最前面（电台 TUNE/QSY 只读最前面）。
        parts.add(onAirLegacyCompat
            ? '$token ${onAirInfo.encodeLegacy()}'
            : token);
      }
    }
    if (beaconIncludeBattery && _battery >= 0) {
      parts.add('Bat:$_battery%');
    }
    // 心率：HR=nn。APRS 没有正式字段，`HR=` 是通行写法（第三方地图当备注显示）。
    // 只在**真有读数**时发：没读数时发 HR=0 会让收端以为「心率 0」而不是「没测」。
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      parts.add('HR=$myHr');
    }
    // 里程：TRV=本次（信标本次开启起）、ODO=累计总里程。非标准 APRS 字段，
    // 默认关；用户开启后才附上（见 beaconIncludeTripMileage / ...TotalMileage）。
    if (beaconIncludeTripMileage) {
      parts.add('TRV:${_fmtMileageField(tripMileageKm)}');
    }
    if (beaconIncludeTotalMileage) {
      parts.add('ODO:${_fmtMileageField(totalMileageKm)}');
    }
    // 步数：非标准字段（与 TRV/ODO 同类），默认关。只在**真的有步数**时发 ——
    // 发 `STEPS=0` 会让收端以为「他一步没走」，而实际可能只是没授权/没传感器。
    if (beaconIncludeSteps && stepsToday > 0) {
      parts.add('STEPS=$stepsToday');
    }
    // 卫星数：非标准字段（与 STEPS= 同类），默认关。
    // 值与来源同源（见 [mySats]）：手机 GPS（Android）或外接模组都行，
    // 来源不说就**不发** —— 发 `SAT=0` 会让收端以为「一颗星都没有」，
    // 而实际可能只是这个平台不给这个字段。
    if (beaconIncludeSats && (mySats ?? 0) > 0) {
      parts.add('SAT=$mySats');
    }
    // 电脑负载：非标准字段（同 SAT= / STEPS=），只在桌面平台且真读到值时发。
    // 读不到就不发 —— 发 `CPU=0%` 会被当成「这台机器闲着」。
    if (beaconIncludeDeskLoad) {
      final u = DesktopMetrics.latest;
      final cpu = u?.cpu;
      final mem = u?.mem;
      if (cpu != null && cpu >= 0) parts.add('CPU=$cpu%');
      if (mem != null && mem >= 0) parts.add('MEM=$mem%');
    }
    if (myComment.trim().isNotEmpty) {
      parts.add(myComment.trim());
    }
    // 卫星 QSO：`OAS:星名:HHMMZ`，单独一段（非标准，本 App 自己读）。
    final sat = satQso;
    if (sat != null) parts.add(sat.encode());
    // 版本号/平台**不再**放在位置数据包备注里（会污染第三方地图上的备注），
    // 改由状态数据包上报：`>APRSlocus CONNECT vX.Y.Z 平台`。
    return parts.join(' ');
  }

  // ─── 连接 ───
  Future<void> reconnect() async {
    // 刻意**不**作废「开始上报」确认：用户点「重连」是修复现有的这条连接
    // （应用新过滤/新参数），不是要开一次新会话 —— 掉线自愈不该让他重新确认
    // （用户要求：「计划外断开可以直接重连」）。
    _userDisconnected = false;
    _reconnectTimer?.cancel();
    _lastFilter = ''; // 重置，确保下次连接后更新
    // 多选：逐条重启，互不影响 —— 只重启「发射来源」会让另一条链路
    // 停在坏状态（用户看到「重连了但还是收不到」）
    if (audioOn) {
      // 音频：重开采集并重建解调器（采样率可能刚改过）
      await audio.restart();
      _setLinkUp(srcAudio, audio.connected);
      if (audio.connected) {
        setConnStatus(ConnPhase.audioConnected,
            arg: '${audio.config.afsk.sampleRate}Hz');
      }
    }
    if (tncOn) {
      // TNC：重启链路（断开重连并重下发 KISS 参数）而不是只重开套接字
      await tnc.restart();
      _setLinkUp(srcTnc, tnc.connected);
      if (tnc.connected) {
        setConnStatus(ConnPhase.tncConnected,
            arg: tnc.device?.label ?? '');
      }
    }
    if (pkwdwplOn) {
      // PKWDWPL：只要断连重连（没有参数需要重下发）
      await pkwdwpl.restart();
      _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    }
    if (nmeaGpsOn) {
      // 外接 GPS：同样只需断连重连（模组不接受任何指令）
      await nmeaGps.restart();
      _setLinkUp(srcNmeaGps, nmeaGps.connected);
    }
    if (boxOn) {
      await box.restart();
      _setLinkUp(srcBox, box.connected);
    }
    if (k10On) {
      await k10.restart();
      _setLinkUp(srcK10, k10.connected);
    }
    if (!aprsIsOn) {
      _notify();
      _updateNotification();
      return;
    }
    aprs.disconnect();
    connected = false;
    _notify();
    _updateNotification();
    await _connect();
  }

  Future<void> toggleConnect() async {
    // 判据用 anyLinkUp：多选模式下「发射来源断了但别的还连着」时，
    // 用户点这个按钮的意图仍然是「全部断开」，而不是再连一次。
    if (anyLinkUp) {
      // 计划内断开：压住自动重连，并作废「开始上报」确认（下次连接重新确认）。
      _plannedLinkChange(disconnecting: true);
      _reconnectAttempt = 0; // 手动断开，重置重试计数
      k10.stopAutoBeacon();
      _reconnectTimer?.cancel();
      if (aprsIsOn) aprs.disconnect();
      if (acnOn || isUp(srcAcn)) _dropAcn();
      if (tncOn || isUp(srcTnc)) await tnc.disconnect();
      if (audioOn || isUp(srcAudio)) await audio.disconnect();
      if (pkwdwplOn || isUp(srcPkwdwpl)) await pkwdwpl.disconnect();
      _linkUp.clear();
      _refreshConnected();
      setConnStatus(ConnPhase.manual);
      _notify();
      _updateNotification();
      return;
    }
    // ── 数据与网络使用告知：**连接服务器前必须先签署**（用户协议 2.4/2.5）──
    // 闸门放在这里而不是各个按钮上：连接入口有 7 处（首页、面板、设置、shell…），
    // 只有放在 toggleConnect 里才是"一个口子"，不会漏。
    if (!dataNoticeAccepted) {
      pendingDataNotice = true;
      _notify();
      return;
    }
    // ── 服务器地址没填：连不上去，先把原因说出来（用户要求：同 Passcode 填 -1 的
    // 验证提示一样，要「提示原因 + 提示配置」）──
    //
    // 拦在这里而不是让 `aprs.connect()` 去失败：地址为空时它只会拿到一个主机名
    // 解析错误，用户看到的是「正在连接…」转几圈然后自动重试，界面上没有一句
    // 能读的说明。而且这一拦**不消耗**「开始上报」的确认（[beaconArmed] 不动）。
    if (connectBlockedNoServer) {
      markConnectNoServer();
      return;
    }
    _plannedLinkChange(disconnecting: false);
    await _connect();
  }

  void _onAprsLine(String line,
      {required bool rf, String source = 'local', bool fromAcn = false}) {
    _rxSource = source;
    if (fromAcn && _isMainMirror(line)) return;
    if (fromAcn && !line.startsWith('#')) acnRx++;
    if (!fromAcn) _noteMainLine(line);
    if (!fromAcn) {
      if (rf) {
        _gateRfToIs(line, source: source);
      } else if (source == srcAprsIs) {
        if (_igateIsVerified && !passcodeInvalid) _observeInternetForGate(line);
        _gateIsToRf(line);
      }
    }
    // 简单解析收到的 APRS 帧
    try {
      if (line.startsWith('#')) {
        // 副链路有它自己的 passcode，它的 logresp 不能去动主链路的横幅，
        // 但要记进自己那一行，否则口令填错时卡里永远显示「已连接」。
        if (fromAcn) {
          _noteAcnServerLine(line);
          return;
        }
        // 服务器握手响应：# logresp {call} verified / unverified
        final lm = RegExp(
          r'#\s*logresp[:\s]*(\S+)\s+(unverified|verified)',
          caseSensitive: false,
        ).firstMatch(line);
        if (lm != null) {
          final status = lm.group(2)!.toLowerCase();
          if (!rf && source == srcAprsIs) {
            _igateIsVerified = status == 'verified' &&
                lm.group(1)!.toUpperCase() == myFullCall.toUpperCase();
          }
          if (status == 'unverified') {
            passcodeInvalid = true;
            _log(LogLevel.warn, '连接', '登录未验证：passcode 或账号口令可能不对（unverified）');
            if (connected) {
              setConnStatus(ConnPhase.unverified);
              _notify();
              _updateNotification();
            }
          } else {
            passcodeInvalid = false;
            _log(LogLevel.info, '连接', '登录已通过服务器验证');
          }
        }
        return; // 注释/服务器消息
      }
      // 拆报文头 → 源 / 信息体 / 路径 / 目的呼号，并解第三方包（DTI `}`）。
      // 共用一个出口：解包与否直接决定类型判定、消息归属与台站名。
      final outer = _splitTnc2Header(line);
      final hdr = _unwrapThirdParty(outer);
      if (hdr.src.isEmpty) return;
      final src = hdr.src;
      final body = hdr.body;
      final path = hdr.path;
      final toCall = hdr.toCall;
      final relay = hdr.relay;
      if (!fromAcn) {
        _observeRf(line, '${hdr.src}>${outer.toCall}:${hdr.body}',
            rf: rf, source: source);
      }
      // 射频上听到的台站记入「听到过」列表 —— 双向网关据此判断
      // 一条互联网消息值不值得占用射频时隙。
      // 记的是**外层发射台**：第三方包里的台站不是射频上直接听到的，
      // 拿它去判断「值不值得转发」会让网关把消息发在没人听的链路上。
      if (rf) _noteHeard(line, source);
      // 类型判定与「手动注入」共用同一个出口（见 _packetType）：
      // 两处各写一份 DTI 表必然走偏 —— 已经偏过一次（同一个包，注入显示
      // 「未知」、真机显示「消息」，v1.6.175 的测试当场抓到）。
      final type = _packetType(body);
      var info = body;
      // 多跳转发识别：记录转发路径（如 WIDE1-1,WIDE2-1 或数字中继）
      if (path.isNotEmpty &&
          path.toUpperCase() != 'APRS' &&
          path.toUpperCase() != 'TCPIP*') {
        // 转发路径作为附加信息展示，不覆盖原 info
        info = '$info  ·  [via $path]';
      }

      // APRSlocus 状态包：>APRSlocus CONNECT vX.Y.Z 平台
      // （版本号自 v1.6.80 起从位置包移到这里，见 _mergeApStatus）
      if (body.startsWith('>')) {
        // 独立状态报文（DTI `>`）的文本落进台站，供台站详情 / 地图信息窗显示。
        final stText = _statusTextOf(body);
        if (stText != null) {
          final si = stations.indexWhere((s) => s.call == src);
          if (si >= 0) {
            stations[si].statusText = stText;
            _stationsDirty = true;
          }
        }
        _mergeApStatus(src, body);
      }

      // FMO 状态包：>地区,状态,在线/峰值,描述（路径含 APFMO）
      if (body.startsWith('>') && line.contains('APFMO')) {
        final fmo = _parseFmoStatus(body);
        if (fmo != null) {
          _upsertFmoStatus(src, fmo);
          info = fmo.entries.map((e) => '${e.key}:${e.value}').join(' · ');
        }
      }

      // APRS 遥测采样：`T#sss,a1..a5,bbbbbbbb`
      if (body.startsWith('T#')) {
        final t = parseTelemetryReport(body, call: src);
        if (t != null) {
          final cur = _telemetry.putIfAbsent(src.toUpperCase(), () => t);
          if (!identical(cur, t)) cur.copyReport(t);
          _trimTelemetry();
          info = '遥测 T#${t.sequence}';
          _notify();
        }
      }

      final telemetryMeta = body.startsWith(':') && _applyTelemetryMeta(body);
      if (telemetryMeta) info = '遥测定义';

      // 收到的 APRS 消息 → 仅处理发给本机的 + 自动回 ack
      if (!telemetryMeta && body.startsWith(':')) {
        final parsed = _parseIncomingMessage(src, body);
        if (parsed != null) {
          info = parsed.$1;
          _log(LogLevel.info, '消息', '收到 $src：${_trunc(parsed.$1)}');
          // 应用在后台时发系统通知提醒；前台由消息页展示
          final state = WidgetsBinding.instance.lifecycleState;
          if (state == AppLifecycleState.paused ||
              state == AppLifecycleState.inactive) {
            // 判断是否是群聊消息（addressee 是群呼号）
            String? groupName;
            final colon = body.indexOf(':');
            if (colon > 1) {
              final addressee = body.substring(1, colon).trim();
              for (final g in chatGroups) {
                if (g.groupCall.toUpperCase() == addressee.toUpperCase()) {
                  groupName = g.name;
                  break;
                }
              }
            }
            if (groupName != null) {
              loc.showMessageNotification('群·$groupName', parsed.$1);
            } else {
              loc.showMessageNotification(src, parsed.$1);
            }
          }
          // 自动 ack（标准：{id 需要 ack，{id_ 不需要 ack）
          final ackId = parsed.$2;
          if (ackId != null && rf &&
              const [srcTnc, srcAudio, srcK10].contains(source)) {
            bool enabled() => switch (source) {
              srcTnc => tnc.config.autoAck,
              srcAudio => audio.config.autoAck,
              // K10 的 ACK 也是真实发射：和转发一样要本次连接的显式授权。
              _ => _k10AutoRfAck && (_k10ForwardArmed || k10GlobalTxReady) &&
                  k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.autoReply) == '0',
            };
            if (enabled() &&
                body.startsWith(':${myFullCall.padRight(9)}:') &&
                RfRelay.validCall(src) &&
                RegExp(r'^[A-Za-z0-9]{1,5}$').hasMatch(ackId)) {
              final ack = '$myFullCall>APALOC::${src.padRight(9)}:ack$ackId';
              final frame = Ax25.encodeTnc2(ack);
              if (frame != null) _relayRf(frame, ack, source, enabled, ack: true,
                  dedupe: const Duration(seconds: 15));
            }
          } else if (ackId != null && source != srcK10 && msgLinkUp && _autoAckEnabled) {
            // ack 包不带消息 ID，防止对方无限 ack 我们的 ack
            final ack = '$myFullCall>$_destHeader::${src.padRight(9)}:ack$ackId';
            _sendRawMsg(ack);
            _pushPacket(
              Packet(
                ack,
                myFullCall,
                'APRS',
                'message',
                DateTime.now(),
                source: dataSourceMsg,
                info: '自动 ack → $src ($ackId)',
              ),
            );
          }
        }
      }

      // 解码位置数据包 → 更新/添加台站到地图
      // 注意：呼号可带 ssid 后缀（如 BV2AAA-9），必须解析
      // 位置包：!/=/（含压缩、非压缩）+ /@（带时间戳）+ '`（Mic-E，纬度编码在目的呼号）
      if (_isPositionBody(body)) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          _upsertStation(
            src,
            p,
            raw: line,
            path: path.isEmpty ? null : path,
            toCall: toCall,
            fromServer: fromAcn,
            // 链路是那条，来源就是那条：主链路 aprsis、第二条 acn、
            // 电台链路 tnc / audio（`source` 本来就是这几项）。
            via: fromAcn ? srcAcn : source,
          );
          info =
              '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
              '${p.speed != null ? ' · ${p.speed!.toStringAsFixed(0)}km/h' : ''}'
              '${path.isNotEmpty ? ' · [via $path]' : ''}';
        } else {
          info = '位置包(未解析: 压缩格式或异常)';
          _log(LogLevel.debug, '解析', '位置包解析失败: $src ${_trunc(body)}');
        }
      }

      // 第三方包：把「谁转递的」补进信息栏。放在最后统一加 —— 上面几个分支
      // （消息 / 位置 / FMO）都会重写 info，加早了会被冲掉。
      // 信息栏有 80 字上限，长报文的这行说明会被截掉，所以**完整原文**
      // 始终留在 `raw` 里（长按复制 / 原始模式可见）。
      if (relay.isNotEmpty) info = '$info  ·  [转递 $relay]';

      _pushPacket(
        Packet(
          line.trim(),
          src,
          'APRS',
          type,
          DateTime.now(),
          // 标出这条是从哪条链路收到的（APRS-IS / TNC / 声卡）
          source: _rxSource,
          info: info.length > 80 ? info.substring(0, 80) : info,
        ),
      );
    } catch (e) {
      _log(LogLevel.debug, '解析', '数据包处理异常: $e');
    }
  }

  /// 位置包的 DTI：`!` `=` 无时间戳、`/` `@` 带时间戳、`'` `` ` `` Mic-E
  /// （Mic-E 的纬度编在目的呼号里，故解析时要一并传 dest）
  static bool _isPositionBody(String body) =>
      body.startsWith('!') ||
      body.startsWith('=') ||
      body.startsWith('/') ||
      body.startsWith('@') ||
      body.startsWith("'") ||
      body.startsWith('`');

  static String _packetType(String body) {
    if (body.startsWith(':')) return 'message';
    if (body.startsWith('_')) return 'weather';
    if (body.startsWith('>')) return 'status';
    // APRS101 §13 遥测数据
    if (body.startsWith('T#')) return 'telemetry';
    // 对象报告（APRS101 §11）：不分类的话它落到「位置」，数据包页的
    // 「对象」筛选就永远筛不出东西（对象包全被当成了位置）。
    if (body.startsWith(';')) return 'object';
    return 'position';
  }

  /// APRS 状态报文的时间戳形式：`DDHHMMz` / `HHMMSSh` / `DDHHMM/`，共 7 字符。
  static final RegExp _statusTimeRe = RegExp(r'^\d{6}[zZhH/]');

  /// 从状态报文信息字段（`>` 开头）里取出**可读的状态文本**。
  ///
  /// 两种形态（APRS101 §16）：
  ///   * `>文本` —— 无时间戳；
  ///   * `>DDHHMMz文本` —— 带 7 字符时间戳，时间戳不属于状态内容，要剥掉；
  ///     否则详情页会显示成 `071430zPowered by ...` 这种读不通的样子。
  ///
  /// 返回 null 表示这条状态报文没有可显示的内容（只有 `>` 或只有时间戳）。
  static String? _statusTextOf(String body) {
    var t = body.substring(1); // 去掉 DTI '>'
    if (_statusTimeRe.hasMatch(t)) t = t.substring(7);
    t = t.trim();
    if (t.isEmpty) return null;
    // 详情页是一行文本，换行会把布局撑破；状态文本里本来也不该有换行
    return t.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
  }

  /// 拆一条 TNC2 报文的头：`SRC>DEST,DIGI1,DIGI2:info`
  /// → (src, body, path, toCall)。
  ///
  /// 目的呼号（路径首段）只在能识别设备时才取：`APRS` / `TCPIP*` / `BEACON` /
  /// `MAIL` 这类通用 tocall 没有识别价值，不入库。它是 Mic-E 位姿解码的依据
  /// （纬度数字编在目的呼号里），取错会让整条报文解成另一个位置。
  ///
  /// 格式不合法时返回空 src —— 调用方据此判「这条不是 TNC2」。
  ({String src, String body, String path, String toCall}) _splitTnc2Header(
    String line,
  ) {
    final sep = line.indexOf('>');
    final bodySep = line.indexOf(':');
    if (sep <= 0 || bodySep < sep) {
      return (src: '', body: '', path: '', toCall: '');
    }
    final src = line.substring(0, sep).trim();
    final body = line.substring(bodySep + 1);
    var path = '';
    var toCall = '';
    if (bodySep > sep + 1) {
      path = line.substring(sep + 1, bodySep).trim();
      final first = path.split(RegExp(r'[, ]')).first.trim().toUpperCase();
      if (first.isNotEmpty &&
          first != 'APRS' &&
          first != 'TCPIP*' &&
          first != 'BEACON' &&
          first != 'MAIL') {
        toCall = first;
      }
    }
    return (src: src, body: body, path: path, toCall: toCall);
  }

  /// 第三方包（DTI `}`）的解包层数上限。规范只允许一层，套娃只可能来自
  /// 畸形报文 —— 设上限是为了「绝不会递归失控」这件事不依赖运气。
  static const int _maxThirdPartyDepth = 3;

  /// 解第三方包（DTI `}`）：信息字段里是**另一条完整的报文**
  /// `SRC>DEST,PATH:info`，最多解 [_maxThirdPartyDepth] 层。
  ///
  /// 为什么必须解：iGate 把互联网上收到的报文转到射频、中继台之间互转时
  /// 大量使用这种封装，所以射频上遇到的并不都是「一条报文明文」。
  /// 不解包时（v1.6.174 用户反馈）：内层的 `:收件人:文本` 落到默认类型
  /// 「位置」—— 数据包页把消息显示成「位置」，消息一条也进不了消息页；
  /// 内层是位置包时更彻底：台站根本不上图。
  ///
  /// 解包后**整条流水线按内层走**（类型判定、消息与 ack、台站、轨迹全用
  /// 内层），外层只留下 [relay]（发射它的那一跳）供信息栏说明「绕了一手」。
  ///
  /// 每层都要求内层确实是 TNC2（否则原样保留外层）：既不会把
  /// 「正文里恰好以 `}` 开头」的正常报文吃掉，也不会为了套娃去猜。
  ({String src, String body, String path, String toCall, String relay})
      _unwrapThirdParty(
    ({String src, String body, String path, String toCall}) outer,
  ) {
    var h = outer;
    var relay = '';
    for (var depth = 0; depth < _maxThirdPartyDepth; depth++) {
      if (!h.body.startsWith('}')) break;
      final inner = _splitTnc2Header(h.body.substring(1).trim());
      if (inner.src.isEmpty || inner.body.isEmpty) break;
      relay = relay.isEmpty ? h.src : relay; // 第一层外层的 src = 转递台
      h = inner;
    }
    return (
      src: h.src,
      body: h.body,
      path: h.path,
      toCall: h.toCall,
      relay: relay,
    );
  }

  /// 解析收到的 APRS 消息体 `:TO  :text{id_`
  /// 返回 (消息文本, 需要 ack 的消息编号)；ack 回复返回 null（不加入会话）
  (String, String?)? _parseIncomingMessage(String src, String body) {
    final rest = body.substring(1); // 去掉开头的 ':'
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    // 提取收件人（9 字符填充）：`:TO  :text{id`
    final addressee = rest.substring(0, colon).trim();
    var text = rest.substring(colon + 1);
    // 判断消息类型：私信 or 群聊
    String? groupId;
    bool isGroupMsg = false;
    if (addressee == myFullCall) {
      // 私信：发给我的
      isGroupMsg = false;
    } else {
      // 检查是否是某个群聊的群呼号
      for (final g in chatGroups) {
        if (g.groupCall.toUpperCase() == addressee.toUpperCase()) {
          groupId = g.id;
          isGroupMsg = true;
          _log(LogLevel.debug, '消息', '匹配群聊: $addressee → ${g.name}');
          break;
        }
      }
      if (!isGroupMsg) {
        // 「同一呼号的其他 SSID」也能收（用户要求）：对方可能发给 BG7LZQ-9，
        // 而这台设备是 BG7LZQ-7。直接丢掉的话，看起来就是「对方发了、我没收到」。
        // 收下时 `to` 保留原收件人，气泡上据此提示「这不是发给本机 ID 的」。
        if (addressee.isEmpty ||
            _baseCall(addressee.toUpperCase()) !=
                _baseCall(myFullCall.toUpperCase())) {
          return null; // 既不是我的 SSID，也不是群呼号，忽略
        }
        // 用户关掉「接收其他 SSID 的消息」时退回旧行为：只收发给本机 ID 的
        if (!acceptOtherSsidMsgs) return null;
      }
    }
    // 提取消息编号与 ack 标记：`{NNNN` 或 `{NNNN_`
    String? ackId;
    final brace = text.indexOf('{');
    if (brace >= 0) {
      final suffix = text.substring(brace + 1);
      text = text.substring(0, brace).trim();
      final match = RegExp(r'^([A-Za-z0-9]{1,5})(_?)$').firstMatch(suffix);
      if (match != null && match.group(2)!.isEmpty) ackId = match.group(1);
    }
    text = text.trim();
    if (text.isEmpty) return null;
    // 对方回复的 ack
    if (text.startsWith('ack')) {
      final ackedId = text.substring(3).trim();
      for (final m in messages) {
        if (m.sent && m.id == ackedId &&
            (m.k10Tx == null || (m.to.toUpperCase() == src.toUpperCase() &&
                m.from.toUpperCase() == addressee.toUpperCase()))) {
          m.acked = true;
        }
      }
      // 回执到了：这条不再重发。
      _msgResend.remove(ackedId);
      _msgResendStopped.remove(ackedId);
      // 策略帧的 ack：确认至少有一个队友收到（射频下这才是「送达」凭据），
      // 顺带把这条帧从待确认表里摘掉并记日志，便于排查射频丢包。
      final sf = _strategyAckWait.remove(ackedId);
      if (sf != null) {
        _log(LogLevel.info, '策略地图', '$src 已确认收到：${sf.$2}');
      }
      _saveMessages();
      _notify();
      return null;
    }
    // 「我的其他 SSID」远程指令（`!AL ACT/BCN/STP`）：执行，但**照旧进会话**，
    // 用户能看到自己另一台设备收到了什么指令。
    _maybeSsidCommand(src, text);
    // ─── 策略地图帧（群内共享的标点/线/圈/集合点）───
    // 与群协议一样只解析一次、命中的帧**不进聊天列表**（否则几十个元素会
    // 把聊天记录冲掉）。策略帧前缀 `$M`，与 GroupProto 的命令字不冲突。
    final strat = StrategyProto.parse(text);
    if (strat != null) {
      // 与群协议同源去重：同一帧可能经 APRS-IS 与射频/ iGate 重复送达。
      final skey = 'S|${src.toUpperCase()}|${text.toUpperCase()}';
      final snow = DateTime.now();
      final sSeen = _seenProtoMsgs[skey];
      if (sSeen != null && snow.difference(sSeen).inSeconds < 120) return null;
      _seenProtoMsgs[skey] = snow;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      if (isGroupMsg && groupId != null) {
        // 群内：位置点（`Q`）是**一对一私聊**专用。若误发进群，忽略即可 ——
        // 不能当策略元素落图，否则「私聊发的位置点」会污染全群的策略图层。
        if (strat.op != 'Q') _ingestStrategy(src, groupId, strat);
        return null;
      }
      // 私聊里收到位置点：插一条可点气泡（**不进**策略图层，见 sendLocation）。
      if (strat.op == 'Q') _ingestPrivateLocation(src, strat);
      return null;
    }
    // ─── 协议消息处理（唯一入口：lib/group_chat.dart 已解析一次）───
    final proto = GroupProto.parse(text);
    if (proto != null) {
      // 去重：同一帧可能被重复送达 —— 同时开着 APRS-IS 与射频、
      // 或经 iGate 回环时都会发生。没有这层去重，同一次「确认加入」会
      // 反复插入系统消息、反复弹通知，看起来就像「消息重复/乱序」。
      final key = '${src.toUpperCase()}|${text.toUpperCase()}';
      final now = DateTime.now();
      final seen = _seenProtoMsgs[key];
      if (seen != null && now.difference(seen).inSeconds < 120) {
        return null; // 2 分钟内的同一协议消息视为重发
      }
      _seenProtoMsgs[key] = now;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      final handled = _handleGroupProtocol(src, groupId, proto);
      if (handled) return null; // 协议消息不进入聊天列表
    }
    // ─── 加入会话列表 ───
    final msg = AprsMsg(
      src,
      isGroupMsg ? addressee : (addressee.isEmpty ? myFullCall : addressee),
      text,
      DateTime.now(),
      groupId: groupId,
    );
    if (acnOn && acnConnected) {
      final mk = 'MSG|${src.toUpperCase()}|${text.toUpperCase()}';
      final mn = DateTime.now();
      final ms = _seenProtoMsgs[mk];
      if (ms != null && mn.difference(ms).inSeconds < 20) return null;
      _seenProtoMsgs[mk] = mn;
      if (_seenProtoMsgs.length > 400) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
    }
    messages.insert(0, msg);
    if (messages.length > 500) messages.removeLast();
    // 群聊：记录活跃成员
    if (isGroupMsg && groupId != null) {
      final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
      if (g != null && !g.isOwner(src)) {
        g.activeMembers.add(src.toUpperCase());
        _saveChatGroups();
      }
    }
    _recalcUnread();
    _saveMessages();
    AchievementCenter.instance.bump('receiveMsg'); // 听没听到
    _emitNewMessage(src, text, groupId);
    return (text, ackId);
  }

  // ─── 群聊协议消息处理 ───
  /// 向群聊插入一条系统消息（不发送网络包，仅本地展示）。
  ///
  /// [type] 是子类型（当前只有 `strategy`）：带子类型的提示在气泡里可点击，
  /// 用来跳转到对应界面（如策略地图）。
  void _addGroupSystemMsg(String groupId, String text, {String? type}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    messages.insert(
      0,
      AprsMsg(
        '系统',
        g.groupCall,
        text,
        DateTime.now(),
        groupId: groupId,
        system: true,
        type: type,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _saveMessages();
    _notify();
  }

  /// 处理群聊协议消息（[proto] 已由 [GroupProto.parse] 解析好）。
  ///
  /// 旧实现把「群内【JOIN】/【LEAVE】」与「私信 JOIN_CONFIRM/DECLINE/…」
  /// 分成两个函数各自判断，同一语义写两遍 —— 结果只补一处就漏另一处。
  /// 现在两种来路都进这里，按 [GroupKind] 分派。
  ///
  /// 返回 true 表示「这是一条协议消息，不要进聊天列表」。
  bool _handleGroupProtocol(String src, String? groupId, GroupMsg proto) {
    final s = l10n;
    switch (proto.kind) {
      // ── 群内广播：某人加入/离开 ──
      case GroupKind.memberJoined:
      case GroupKind.memberLeft:
        if (groupId == null) return false;
        final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
        if (g == null) return false;
        final who = proto.name;
        if (who.isEmpty) return true;
        final joined = proto.kind == GroupKind.memberJoined;
        if (joined) {
          g.activeMembers.add(who);
          g.memberStatus[who] = GroupMemberStatus.joined;
        } else {
          g.activeMembers.remove(who);
          g.memberStatus[who] = GroupMemberStatus.left;
        }
        _saveChatGroups();
        _log(LogLevel.info, '群聊',
            '${g.name}：$who ${joined ? '加入' : '离开'}');
        _addGroupSystemMsg(groupId,
            joined ? s.grpSysJoined(who) : s.grpSysLeft(who));
        _notify();
        return true;

      // ── 邀请（可能是私信，也可能直接发在群里）──
      case GroupKind.invite:
        _processInvite(src, proto.groupCall, proto.name);
        return true;

      // ── 以下是「发给群主」的私信命令，必须校验群主身份 ──
      case GroupKind.joinConfirm:
        _processJoinConfirm(src, proto.groupCall);
        return true;
      case GroupKind.decline:
        _processDecline(src, proto.groupCall);
        return true;
      case GroupKind.joinRequest:
        _processJoinReq(src, proto.groupCall);
        return true;
      case GroupKind.leave:
        _processMemberLeft(src, proto.groupCall);
        return true;
    }
  }

  /// 处理邀请（我是成员，收到群主的邀请）
  void _processInvite(String from, String groupCall, String name) {
    // 群名/群呼号非法时不要建群：会得到一个永远发不出去、也进不去的群
    if (GroupProto.validateGroupCall(groupCall) != null) {
      _log(LogLevel.warn, '群聊', '忽略非法邀请：群呼号 $groupCall');
      return;
    }
    var g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    final isNew = g == null;
    if (g == null) {
      // 创建本地群组记录（我是成员，不是群主）
      g = createGroup(
        name,
        {from, myCall}, // 群主 + 自己作为初始成员
        groupCall: groupCall,
        owner: from,
      );
      // 邀请者是群主，标记为已加入；自己视为已加入
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.joined;
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.joined;
      _saveChatGroups();
    }
    _log(LogLevel.info, '群聊', '收到 ${from} 的邀请：${g.name}');
    // 只有**首次**收到邀请才弹通知与确认框。
    // 旧实现在每次收到 INVITE 时都弹一遍 —— 对方重发/多路径送达时
    // 会连弹多次，用户点完还会再弹，看起来像「弹窗死循环」。
    if (isNew) {
      loc.showGroupNotification(l10n.grpInviteTitle, l10n.grpInviteBody(from, g.name));
      onInviteReceived?.call(from, groupCall, name);
    }
    _notify();
  }

  /// 处理加入确认（我是群主，收到成员的确认）
  void _processJoinConfirm(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      final who = from.toUpperCase();
      final changed =
          g.memberStatus[who] != GroupMemberStatus.joined || !g.activeMembers.contains(who);
      g.memberStatus[who] = GroupMemberStatus.joined;
      g.activeMembers.add(who);
      if (!changed) return; // 重复的确认（重发/多路径）不再重复提示
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 确认加入');
      _addGroupSystemMsg(g.id, '$from 加入了群聊');
      onGroupEvent?.call(groupCall, '${from} 已加入群组');
      loc.showGroupNotification('群聊·${g.name}', '$from 加入了群组');
      _notify();
    }
  }

  /// 处理拒绝（我是群主，收到成员的拒绝）
  void _processDecline(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.declined;
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 拒绝加入');
      _addGroupSystemMsg(g.id, '$from 拒绝了邀请');
      onGroupEvent?.call(groupCall, '${from} 拒绝了邀请');
      loc.showGroupNotification('群聊·${g.name}', '$from 拒绝了邀请');
      _notify();
    }
  }

  /// 处理成员离开（我是群主，收到成员的离开声明）
  void _processMemberLeft(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(from.toUpperCase());
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 离开');
      _addGroupSystemMsg(g.id, '$from 离开了群聊');
      onGroupEvent?.call(groupCall, '${from} 已退出群组');
      loc.showGroupNotification('群聊·${g.name}', '$from 已退出群组');
      _notify();
    }
  }

  /// 处理主动申请（我是群主，收到成员的加入申请）
  void _processJoinReq(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      // 自动加入期望列表，状态设为 pending
      g.memberStatus.putIfAbsent(
        from.toUpperCase(),
        () => GroupMemberStatus.pending,
      );
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 申请加入');
      _addGroupSystemMsg(g.id, '$from 申请加入群聊');
      _notify();
    }
  }

  /// 待合并的 FMO 状态信息（位置包到达前先缓存）
  final Map<String, Map<String, String>> _pendingFmo = {};

  /// APRSlocus 状态包缓存：呼号 → {版本, 平台}。
  ///
  /// 自 v1.6.80 起版本号/平台由**状态包**上报
  /// （`>APRSlocus CONNECT vX.Y.Z 平台`），而不再是位置包的备注。
  /// 位置包里拿不到这些信息，所以这里缓存下来，在 `_upsertStation`
  /// 合并到台站的 aprslocus 字段，保证第三方台站的版本照样能显示。
  final Map<String, Map<String, String>> _apStatusCache = {};

  void _mergeApStatus(String call, String body) {
    final up = body.toUpperCase();
    if (!up.contains('APRSLOCUS') && !up.contains('APOLOCUS')) return;
    final info = <String, String>{'软件': 'APRSlocus'};
    final vm = RegExp(r'APRSLOCUS(?:\s+CONNECT)?\s*v?(\d[\d.]*)',
            caseSensitive: false)
        .firstMatch(body);
    if (vm != null) info['版本'] = 'v${vm.group(1)}';
    final pm = RegExp(
            r'APRSLOCUS(?:\s+CONNECT)?\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
            caseSensitive: false)
        .firstMatch(body);
    if (pm != null) {
      final raw = pm.group(1)!;
      info['平台'] = raw.toLowerCase() == 'ios'
          ? 'iOS'
          : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
    _apStatusCache[call] = info;
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx >= 0) {
      stations[idx].aprslocus = {...?stations[idx].aprslocus, ...info};
    }
  }

  Map<String, String>? _parseFmoStatus(String body) {
    final text = body.substring(1).trim();
    if (text.isEmpty) return null;
    final parts = text.split(',').map((e) => e.trim()).toList();
    final info = <String, String>{};
    if (parts.isNotEmpty && parts[0].isNotEmpty) info['地区'] = parts[0];
    if (parts.length > 1 && parts[1].isNotEmpty) info['状态'] = parts[1];
    if (parts.length > 2 && parts[2].isNotEmpty) {
      final m = RegExp(r'(\d+)/(\d+)').firstMatch(parts[2]);
      if (m != null) {
        info['在线'] = m.group(1)!;
        info['峰值'] = m.group(2)!;
      }
    }
    if (parts.length > 3 && parts[3].isNotEmpty) info['描述'] = parts[3];
    return info;
  }

  /// 从 FMO 位置包备注提取结构化字段
  void _parseFmoPosInfo(String comment, Map<String, String> info) {
    final vm = RegExp(r'FMO-V(\d)').firstMatch(comment);
    if (vm != null) info['版本'] = 'FMO-V${vm.group(1)}';
    final cn = RegExp(r',CN,([^,]+)').firstMatch(comment);
    if (cn != null) info['地区'] = cn.group(1)!.trim();
    final ip = RegExp(r'\d{1,3}(?:\.\d{1,3}){3}').firstMatch(comment);
    if (ip != null) {
      final pm = RegExp(r'P(\d+)').firstMatch(comment);
      info['服务器'] = pm != null ? '${ip.group(0)}:${pm.group(1)}' : ip.group(0)!;
    }
    // 接收范围：F500KM / R500 / 覆盖范围500 等常见格式
    final rng =
        RegExp(
          r'[FR](\d{2,4})\s*KM',
          caseSensitive: false,
        ).firstMatch(comment) ??
        RegExp(r'接收范围[：:]\s*(\d{2,4})').firstMatch(comment);
    if (rng != null) info['接收范围'] = '${rng.group(1)}km';
    final um = RegExp(r'U(\d+)/(\d+)').firstMatch(comment);
    if (um != null) info['用户'] = '${um.group(1)}/${um.group(2)}';
  }

  /// 记录 FMO 状态信息（台站不存在时暂存，等位置包到达再合并）
  void _upsertFmoStatus(String call, Map<String, String> info) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx < 0) {
      _pendingFmo[call] = info;
      return;
    }
    final s = stations[idx];
    s.lastHeard = DateTime.now();
    s.fmo = {...?s.fmo, ...info};
    if (info['地区'] != null) s.comment = info['地区'];
    stations[idx] = s;
    _bumpStationsVersion();
    _notifyRx();
  }

  /// 将解码后的位置更新/添加到台站列表（地图/列表实时可见）
  /// raw 为原始数据包（用于识别 FMO 等特殊台站字段）
  /// ⚠ 这里**故意不做任何“位置质量/防抖”处理**（去重、时序判旧帧、速度门控、
  /// 自适应抽稀），也不画不确定圈/推测位置/平滑轨迹。
  ///
  void _upsertStation(String call, ParsedPos p,
      {String? raw,
      String? path,
      String? toCall,
      bool fromServer = false,
      String? via}) {
    // 本地屏蔽：被屏蔽的台站不上图、不进台站列表（原始数据包仍落在 packets 里，
    // 数据包页照常可见）。这是**展示层**过滤，不是接收闸门。
    if (isStationIgnored(call)) return;
    // 国家/地区接收筛选：未选择国家时不限制；
    // 开启「其他台站」时放行特殊类型（中继/气象/FMO/APRSlocus）；
    // 否则仅保留匹配国家前缀的台站（收藏/手动台站除外）
    if (receiveCountries.isNotEmpty) {
      final matched = _matchReceiveFilter(call);
      final special =
          receiveOthers &&
          ((raw?.toUpperCase().contains('APFMO') ?? false) ||
              (raw?.toUpperCase().contains('APRSLOCUS') ?? false) ||
              (raw?.toUpperCase().contains('APALOC') ?? false) ||
              p.symbol == 'i' ||
              p.symbol == 'R' ||
              p.symbol == '#' ||
              p.symbol == 'W' ||
              p.symbol == 'w');
      if (!matched && !special) {
        final existing = stations.indexWhere((s) => s.call == call);
        if (existing >= 0 &&
            (stations[existing].favorite || stations[existing].manual)) {
          // 收藏/手动台站保留更新
        } else {
          return;
        }
      }
    }
    // FMO 台站识别：看数据包字段（路径 APFMO / 备注 FMO-V4、STATION、CERT: / 符号 i）
    final isFmo =
        (raw?.contains('APFMO') ?? false) ||
        p.symbol == 'i' ||
        (p.comment?.contains('FMO') ?? false) ||
        (p.comment?.contains('CERT:') ?? false) ||
        (p.comment?.contains('STATION') ?? false);
    // APRSlocus 台站识别：路径 APALOC（专用标识）优先，兼容备注含 APRSLOCUS/APOLOCUS
    final rawUp = raw?.toUpperCase() ?? '';
    final isAprslocus =
        rawUp.contains('APALOC') ||
        rawUp.contains('APOLOCUS') ||
        rawUp.contains('APRSLOCUS') ||
        (p.comment?.toUpperCase().contains('APRSLOCUS') ?? false) ||
        (p.comment?.toUpperCase().contains('APOLOCUS') ?? false);
    // 保留台站原始上报符号/符号表（不因识别为 FMO 而改写），
    // 使图标与其它 APRS 地图一致；FMO 分类由 fmo 结构化字段决定
    final symbol = p.symbol;
    final symbolTable = p.symbolTable;
    final comment = isFmo ? _cleanFmoComment(p.comment) : p.comment;
    // APRSlocus 专属信息（版本等）
    Map<String, String>? apInfo;
    if (isAprslocus && p.comment != null) {
      apInfo = <String, String>{};
      // 版本：APRSlocus v1.2.6
      final vm = RegExp(
        r'APRSLOCUS(?:\s+CONNECT)?\s*v?(\d[\d.]*)',
        caseSensitive: false,
      ).firstMatch(p.comment!);
      if (vm != null) apInfo['版本'] = 'v${vm.group(1)}';
      apInfo['软件'] = 'APRSlocus';
      // 平台：APRSlocus v1.6.74 Win / iOS / Mac / Android / Linux / Web
      final pm = RegExp(
        r'APRSLOCUS(?:\s+CONNECT)?\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
        caseSensitive: false,
      ).firstMatch(p.comment!);
      if (pm != null) {
        final raw = pm.group(1)!;
        // 规范成统一写法（大小写不敏感匹配到的可能是 win / WINDOWS 等）
        apInfo['平台'] = raw.toLowerCase() == 'ios'
            ? 'iOS'
            : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
      }
      // 是否有高度/速度等
      if (p.alt != null) apInfo['高度'] = '${p.alt!.toStringAsFixed(0)}m';
      if (p.speed != null) apInfo['速度'] = '${p.speed!.toStringAsFixed(0)}km/h';
      // 手机电量：Bat:XX%
      final bm = RegExp(
        r'Bat:(\d+)%',
        caseSensitive: false,
      ).firstMatch(p.comment!);
      if (bm != null) apInfo['电量'] = '${bm.group(1)}%';
    }
    Map<String, String>? fmoInfo;
    if (isFmo && p.comment != null) {
      fmoInfo = <String, String>{};
      _parseFmoPosInfo(p.comment!, fmoInfo);
      final pending = _pendingFmo.remove(call);
      if (pending != null) fmoInfo.addAll(pending);
      // 无任何 FMO 信息也至少保留标记，供 FMO 分类/过滤识别
      if (fmoInfo.isEmpty) fmoInfo['类型'] = 'FMO';
    } else if (_pendingFmo.containsKey(call)) {
      fmoInfo = _pendingFmo.remove(call);
    } else if (isFmo) {
      fmoInfo = <String, String>{'类型': 'FMO'};
    }
    final cachedAp = _apStatusCache[call];
    if (cachedAp != null) apInfo = {...?apInfo, ...cachedAp};
    final idx = stations.indexWhere((s) => s.call == call);
    final now = DateTime.now();
    if (idx >= 0) {
      final s = stations[idx];
      final moved =
          (s.lat - p.lat).abs() > 1e-6 || (s.lng - p.lng).abs() > 1e-6;
      // 本地真的收到了它的报文：这一行的事实不再来自服务器，详情页那句
      // 「来源 APRSNETCN」该收起来。
      // fromServer 为真时这一行的事实仍来自服务器（副链路），标记要留着。
      s.remote = fromServer;
      // 这一帧是从哪条链路进来的：详情页那枚标签读它。
      if (via != null) s.heardVia = via;
      // 记录修改前的“地图相关”字段，用于判断是否推进台站版本
      final oldStatus = s.status;
      final oldSym = s.symbol;
      final oldSymT = s.symbolTable;
      s.lat = p.lat;
      s.lng = p.lng;
      s.lastHeard = now;
      s.symbolTable = symbolTable;
      s.symbol = symbol;
      if (path != null) s.path = path;
      if (toCall != null && toCall.isNotEmpty) s.toCall = toCall;
      if (fmoInfo != null) s.fmo = {...?s.fmo, ...fmoInfo};
      if (apInfo != null) s.aprslocus = {...?s.aprslocus, ...apInfo};
      if (comment != null) s.comment = comment;
      if (p.speed != null) s.speed = p.speed;
      if (p.course != null) s.course = p.course;
      if (p.alt != null) s.alt = p.alt;
      // 根据速度自动判断移动/停止状态
      if (s.status == St.offline) s.status = St.online;
      if (p.speed != null) {
        s.status = p.speed! > 1.0 ? St.moving : St.stopped;
      }
      // 记录条件：位移超过 20m（避免静止时堆积重复点）。
      // 上限由 maxTrackPts 控制（原先硬编码 60，轨迹因此很短）。
      if (s.track.isEmpty ||
          haversine(s.track.last.lat, s.track.last.lng, p.lat, p.lng) > 0.02) {
        s.track = [...s.track, TrackPt(p.lat, p.lng, now)];
        if (s.track.length > maxTrackPts) {
          s.track = s.track.sublist(s.track.length - maxTrackPts);
        }
      }
      // 记录速度/高度遥测采样（每次位置包都记，供详情页变化图表）
      s.telemetry = [
        ...s.telemetry,
        TelemetryPt(now, speed: p.speed, alt: p.alt),
      ];
      if (s.telemetry.length > 200) {
        s.telemetry = s.telemetry.sublist(s.telemetry.length - 200);
      }
      stations[idx] = s;
      // 地图相关字段变化（位置/状态/符号）才推进版本，触发地图标记重建；
      // 仅 lastHeard/速度/备注变化不会触发整片标记重建
      if (moved ||
          s.status != oldStatus ||
          s.symbol != oldSym ||
          s.symbolTable != oldSymT) {
        _bumpStationsVersion();
      }
      _stationsDirty = true;
    } else {
      // 新台站：满员时踢掉一个最久没听到的普通台站。
      // 收藏/手动的不动；只删一个——这次只新增一个。
      if (stations.length >= maxStations) {
        var victim = -1;
        for (var i = 0; i < stations.length; i++) {
          final s = stations[i];
          if (s.favorite || s.manual) continue;
          if (victim < 0 ||
              s.lastHeard.isBefore(stations[victim].lastHeard)) {
            victim = i;
          }
        }
        if (victim >= 0) stations.removeAt(victim);
      }
      _bumpStationsVersion();
      stations.add(
        Station(
          call: call,
          symbol: symbol,
          symbolTable: symbolTable,
          lat: p.lat,
          lng: p.lng,
          alt: p.alt,
          speed: p.speed,
          course: p.course,
          comment: comment ?? '在线',
          lastHeard: now,
          status: St.online,
          track: [TrackPt(p.lat, p.lng, now)],
          telemetry: [TelemetryPt(now, speed: p.speed, alt: p.alt)],
          fmo: fmoInfo,
          aprslocus: apInfo,
          path: path,
          toCall: toCall,
          remote: fromServer,
          heardVia: via,
        ),
      );
      _stationsDirty = true;
    }
    _notifyRx();
    // 台站有变更：节流保存（最多每 10 秒写一次磁盘）
    if (_stationsDirty) {
      _stationsDirty = false;
      _scheduleStationsSave();
    }
  }
  /// ── 位置跳变守卫的状态（见 [_onFix]）──
  /// 单步位移超过这个公里数、**且**距上一轨迹点不到 [_kFixJumpWindowSec] 时才视为可疑。
  /// 30km 这个数的依据：正常的 TNC/GPS 采样间隔是 10 秒级，10 分钟内跨 30km 意味着
  /// 平均 180km/h 以上，而民用移动（含高铁 350km/h —— 10 分钟也有 58km）里只有
  /// 飞机能到这量级；反过来，缓存位置/网络漂移常跨几十上百公里。
  /// 阈值取大一点的好处：**不会误伤「停车几小时后开出去」这种合法位移**
  /// （那种情况距上一轨迹点已经很久，由时间窗排除）。
  static const double _kFixJumpKm = 30.0;

  /// 粗定位（网络/基站/被动）推动标记前，GPS 必须已经停更这么多秒。
  ///
  /// 为什么不用原生那个 20s：原生那个是**传输层**的「别刷屏」门槛，而这里是
  /// **策略层**的「什么时候才允许用粗点换掉 GPS」决定。城市峡谷里 GPS 断十几秒
  /// 是常事，一断就拿基站质心顶上，标记就会在 50m 与 800m 之间来回横跳 ——
  /// 用户看到的正是「飞来飞去」。
  ///
  /// v1.6.163 从 120s 提到 300s（用户要求「降低网络定位的权重」）：2 分钟的缝
  /// 在城市峡谷/高架/室内仍然太常见，GPS 一断一续粗点就顶上来；而粗点现在
  /// **不再触发自动上报**（见 [canAutoBeacon]），所以它唯一的作用就是「GPS
  /// 真的没了，至少给个大概位置」—— 那本来就是分钟级的兜底，等得起。
  static const int _kCoarseHoldSec = 300;

  /// 粗定位点自己一口气跳出去的公里数上限。
  ///
  /// GPS 停了很久（比如刚出隧道）时允许粗点兜底，但如果它一上来就离上一可信
  /// 位置十几公里，那多半不是「我们移动了」，而是换了个 Wi-Fi/基站质心 ——
  /// 这种点宁可不要（没有位置比错位置好，地图会退化成「未定位」但不会骗人）。
  ///
  /// v1.6.163 从 8.0 收到 3.0：基站/Wi-Fi 的单跳误差本来就在公里级，8km 相当于
  /// 不设防（那种「换个 Wi-Fi 就跳到街对面」的点会照收）。
  static const double _kCoarseJumpKm = 3.0;

  /// 粗定位的精度显示下限（米）。
  ///
  /// 系统自报的 accuracy 对 Wi-Fi/基站点常常过于乐观（报 20~40m，实际偏几百米）。
  /// 照抄会让精度圈画得跟 GPS 一样小 —— 比不画更骗人。
  /// v1.6.163 从 150 提到 300：基站质心实际常在几百米到公里级，150 仍然偏乐观。
  static const double _kCoarseAccuracyFloorM = 300.0;
  /// 「短时间内」的定义（秒）：超过它就认为中间本来就有空档，多大的位移都可能是真的
  static const int _kFixJumpWindowSec = 600;
  /// 两次可疑点相距小于这个公里数，视为「落在同一处」
  static const double _kFixConfirmKm = 1.0;
  /// 连续这么多次都落在同一处，才承认位置真的变了
  static const int _kFixConfirmNeed = 3;
  double? _pendingFixLat;
  double? _pendingFixLng;
  int _pendingFixCount = 0;

  /// 自己位置的静止防抖滤波器（见 lib/pos_quality.dart 的 [SelfFixFilter]）
  final SelfFixFilter _selfFilter = SelfFixFilter();

  /// 是否已经有过**实时**定位（系统缓存位置不算）。缓存点只在它为 false 时
  /// 允许更新标记 —— 原生前台服务重启会让它那边的 hasLiveFix 归零，这里再挡一道。
  bool _hadLiveFix = false;

  /// 上一次**被接受**的实时定位：跳变守卫的参照点。
  /// 不能用 `myTrack.last` —— 静止时不写轨迹点（可能已是几小时前的点），
  /// 且 myTrack 为空时原本完全没有守卫。
  double? _lastFixLat, _lastFixLng;
  DateTime? _lastFixTime;

  /// 复位「自己位置」的全部状态：防抖窗口、跳变守卫、缓存点闸门、精度。
  /// 停止定位 / 切到模拟位置 / 清空数据时调用 —— 否则切回真实定位时
  /// 会拿着旧状态（手动坐标、缓存的窗口）当历史。
  void _resetSelfFix() {
    _selfFilter.reset();
    _hadLiveFix = false;
    _lastFixLat = null;
    _lastFixLng = null;
    _lastFixTime = null;
    _pendingFixLat = null;
    _pendingFixLng = null;
    _pendingFixCount = 0;
    myAccuracy = 0;
    myFixCoarse = false;
    // 卫星数也是「这一轮定位的状态」：切换来源 / 清空数据后必须跟着复位，
    // 否则会拿着上一颗源的颗数往信标里填（`SAT=12` 而实际根本没在定位）。
    mySats = null;
    // 复位「只是保存的位置」这一位：切到模拟位置 / 清空数据后若不复位，
    // 用户切回真机 GPS 时可能带着上一次的「可上报」状态（那正是要防的）。
    _pendingSavedPos = true;
  }

  // 接收侧不再有任何质量层状态（见 _upsertStation 顶部的说明）。

  DateTime? _lastStationsSave;
  bool _saveQueued = false;

  /// 节流保存台站列表：避免高频收包时频繁写磁盘
  void _scheduleStationsSave() {
    final now = DateTime.now();
    if (_lastStationsSave == null ||
        now.difference(_lastStationsSave!).inSeconds >= 10) {
      _lastStationsSave = now;
      _saveStations();
    } else if (!_saveQueued) {
      _saveQueued = true;
      Future.delayed(const Duration(seconds: 10), () {
        _saveQueued = false;
        if (!_disposed) _saveStations();
      });
    }
  }

  /// 备注截断（避免超长 FMO 证书数据撑爆界面）
  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  /// 提取 FMO 台站可读备注：优先 ,CN,地区；否则简化为 FMO 台站
  String? _cleanFmoComment(String? c) {
    if (c == null) return null;
    final cn = RegExp(r',CN,([^,]+)').firstMatch(c);
    if (cn != null) {
      final region = cn.group(1)!.trim();
      if (region.isNotEmpty) return region;
    }
    return 'FMO 台站';
  }

  /// 时钟模式的布局 / 风格 / 字段配置。
  ClockModeConfig clockMode = const ClockModeConfig();

  void setClockMode(ClockModeConfig v) {
    clockMode = v;
    persist();
    _notify();
  }

  /// 数据包历史（SQLite）。Web 上是空实现，退回纯内存。
  final PacketStore packetStore = createPacketStore();

  /// 历史库最近一次打开失败的原因（界面/日志用；null = 正常）。
  String? packetHistoryError;

  /// 本次启动从历史库接回内存的条数。
  int packetHistoryLoaded = 0;

  /// 启动时把最近的历史包接回内存列表：重启不再清零。
  Future<void> _initPacketHistory() async {
    try {
      await packetStore.init();
      final rows = await packetStore.recent(limit: maxPackets > 300 ? 300 : maxPackets);
      if (_disposed || rows.isEmpty) return;
      final seen = packets
          .map((p) => '${p.time.millisecondsSinceEpoch}|${p.raw}')
          .toSet();
      final add = rows
          .where((p) => !seen.contains('${p.time.millisecondsSinceEpoch}|${p.raw}'))
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      packets.addAll(add);
      packetHistoryLoaded = add.length;
      if (packets.length > maxPackets) {
        packets.removeRange(maxPackets, packets.length);
      }
      _notifyRx();
    } catch (e) {
      // 数据库坏了也不能影响收发，但要留痕：否则「历史不显示」无从排查。
      packetHistoryError = '$e';
      _log(LogLevel.warn, '数据包历史', '打开失败：$e');
    }
  }

  void _pushPacket(Packet p) {
    packets.insert(0, p);
    unawaited(packetStore.insert(p));
    packetsRx++;
    _noteSubscriptions(p);
    AchievementCenter.instance.bump('worldListener'); // 世界聆听者(累计3万)
    _rxTimes.add(DateTime.now());
    // 顺带清理超过 60 秒的记录，防止 _rxTimes 无界增长
    final now = DateTime.now();
    _rxTimes.removeWhere((t) => now.difference(t).inSeconds > 60);
    if (packets.length > maxPackets) packets.removeLast();
    _notifyRx();
  }

  // ─── 联系人/收藏 ───
  /// 切换收藏状态
  void toggleFavorite(String call) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx >= 0) {
      stations[idx].favorite = !stations[idx].favorite;
      _bumpStationsVersion();
      _notify();
      _saveStations();
    }
  }

  /// 设置收藏状态（幂等）。`on=true` 时若无该台站则手动补一条（同 [addManualStation]）。
  /// 供智能体「关注/取消关注」用：比 [toggleFavorite] 更适合「我要它变成 X」的语义。
  void setFavorite(String call, bool on) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    final idx = stations.indexWhere((s) => s.call == c);
    if (idx >= 0) {
      if (stations[idx].favorite == on) return;
      stations[idx].favorite = on;
      _bumpStationsVersion();
      _notify();
      _saveStations();
      return;
    }
    if (on) addManualStation(c);
  }

  // ─── 订阅（只看，不改收发）───
  //
  // 三种口径见 lib/subscriptions.dart。命中只记一条记录，不额外上报、
  // 不过滤台站，所以关掉订阅与从来没订阅过在功能上等价。
  final List<SubRule> subscriptions = [];
  final List<SubHit> subHits = [];

  /// 上次看过之后又命中了几条（列表页打开时清零）
  int subUnread = 0;
  static const int subHitMax = 200;
  Timer? _subSaveTimer;
  Timer? _persistTimer;

  /// 待写盘的订阅 JSON（命中太密时不每次都落盘）
  String? _subJson;

  /// 命中要不要弹到系统通知栏（订阅页上的「系统通知」开关，默认开）。
  ///
  /// 只管通知栏提醒，不改命中记录：关掉它，命中照旧进 [subHits]。
  bool subsNotify = true;

  /// 同一条订阅两次通知之间的最短间隔。
  ///
  /// 为什么必须限流：一条盯着繁忙中继或热门关键词的规则，可能一分钟命中好几次，
  /// 每条都弹一次等于把手机变成蜂鸣器。限流窗口里压下的条数会在下一条通知里一起说，
  /// 信息不会丢。
  static const Duration subNotifyGap = Duration(seconds: 30);

  /// 每条订阅上次弹通知的时刻 / 限流窗口里被压下的条数
  final Map<String, DateTime> _subNotifiedAt = {};
  final Map<String, int> _subMutedCount = {};

  void setSubsNotify(bool v) {
    if (subsNotify == v) return;
    subsNotify = v;
    if (!v) {
      _subNotifiedAt.clear();
      _subMutedCount.clear();
    }
    persist();
    _notify();
  }

  /// 所有命中（新的在前）
  int get subHitCount => subHits.length;

  bool isSubscribedStation(String call) => subscriptions.any((r) =>
      (r.kind == SubKind.station || r.kind == SubKind.digi) &&
      r.asSource &&
      subBaseCall(r.value.replaceAll('*', '')) == subBaseCall(call));

  /// 加一条订阅；已存在同一种同一值时返回 false
  ///
  /// [asSource] / [asPath] / [packet] 不传就按口径取默认值（见 [SubRule]）。
  bool addSubscription(
    SubKind kind,
    String value, {
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final v = value.trim();
    if (v.isEmpty) return false;
    final exists = subscriptions.any((r) =>
        r.kind == kind && r.value.toLowerCase() == v.toLowerCase());
    if (exists) return false;
    subscriptions.insert(
      0,
      SubRule(
        id: 's${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        value: v,
        asSource: asSource,
        asPath: asPath,
        packet: packet,
      ),
    );
    _saveSubscriptions();
    persist();
    _notify();
    return true;
  }

  /// 改一条已有订阅（口径、值、身份、报文种类）
  bool updateSubscription(
    String id, {
    SubKind? kind,
    String? value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0) return false;
    final r = subscriptions[i];
    final v = (value ?? r.value).trim();
    if (v.isEmpty) return false;
    final k = kind ?? r.kind;
    var src = asSource ?? (k == r.kind ? r.asSource : k != SubKind.digi);
    var path = asPath ?? (k == r.kind ? r.asPath : k == SubKind.digi);
    if (k == SubKind.keyword) {
      // 关键词不看身份
      src = true;
      path = false;
    }
    // 两个身份都关掉就什么都收不到，至少留一个
    if (!src && !path) src = true;
    subscriptions[i] = SubRule(
      id: r.id,
      kind: k,
      value: v,
      asSource: src,
      asPath: path,
      packet: packet ?? r.packet,
      enabled: r.enabled,
      hits: r.hits,
      createdAt: r.createdAt,
    );
    _saveSubscriptions();
    persist();
    _notify();
    return true;
  }

  void removeSubscription(String id) {
    subscriptions.removeWhere((r) => r.id == id);
    subHits.removeWhere((h) => h.ruleId == id);
    // 限流状态跟着规则一起丢掉，否则删了再加回来会带上一段「刚弹过」的记忆
    _subNotifiedAt.remove(id);
    _subMutedCount.remove(id);
    _saveSubscriptions();
    persist();
    _notify();
  }

  void setSubscriptionEnabled(String id, bool on) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0 || subscriptions[i].enabled == on) return;
    subscriptions[i].enabled = on;
    _saveSubscriptions();
    persist();
    _notify();
  }

  /// 某个台站「订阅 / 取消订阅」（面板菜单用）
  bool toggleStationSubscription(String call) {
    final base = subBaseCall(call);
    final i = subscriptions.indexWhere((r) =>
        r.kind == SubKind.station && subBaseCall(r.value) == base);
    if (i >= 0) {
      removeSubscription(subscriptions[i].id);
      return false;
    }
    addSubscription(SubKind.station, base);
    return true;
  }

  void clearSubHits() {
    subHits.clear();
    for (final r in subscriptions) {
      r.hits = 0;
    }
    subUnread = 0;
    _saveSubscriptions();
    persist();
    _notify();
  }

  void markSubscriptionsRead() {
    if (subUnread == 0) return;
    subUnread = 0;
    _notify();
  }

  void _saveSubscriptions() {
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
    _subJson = encodeSubscriptions(subscriptions, subHits);
  }

  /// 命中记账（每收到一个包调用一次；没有订阅时立即返回）
  void _noteSubscriptions(Packet p) {
    if (subscriptions.isEmpty) return;
    final mine = myFullCall.toUpperCase();
    if (p.src.toUpperCase() == mine) return; // 自己发的不算「看到别人」
    var hit = false;
    final matched = <SubRule>[];
    final pk = subPacketKindOf(p);
    for (final r in subscriptions) {
      final role = subMatch(r, p);
      if (role == null) continue;
      r.hits++;
      matched.add(r);
      subHits.insert(
        0,
        SubHit(
          ruleId: r.id,
          call: p.src,
          raw: p.raw,
          info: p.info,
          time: p.time,
          role: role,
          packet: pk,
        ),
      );
      hit = true;
    }
    if (!hit) return;
    if (subHits.length > subHitMax) {
      subHits.removeRange(subHitMax, subHits.length);
    }
    subUnread++;
    // 命中有多有少，写盘节流：高频收包时不跟着一次次落盘
    _subJson = encodeSubscriptions(subscriptions, subHits);
    _subSaveTimer?.cancel();
    _subSaveTimer = Timer(const Duration(seconds: 8), () => persist());
    _notifySubscriptions(matched, p);
    _notify();
  }

  /// 把这一包命中的订阅弹到通知栏。
  ///
  /// 一条订阅一个通知位（原生侧按订阅 id 取 id），所以同一条规则的新命中只会
  /// 把旧的那条换掉；[subNotifyGap] 以内再命中只计数，下一条通知里带上
  /// 「另有 N 条」—— 高频命中时不刷屏，也不悄悄吞掉数量。
  void _notifySubscriptions(List<SubRule> matched, Packet p) {
    if (!subsNotify || matched.isEmpty) return;
    final l = l10n;
    final now = DateTime.now();
    final body = _subNotifyBody(p);
    for (final r in matched) {
      final last = _subNotifiedAt[r.id];
      if (last != null && now.difference(last) < subNotifyGap) {
        _subMutedCount[r.id] = (_subMutedCount[r.id] ?? 0) + 1;
        continue;
      }
      _subNotifiedAt[r.id] = now;
      final muted = _subMutedCount.remove(r.id) ?? 0;
      final text = muted > 0 ? '${l.subsNotifyMore('$muted')} · $body' : body;
      unawaited(loc.showSubscriptionNotification(
          l.subsNotifyTitle(r.value), text, r.id));
    }
  }

  /// 通知正文：呼号 + 报文内容（没有内容就退回原文）
  String _subNotifyBody(Packet p) {
    final info = (p.info ?? '').trim();
    final line = info.isEmpty ? p.raw.trim() : '${p.src} $info';
    return line.length > 140 ? '${line.substring(0, 140)}…' : line;
  }

  final Set<String> ignoredStations = {};

  bool isStationIgnored(String call) =>
      ignoredStations.contains(call.toUpperCase());

  void setStationIgnored(String call, bool ignored) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    if (ignored) {
      ignoredStations.add(c);
    } else {
      ignoredStations.remove(c);
    }
    _bumpStationsVersion();
    _notify();
    _saveIgnored();
  }

  void _saveIgnored() {
    unawaited(SharedPreferences.getInstance()
        .then((p) => p.setStringList('ignoredStations', ignoredStations.toList()))
        .catchError((_) {}));
  }

  /// 手动添加联系人（无需等待 APRS 数据包）
  bool addManualStation(String call) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return false;
    // 已存在则仅标记收藏
    final idx = stations.indexWhere((s) => s.call == c);
    if (idx >= 0) {
      stations[idx].favorite = true;
      _bumpStationsVersion();
      _notify();
      _saveStations();
      return true;
    }
    stations.add(
      Station(
        call: c,
        symbol: '/',
        lat: 0,
        lng: 0,
        lastHeard: DateTime.now(),
        status: St.offline,
        comment: '手动添加',
        manual: true,
        favorite: true,
      ),
    );
    _bumpStationsVersion();
    _notify();
    _saveStations();
    return true;
  }

  /// 把 APRSNETCN 的 24 小时台站并进列表。返回新增台数。
  ///
  /// 两条规则，缺一条都会坏：
  ///   * 本地没这个呼号 → 补一台，标记 remote；
  ///   * 已有 → 只在服务器那边的 last_seen 比本地 lastHeard 新时才刷新。
  /// 只补空的话，上一轮补进来的台站会永远停在那一次的坐标上；无条件覆盖的话，
  /// 服务器那份旧坐标会把刚收到的位置顶掉。已屏蔽的台站不并入，国家接收筛选
  /// 照旧生效。
  int mergeAcnStations(List<AcnStation> rows) {
    final mine = myFullCall.toUpperCase();
    var added = 0;
    for (final r in rows) {
      if (isStationIgnored(r.call)) continue;
      if (!_matchReceiveFilter(r.call)) continue;
      if (mine.isNotEmpty && r.call == mine) continue;
      final idx = stations.indexWhere((s) => s.call == r.call);
      if (idx >= 0) {
        final s = stations[idx];
        if (!r.lastSeen.isAfter(s.lastHeard)) continue;
        final moved =
            (s.lat - r.lat).abs() > 1e-6 || (s.lng - r.lng).abs() > 1e-6;
        s.lat = r.lat;
        s.lng = r.lng;
        s.alt = r.alt ?? s.alt;
        s.speed = r.speed ?? s.speed;
        s.course = r.course ?? s.course;
        if (r.comment.isNotEmpty) s.comment = r.comment;
        s.lastHeard = r.lastSeen;
        // 这一行的事实现在来自服务器；下一次真的收到它的报文时，
        // _upsertStation 会把标记抹掉。
        s.remote = true;
        if (moved &&
            (s.track.isEmpty ||
                haversine(s.track.last.lat, s.track.last.lng, r.lat, r.lng) >
                    0.02)) {
          s.track = [...s.track, TrackPt(r.lat, r.lng, r.lastSeen)];
          if (s.track.length > maxTrackPts) {
            s.track = s.track.sublist(s.track.length - maxTrackPts);
          }
        }
        if (moved) _bumpStationsVersion();
        continue;
      }
      if (stations.length >= maxStations) break;
      final speed = r.speed;
      stations.add(
        Station(
          call: r.call,
          symbol: r.symbol.isEmpty ? '/' : r.symbol,
          symbolTable: r.symbolTable.isEmpty ? '/' : r.symbolTable,
          lat: r.lat,
          lng: r.lng,
          alt: r.alt,
          speed: speed,
          course: r.course,
          comment: r.comment.isEmpty ? null : r.comment,
          // 服务器给的「最后一次听到」直接当 lastHeard：一个 12 小时前听到的
          // 台站于是显示成离线，不需要另存一个时间字段。
          lastHeard: r.lastSeen,
          status: speed == null
              ? St.online
              : (speed > 1.0 ? St.moving : St.stopped),
          track: [TrackPt(r.lat, r.lng, r.lastSeen)],
          remote: true,
        ),
      );
      added++;
    }
    if (added > 0) {
      _bumpStationsVersion();
      _notify();
      _saveStations();
    }
    return added;
  }

  /// 拉一份 APRSNETCN 的 24 小时台站并合并。
  ///
  /// 只有用户点设置页的「立即同步」才会走到这里：连上链路、切回前台都不自动
  /// 拉，那个请求会带上账号口令，得用户自己按。
  ///
  /// 失败只记一条日志与一个结果，**不改链路状态**：这是搭头，链路本身好不好
  /// 由连接那一层说。
  Future<AcnSyncResult> syncAcnStations() async {
    if (_acnSyncing) return acnLast ?? const AcnSyncResult(added: 0, total: 0);
    if (acnServer.trim().isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-server');
      acnLast = r;
      _notify();
      return r;
    }
    final account = acnAccount.trim();
    final password = acnPassword;
    if (account.isEmpty || password.isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-account');
      acnLast = r;
      _notify();
      return r;
    }
    _acnSyncing = true;
    // 先通知一次：按钮当场变成「同步中…」，否则这一两秒里还能再点一次。
    _notify();
    AcnSyncResult result;
    try {
      final rows = await acn.stations(account: account, password: password);
      final added = mergeAcnStations(rows);
      result = AcnSyncResult(added: added, total: rows.length);
      _log(LogLevel.info, 'APRSNETCN', '台站同步：${rows.length} 台，新增 $added');
    } catch (e) {
      result = AcnSyncResult(added: 0, total: 0, error: _acnError(e));
      _log(LogLevel.error, 'APRSNETCN', '台站同步失败：${result.error}');
    } finally {
      _acnSyncing = false;
    }
    acnLast = result;
    _notify();
    return result;
  }

  /// 把同步异常翻成一句人话（设置页直接显示）
  String _acnError(Object e) {
    if (e is HttpStatusError) {
      if (e.status == 401) return '账号或口令不对';
      if (e.status == 403) return '这个账号没有权限';
      if (e.status == 429) return '请求太频繁';
      return '服务器返回 ${e.status}';
    }
    if (e is TimeoutException) return '服务器没响应';
    return '同步出错';
  }

  /// 保存台站列表到本地
  void _saveStations() {
    unawaited(_saveStationsNow());
  }

  /// 台站列表（收藏/手动联系人/备注）落盘（可 await，供备份导出前强制刷新）
  Future<void> _saveStationsNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      final json = stations
          .map(
            (s) => {
              'call': s.call,
              'symbol': s.symbol,
              'lat': s.lat,
              'lng': s.lng,
              'lastHeard': s.lastHeard.millisecondsSinceEpoch,
              'status': s.status.index,
              'comment': s.comment,
              'favorite': s.favorite,
              'manual': s.manual,
              if (s.remote) 'remote': true,
              if (s.heardVia != null) 'via': s.heardVia,
              if (s.path != null) 'path': s.path,
              if (s.toCall != null && s.toCall!.isNotEmpty) 'toCall': s.toCall,
              if (s.fmo != null) 'fmo': s.fmo,
              if (s.aprslocus != null) 'aprslocus': s.aprslocus,
            },
          )
          .toList();
      p.setString('stations', jsonEncode(json));
    } catch (_) {}
  }

  /// 加载台站列表（含收藏和手动添加的）
  Future<void> _loadStations(SharedPreferences p) async {
    final json = p.getString('stations');
    if (json == null || json.isEmpty) return;
    List<Station> parsed;
    try {
      // 几千条台站对象在主 isolate 构造会把首帧/启动卡住；放到后台 isolate。
      parsed = await compute(_parseSavedStations, json);
    } catch (_) {
      return;
    }
    for (final saved in parsed) {
      final idx = stations.indexWhere((s) => s.call == saved.call);
      if (idx >= 0) {
        final s = stations[idx];
        s.favorite = saved.favorite;
        s.manual = saved.manual;
        s.remote = saved.remote;
        s.heardVia = saved.heardVia;
        s.path = saved.path;
        if (saved.toCall != null) s.toCall = saved.toCall;
        s.aprslocus = saved.aprslocus;
      } else {
        final sym = saved.symbol;
        final special = receiveOthers &&
            (sym == 'R' ||
                sym == '#' ||
                sym == 'W' ||
                sym == 'w' ||
                sym == 'i');
        if (!saved.favorite &&
            !saved.manual &&
            !_matchReceiveFilter(saved.call) &&
            !special) {
          continue;
        }
        stations.add(saved);
      }
    }
  }

  Future<void> flushForBackup() async {
    await persistNow();
    await _saveMessagesNow();
    await _saveStationsNow();
    await _saveChatGroupsNow();
  }

  /// 导入备份并写回偏好之后，就地重载内存状态。
  ///
  /// 从偏好恢复的列表（消息/群聊/台站/已读点）必须先清空再 [_loadPrefs]：
  /// 那些读取函数是「追加」语义，直接重载会得到重复台站/重复消息。
  /// 注意：成就、翻译、服务器连接这些在各自单例里只加载一次，需重启才完全生效，
  /// 所以导入完成后仍要提示用户重启。
  Future<void> reloadFromPrefs() async {
    messages.clear();
    chatGroups.clear();
    stations.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    await _loadPrefs();
    _recalcUnread();
    _bumpStationsVersion();
    _notify();
  }

  // ─── 消息 ───
  /// 会话列表的「单聊」部分：消息中出现过的对方呼号 + 收藏/手动联系人。
  /// （群聊另见 [chatGroups]，群呼号不算单聊。）
  ///
  /// 抽成静态纯函数的目的是让**会话列表**与**ADIF 导出**共用同一套规则：
  /// 这类判定一旦被复制成两份就会漂移（APRSlocus 台站识别就这么翻过车）。
  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) {
    final s = <String>{};
    for (final m in messages) {
      // 排除群聊消息（有 groupId 或收发件人是群呼号）
      if (m.groupId != null) continue;
      final isGroupCall = groups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroupCall) continue;
      s.add(m.sent ? m.to : m.from);
    }
    // 收藏 / 手动联系人也显示在会话列表
    for (final st in stations) {
      if (st.favorite || st.manual) s.add(st.call);
    }
    return s.toList();
  }

  /// 清空全部聊天记录
  void clearMessages() {
    messages.clear();
    unreadMessages = 0;
    _readAt.clear();
    _saveMessages();
    _notify();
  }

  /// 把给定呼号从「收藏 / 手动联系人」中撤下。
  ///
  /// 这两类台站**即使一条消息都没有**也会出现在会话列表里（见 partnersOf），
  /// 所以「删除会话」若只删消息，它们会**继续留在列表里**，看起来像没删掉。
  ///
  /// 只清这两个标记、**不删台站本身** —— 台站仍可能通过 APRS 报文被收到，
  /// 把它从台站列表里抹掉是另一件事，由台站面板的「删除台站」负责。
  void _clearContactFlags(Set<String> targets) {
    if (targets.isEmpty) return;
    var touched = false;
    for (final s in stations) {
      if (targets.contains(s.call.toUpperCase()) && (s.favorite || s.manual)) {
        s.favorite = false;
        s.manual = false;
        touched = true;
      }
    }
    if (touched) {
      // stationsVersion 是会话列表缓存键的一部分（messages_page._partners），
      // 必须推进它，否则列表不刷新、行仍然在。
      _bumpStationsVersion();
      _saveStations();
    }
  }

  /// 删除与某呼号的单聊会话（删该会话消息 + **移出会话列表**，不影响群聊）。
  /// 呼号比较用大写（APRS 呼号大小写不敏感）。
  void deleteConversation(String call) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return;
    messages.removeWhere((m) =>
        m.from.toUpperCase() == target || m.to.toUpperCase() == target);
    // 已读时间点一并清掉，否则重建同名会话时会沿用旧的已读位置
    _readAt.remove(call);
    _readAt.remove(target);
    // 收藏/手动联系人也要撤下，否则没有消息了却仍留在会话列表里
    _clearContactFlags({target});
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(LogLevel.info, '消息', '已删除与 $target 的聊天记录');
  }

  /// 清空某群聊的聊天记录（**保留群组本身**，仅清消息）。
  void clearGroupConversation(String groupId) {
    if (groupId.isEmpty) return;
    messages.removeWhere((m) => m.groupId == groupId);
    _groupReadAt.remove(groupId);
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(LogLevel.info, '消息', '已清空群聊聊天记录');
  }

  /// 批量删除会话（单聊呼号集合 + 群聊 ID 集合），一次性保存与通知。
  /// 单聊：删该呼号的全部消息 + 移出会话列表；群聊：只清消息，保留群组本身。
  /// 呼号一律按大写比对（APRS 呼号大小写不敏感）。
  void deleteConversations(Iterable<String> calls, Iterable<String> groupIds) {
    final cs = calls
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final gs = groupIds.where((e) => e.isNotEmpty).toSet();
    if (cs.isEmpty && gs.isEmpty) return;
    messages.removeWhere((m) {
      if (m.groupId != null) return gs.contains(m.groupId);
      return cs.contains(m.from.toUpperCase()) ||
          cs.contains(m.to.toUpperCase());
    });
    // 已读时间点一并清掉；键的大小写未必统一，按大写比对
    _readAt.removeWhere((k, _) => cs.contains(k.toUpperCase()));
    for (final g in gs) {
      _groupReadAt.remove(g);
    }
    // 同上：收藏/手动联系人也撤下，保证选中的会话行确实从列表消失
    _clearContactFlags(cs);
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(
      LogLevel.info,
      '消息',
      '已删除 ${cs.length} 个单聊、${gs.length} 个群聊的聊天记录',
    );
  }

  /// 呼号归一化。
  ///
  /// APRS 呼号大小写不敏感，而各处来源不一（手动添加会 toUpperCase、
  /// 报文里的可能原样小写）—— 不归一化就会出现「已读写在 A 键、
  /// 统计时看 B 键」这种红点永不消除的情况。
  static String normCall(String call) => call.trim().toUpperCase();

  /// 消息属于哪个会话（'c:呼号' 或 'g:群ID'）
  static String convKeyOfMsg(AprsMsg m) => m.groupId != null
      ? 'g:${m.groupId}'
      : 'c:${normCall(m.from)}';

  /// 当前正在查看的会话键（null = 不在任何会话里）。
  ///
  /// 由消息页设置。未读计算会**跳过它** —— 否则「正看着的会话来了一条新消息」
  /// 会产生一个必须退出再进才能消掉的红点。
  String? _activeConvKey;

  /// 设置当前查看的会话（消息页调用；传 null 表示回到列表/切走标签页）
  void setActiveConversation({String? call, String? groupId}) {
    final String? k;
    if (groupId != null) {
      k = 'g:$groupId';
    } else if (call != null && call.trim().isNotEmpty) {
      k = 'c:${normCall(call)}';
    } else {
      k = null;
    }
    if (k == _activeConvKey) return;
    _activeConvKey = k;
    _recalcUnread();
  }

  /// 某会话的未读数（该呼号收到的、晚于已读时间点的消息数）
  int conversationUnread(String call) {
    final key = normCall(call);
    final readAt = _readAt[key];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && m.groupId == null && normCall(m.from) == key) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  /// 标记某会话已读
  void markConversationRead(String call) {
    _readAt[normCall(call)] = DateTime.now();
    _recalcUnread();
    _saveMessages();
  }

  /// 某群聊的未读数（该群收到的、晚于已读时间点的消息数）
  int groupUnreadCount(String groupId) {
    final readAt = _groupReadAt[groupId];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && !m.system && m.groupId == groupId) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  /// 标记某群聊已读
  void markGroupRead(String groupId) {
    _groupReadAt[groupId] = DateTime.now();
    // 原先这里**漏了重算**：只写已读时间点、不更新 unreadMessages，
    // 于是「读完群聊，底部红点不消失」。
    _recalcUnread();
    _saveMessages();
  }

  /// 供测试驱动未读重算（生产代码不要调用 —— 未读会在收消息/标记已读时自动重算）
  @visibleForTesting
  void recalcUnreadForTest() => _recalcUnread();

  /// 重新计算全局未读数（**未读数的唯一真源**）
  ///
  /// 两条规则：
  ///   ① 呼号归一化后比对，避免大小写导致「已读却仍算未读」
  ///   ② **跳过当前正在查看的会话** —— 用户正看着它，不该有红点
  void _recalcUnread() {
    int n = 0;
    for (final m in messages) {
      if (m.sent || m.system) continue;
      if (_activeConvKey != null && convKeyOfMsg(m) == _activeConvKey) continue;
      final readAt = m.groupId != null
          ? _groupReadAt[m.groupId]
          : _readAt[normCall(m.from)];
      if (readAt == null || m.time.isAfter(readAt)) n++;
    }
    if (n != unreadMessages) {
      unreadMessages = n;
      _notify();
    }
  }

  /// 清零全部未读消息（进入消息页时调用）
  void clearUnread() {
    if (unreadMessages == 0) return;
    final now = DateTime.now();
    for (final m in messages) {
      if (!m.sent) {
        if (m.groupId != null) {
          _groupReadAt[m.groupId!] = now;
        } else {
          // 归一化：与 _recalcUnread 用同一个键
          _readAt[normCall(m.from)] = now;
        }
      }
    }
    // 统一交给重算，而不是直接写 0 —— 否则可能与真实状态脱节
    unreadMessages = 0;
    _recalcUnread();
    _notify();
  }

  /// 删除联系人（收藏/手动台站）
  void removeContact(String call) {
    stations.removeWhere((s) => s.call == call);
    _bumpStationsVersion();
    _saveStations();
    _notify();
  }

  /// 发送私聊消息。
  ///
  /// [text] 是**用户写的原文**（聊天记录按它显示）；
  /// [sentAs] 是**实际发到空中的文本**（发送前翻译时传入译文）。
  /// 空中的报文用 `sentAs ?? text`，长度限制也按空中内容判定 ——
  /// 否则会出现「原文 60 字符通过、译文 80 字符被对端丢弃」这种静默失败。
  // ─── 我的其他 SSID ───
  //
  // 同一个呼号常有多台设备（手机 -7、电脑 -9、车载 -13），台站列表里它们是
  // 一个个独立台站。快捷面板把它们单列出来：自己的设备应当一眼看到，
  // 而不是在一堆别人的台站里找。

  /// 同呼号下、除本机 ID 以外的台站（新听到的在前，最多 12 台）
  List<Station> get myOtherSsidStations {
    final me = myFullCall.toUpperCase();
    final base = _baseCall(me);
    final list = stations
        .where((s) =>
            s.call.toUpperCase() != me &&
            _baseCall(s.call.toUpperCase()) == base)
        .toList()
      ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
    return list.length > 12 ? list.sublist(0, 12) : list;
  }

  /// 给另一个 SSID 发一条远程指令（`!AL ACT` 之类）。
  ///
  /// 源呼号**强制**是本机 ID：对方要靠「基础呼号相同」来认指令，
  /// 用别的 ID 发出去照样能认，但会话里会让人搞不清是谁下发的。
  bool sendSsidCommand(String call, SsidCmd cmd) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!msgLinkUp) return false;
    sendMessage(target, ssidCmdText(cmd), fromCall: myFullCall);
    _log(LogLevel.info, '远程', '已向 $target 发送指令 ${ssidCmdCode(cmd)}');
    return true;
  }

  /// 执行一条远程指令（只有同呼号的另一个 SSID 发来的才会走到这里）。
  void applySsidCommand(SsidCmd cmd) {
    switch (cmd) {
      case SsidCmd.activate:
        // 激活 = 把定位跑起来，并顺手发一次位置：对端要能「看见它醒了」。
        // 没开自动上报就不自作主张打开（那是本机用户的开关），只发这一帧。
        unawaited(ensureLocationRunning());
        sendBeacon();
        _log(LogLevel.info, '远程', '收到激活指令');
      case SsidCmd.beacon:
        sendBeacon();
        _log(LogLevel.info, '远程', '收到发信标指令');
      case SsidCmd.stop:
        setBeaconEnabled(false);
        _log(LogLevel.info, '远程', '收到停止上报指令');
    }
    _notify();
  }

  /// 这条消息是不是发给我的远程指令；是就执行并返回 true
  bool _maybeSsidCommand(String src, String text) {
    final cmd = parseSsidCommand(text);
    if (cmd == null) return false;
    final me = myFullCall.toUpperCase();
    final from = src.trim().toUpperCase();
    // 只认同一基础呼号，且不是从本机 ID 发出来的（否则自己发一条就自己执行）
    if (from == me) return false;
    if (_baseCall(from) != _baseCall(me)) {
      _log(LogLevel.warn, '远程', '忽略外人发来的指令：$from ${ssidCmdCode(cmd)}');
      return false;
    }
    applySsidCommand(cmd);
    return true;
  }

  /// 是否接收**发给同一呼号其他 SSID** 的消息。
  ///
  /// 开：对方发给 `BG7LZQ-9` 的报文，本机（`BG7LZQ-7`）也收下，气泡上标出来；
  /// 关：只收发给本机 ID 的，其余当场忽略 —— 多台设备并用时，可以让每台只回
  /// 自己的那一份。默认开（用户先要的是「都收到」）。
  bool acceptOtherSsidMsgs = true;

  void setAcceptOtherSsidMsgs(bool v) {
    if (acceptOtherSsidMsgs == v) return;
    acceptOtherSsidMsgs = v;
    persist();
    _notify();
  }

  /// 消息发送身份：默认本机 ID，可以临时选用自己另一个 SSID
  ///
  /// 只影响**消息**报文的源呼号。myCall、信标、连接身份都不动 ——
  /// 那些是这台设备的固定身份，改了会把整个会话的对端搞乱。
  String? msgSendAs;

  void setMsgSendAs(String? call) {
    final v = (call == null || call.trim().isEmpty)
        ? null
        : call.trim().toUpperCase();
    if (v == msgSendAs) return;
    msgSendAs = v;
    _notify();
  }

  /// 实际用来发消息的呼号
  String get msgSendCall => dataSourceMsg == srcK10 ? myFullCall : (msgSendAs ?? myFullCall);

  // ─── 消息重发（对方没回执时按设定重试）──
  //
  /// 消息重发总开关（用户要求可以自己选择开或关，默认开）。
  bool msgResend = true;

  /// 重发间隔可选值（秒）。它在等着的那几秒里会显示在气泡底下。
  static const msgResendGapChoices = [15, 30, 60, 120];

  /// 重发间隔（秒）：发出后等这么久没有回执，就重发一次。
  int msgResendGapSec = 30;

  /// 重发次数可选值。0 不在里面 —— 想关就关总开关。
  static const msgResendTimesChoices = [1, 2, 3, 5];

  /// 最多重发几次。
  int msgResendTimes = 2;

  /// 正在等回执的消息：msgid → 任务。只在内存里；冷启后仍留着的是
  /// [AprsMsg.tries]，那是历史（这条消息当时确实重发过）。
  final Map<String, MsgResend> _msgResend = {};

  /// 用户在倒计时里点了「别发了」的那几条（只在内存里）。
  ///
  /// 冷启后本来就没有倒计时，所以这条记性也不必跟着磁盘走；它只负责让
  /// 气泡底下写一句「已取消重发」，并让那一条还能点一下再发。
  final Set<String> _msgResendStopped = {};

  void setMsgResend(bool v) {
    if (msgResend == v) return;
    msgResend = v;
    // 关掉就是「不要再替我发」：手上排着的也一起取消，否则关了之后还会
    // 冒出几次重发，比不关更让人糊涂。
    if (!v) {
      _msgResend.clear();
      _msgResendStopped.clear();
    }
    persist();
    _notify();
  }

  void setMsgResendGap(int sec) {
    final v = msgResendGapChoices.contains(sec) ? sec : 30;
    if (msgResendGapSec == v) return;
    msgResendGapSec = v;
    persist();
    _notify();
  }

  void setMsgResendTimes(int n) {
    final v = msgResendTimesChoices.contains(n) ? n : 2;
    if (msgResendTimes == v) return;
    msgResendTimes = v;
    persist();
    _notify();
  }

  /// 这条消息还在等回执吗（气泡底下要显示倒计时）。
  MsgResend? msgResendOf(String? id) =>
      id == null ? null : _msgResend[id];

  /// 离下一次重发还有几秒（没在等就是 null）。
  int? msgResendInSec(String? id) {
    final t = msgResendOf(id);
    if (t == null) return null;
    final left = t.dueAt.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  /// 这条正在倒计时吗（气泡上点一下就是取消这一轮重发）。
  bool msgResendCounting(AprsMsg m) => msgResendOf(m.id) != null;

  /// 取消这一条手上的重发（用户 2026-11-13：「如果消息在重发倒计时过程中，
  /// 可以选择该消息取消重发」）。
  ///
  /// 只摘掉还没走完的那一轮：**已经发出去的那几包收不回来**，消息上留着的
  /// [AprsMsg.tries] 是历史，不改。之后想再试就再点一下（[resendMessage]）。
  /// 返回 true = 真有一条在等着，被取消了。
  bool cancelMsgResend(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return false;
    final had = _msgResend.remove(id) != null;
    _msgResendStopped.add(id);
    if (had) {
      _log(LogLevel.info, '消息', '取消发给 ${m.to} 的重发（编号 $id）');
    }
    _notify();
    return had;
  }

  /// 这条的重发被用户取消了（气泡底下写一句，点一下能再发一轮）。
  bool msgResendCancelled(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.id != null &&
      _msgResendStopped.contains(m.id) &&
      _msgResend[m.id] == null;

  /// 把一条刚发出的私聊排上重发。链路没连上就不排（那一包根本没发出去）。
  void _armMsgResend(String id, String raw, String to) {
    // K10 CPS may have an uncertain result: explicit resend only.
    if (dataSourceMsg == srcK10 || !msgResend) return;
    _msgResendStopped.remove(id);
    _msgResend[id] = MsgResend(
      id,
      raw,
      to,
      DateTime.now().add(Duration(seconds: msgResendGapSec)),
    );
  }

  /// 把这条消息的「已重发次数」加一并落盘。
  void _noteMsgTries(String id) {
    for (final m in messages) {
      if (m.id == id && m.sent) {
        m.tries += 1;
        break;
      }
    }
    _saveMessages();
  }

  /// 秒 tick 里跑的一步：到点的重发、次数用完的收尾。
  ///
  /// [now] 由调用方给，测试可以直接把时间拨快（见 `test/msg_resend_test.dart`）。
  /// 电台控制的 1 秒心跳。
  ///
  /// 两件事：启动后自己连一次（用户开着这个开关就说明他想连）；连着的时候
  /// 每 3 秒读一次读数，人在墙上拧旋钮、面板上的频率也会跟着变。
  /// 连不上时每 8 秒重试一次：rigctld 刚起、Wi-Fi 抖动都能自己缓过来。
  void _tickRig() {
    if (_disposed || kIsWeb) return;
    final now = DateTime.now();
    // 连接失败后定期重试（rigctld 刚起、网络抖动），不再只试一次。
    if (rigOn &&
        !rigConnected &&
        !rigBusy &&
        rigEffHost.isNotEmpty &&
        rigEffPort > 0) {
      final last = _rigAutoAt;
      if (last == null || now.difference(last).inSeconds >= 8) {
        _rigAutoAt = now;
        unawaited(_connectRig());
      }
      return;
    }
    if (!rigConnected) return;
    final last = _rigPollAt;
    if (last != null && now.difference(last).inSeconds < 3) return;
    _rigPollAt = now;
    unawaited(_refreshRig());
  }

  void _tickMsgResend(DateTime now) {
    if (_msgResend.isEmpty) return;
    var changed = false;
    // 只有「链路在线、正在倒计时」的那几秒才每秒通知一次（气泡底下那句
    // 「N 秒后重发」要真的在走）。断线等待时不通知 —— 那时倒计时本来就不走，
    // 每秒重画一遍全应用只是白烧电。
    var counting = false;
    for (final t in _msgResend.values.toList()) {
      // 链路一直不回来就别永远挂着：超过 15 分钟算放弃，气泡上说未收到回执。
      if (now.difference(t.startedAt) > const Duration(minutes: 15)) {
        _msgResend.remove(t.id);
        _log(LogLevel.warn, '消息',
            '等了 15 分钟没能重发 ${t.to} 这一条，放弃（编号 ${t.id}）');
        changed = true;
        continue;
      }
      if (now.isBefore(t.dueAt)) {
        if (msgLinkUp) counting = true;
        continue;
      }
      if (t.tries >= msgResendTimes) {
        // 次数用完：从表里摘掉，气泡改由 `m.tries > 0 && !acked` 说明结果。
        _msgResend.remove(t.id);
        _log(LogLevel.warn, '消息',
            '重发 ${t.tries} 次仍未收到 ${t.to} 的回执（编号 ${t.id}）');
        changed = true;
        continue;
      }
      if (!msgLinkUp) {
        // 链路断了：停在原地等它回来，这段时间不算次数、也不倒计时。
        t.dueAt = now.add(const Duration(seconds: 2));
        continue;
      }
      _sendRawMsg(t.raw);
      t.tries += 1;
      t.dueAt = now.add(Duration(seconds: msgResendGapSec));
      _noteMsgTries(t.id);
      _log(LogLevel.info, '消息',
          '${t.to} 没有回执，第 ${t.tries} 次重发（编号 ${t.id}）');
      changed = true;
      counting = true;
    }
    if (changed || counting) _notify();
  }

  /// 这条消息「发了几轮都没回执」吗？
  ///
  /// 判据是「重发过至少一次、没回执、而且手上没有正在等回执的任务」—— 也就是
  /// 上一轮重发次数已经用完。这时气泡底下写明白结果，点一下能重新来一轮
  /// （用户 2026-11-13：「如果发送依旧失败的话，可以点击那个未发送成功的消息，
  /// 重新激活发送」）。
  bool msgResendGaveUp(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.tries > 0 &&
      _msgResend[m.id] == null;

  String? _frameFor(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return null;
    var text = m.sentAs ?? m.text;
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      final station = (m.stationCall ?? '').trim().toUpperCase();
      text = StrategyProto.encodeLocation(
        StrategyProto.makeId(myCall, 0),
        m.lat!,
        m.lng!,
        label: station.isEmpty ? '' : 'S:$station',
      );
    }
    return AprsFmt.message(m.from, m.to, text, id, path: txPathMsg);
  }

  /// 手动重发一条没送达的消息（用户点那个气泡）。
  ///
  /// 立刻再发一包，并把重发计数器重新排上（重发开关关着时就只发这一包）。
  /// 返回 false = 现在发不出去（没有可用链路 / 这条不可重发），由界面说一声。
  bool resendMessage(AprsMsg m) {
    if (!m.sent || m.acked || m.groupId != null) return false;
    if (!msgLinkUp) return false;
    final raw = _frameFor(m);
    if (raw == null) return false;
    if (dataSourceMsg == srcK10) {
      if (_sendRawMsg(raw, onK10Result: (ok) => _noteK10MessageTx(m, ok)) != null) {
        return false;
      }
      m.k10Tx = K10MessageTx.queued;
      _saveMessages();
      _notify();
      return true;
    }
    if (m.k10Tx != null) return false;
    _sendRawMsg(raw);
    m.tries = 0;
    _msgResendStopped.remove(m.id);
    if (msgResend && m.id != null) {
      _msgResend[m.id!] = MsgResend(
        m.id!,
        raw,
        m.to,
        DateTime.now().add(Duration(seconds: msgResendGapSec)),
      );
    }
    _saveMessages();
    _log(LogLevel.info, '消息', '手动重发给 ${m.to}（编号 ${m.id}）');
    _notify();
    return true;
  }

  /// 测试用：手动跑一步重发（把时间拨到 [now]）。
  @visibleForTesting
  void debugTickMsgResend(DateTime now) => _tickMsgResend(now);

  void _noteK10MessageTx(AprsMsg message, bool accepted) {
    message.k10Tx = accepted ? K10MessageTx.accepted : K10MessageTx.unconfirmed;
    _saveMessages();
    _notify();
  }

  String? _k10MessageId() {
    const idSpace = 100000;
    final used = {
      for (final message in messages)
        if (message.sent && message.id != null) message.id!,
    };
    final start = DateTime.now().millisecondsSinceEpoch % idSpace;
    for (var offset = 0; offset < idSpace && offset <= used.length; offset++) {
      final id = ((start + offset) % idSpace).toString().padLeft(5, '0');
      if (!used.contains(id)) return id;
    }
    return null;
  }

  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    if (text.trim().isEmpty) return 'bad-format';
    // 防止误发给群呼号：重定向到对应群聊
    for (final g in chatGroups) {
      if (g.groupCall.toUpperCase() == to.toUpperCase()) {
        sendGroupMessage(g.groupCall, text, groupId: g.id);
        return null;
      }
    }
    // 发送身份：默认本机 ID，也可以选用自己另一个 SSID
    //（收到“发给另一个 SSID”的消息时用）。只换这一帧消息的源呼号，
    // 不动 myCall 与信标/连接身份。[fromCall] 由调用方强制指定（远程指令）。
    final from = fromCall ?? msgSendCall;
    final wire = (sentAs ?? text).trim();
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued) {
      to = to.trim().toUpperCase();
      if (!RfRelay.validCall(to) || wire.contains('{')) return 'bad-format';
      if (utf8.encode(wire).length > k10MessageByteLimit) return 'too-long';
    }
    // TNC（射频）模式下的长度限制：APRS101 规定消息文本上限 67 字符。
    // 超长时报文会被对端 TNC/网关丢弃，与其静默失败不如在源头拦住。
    if (usingRfMsg && wire.length > tncMaxMsgLen) {
      _log(LogLevel.warn, '消息',
          '射频模式下单条消息限 $tncMaxMsgLen 字符，已中止发送（${wire.length} 字符）');
      _notify();
      return 'too-long';
    }
    final id = k10Queued ? _k10MessageId() : AprsFmt.randId();
    if (id == null) return 'busy';
    final raw = AprsFmt.message(from, to, wire, id, path: txPathMsg);
    final message = AprsMsg(from, to, text.trim(), DateTime.now(),
        sent: true, id: id, sentAs: sentAs == null ? null : wire,
        k10Tx: k10Queued ? K10MessageTx.queued : null);
    if (k10Queued) {
      final error = _sendRawMsg(raw, onK10Result: (accepted) {
        _noteK10MessageTx(message, accepted);
        if (accepted) AchievementCenter.instance.bump('sendMsg');
      });
      if (error != null) return error;
    }
    messages.insert(0, message);
    _saveMessages();
    if (k10Queued) {
      _notify();
      return null;
    }
    packetsTx++;
    AchievementCenter.instance.bump('sendMsg'); // 我发出去了吗？
    if (msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      _armMsgResend(id, raw, to);
    }
    _log(LogLevel.info, '消息', '发送给 $to：$text');
    _pushPacket(
      Packet(
        raw,
        from,
        'APRS',
        'message',
        DateTime.now(),
        source: dataSourceMsg,
        info: '发给 $to：$text',
      ),
    );
    _notify();
    return null;
  }

  // ─── 私聊位置点 ───

  /// 私聊发送一个位置点：`$M1 Q <ID> <lat>,<lng>`（见 [StrategyProto.encodeLocation]）。
  ///
  /// **走与普通私信同一套投递路径**（带 ack 的单播、射频限长、无连接时只本地
  /// 入库），因此对方收到时就是一条普通 APRS 消息；本端把它存成一条
  /// `type='location'` 的**可点气泡**，坐标落在 [AprsMsg.lat]/[AprsMsg.lng]，
  /// 点一下跳主地图。它**不是**策略图层元素 —— 不会 `_ingestStrategy`，也就
  /// 不会进入/污染对应群的策略图层。
  ///
  /// 返回是否成功发出（坐标非法/无连接时返回 false，由调用方提示）。
  ///
  /// [asStation] 非空表示这是「分享某个台站」而非自由选点：该呼号会随帧的标签
  /// 字段一起发出去，接收端据此把气泡渲染成台站卡片（点按开台站面板）；同时
  /// 本端气泡文案就用该呼号，比干巴巴的「位置点」清楚。
  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    final target = to.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!StrategyProto.validLocation(
        StrategyFrame(op: 'Q', lat: lat, lng: lng))) {
      _log(LogLevel.warn, '消息', '位置点坐标非法（$lat,$lng），已中止');
      return false;
    }
    final station = (asStation ?? '').trim().toUpperCase();
    final label = station.isEmpty ? '' : 'S:$station';
    final frame = StrategyProto.encodeLocation(
      StrategyProto.makeId(myCall, 0),
      lat,
      lng,
      label: label,
    );
    final id = AprsFmt.randId();
    // 私聊是点对点：用带 ack 的单播（与 [sendMessage] 一致），射频下靠对方
    // 标准自动 ack 确认送达 —— 位置点丢了对双方都没意义，值得要回执。
    final raw = AprsFmt.message(myFullCall, target, frame, id, path: txPathMsg);
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued && _sendRawMsg(raw) != null) return false;
    messages.insert(
      0,
      AprsMsg(
        myFullCall,
        target,
        station.isEmpty ? l10n.msgLocation : station,
        DateTime.now(),
        sent: true,
        id: id,
        type: 'location',
        lat: lat,
        lng: lng,
        stationCall: station.isEmpty ? null : station,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _saveMessages();
    if (!k10Queued) packetsTx++;
    AchievementCenter.instance.bump('sendMsg');
    if (!k10Queued && msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      _armMsgResend(id, raw, target);
    }
    _log(LogLevel.info, '消息', '发送位置点给 $target：${frame}');
    _pushPacket(
      Packet(raw, myFullCall, 'APRS', 'message', DateTime.now(),
          source: dataSourceMsg, info: '发给 $target 位置点：${frame}'),
    );
    _notify();
    return true;
  }

  /// 收到私聊位置点（[src] 发来，[frame] 已解析）：插一条可点气泡。
  void _ingestPrivateLocation(String src, StrategyFrame frame) {
    // 标签形如 `S:<CALL>` 表示这是「分享台站」，其余一律当自由选点。
    final st = _stationFromLabel(frame.label);
    messages.insert(
      0,
      AprsMsg(
        src,
        myFullCall,
        st ?? l10n.msgLocation,
        DateTime.now(),
        type: 'location',
        lat: frame.lat,
        lng: frame.lng,
        stationCall: st,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _recalcUnread();
    _saveMessages();
    AchievementCenter.instance.bump('receiveMsg');
    _emitNewMessage(src, l10n.msgLocation, null);
    _notify();
  }

  /// 从位置点帧的标签里取台站呼号（`S:<CALL>`），没有/格式不对则返回 null。
  static String? _stationFromLabel(String label) {
    final t = label.trim().toUpperCase();
    if (!t.startsWith('S:')) return null;
    final call = t.substring(2).trim();
    return AppState.isValidCallsign(call) ? call : null;
  }

  /// 群发：向群呼号广播消息（所有监听该群呼号的人都能收到）。
  ///
  /// 使用 no-ack 格式 `{id_`：群呼号不是真实台站，若每个成员都自动回 ack，
  /// 共享信道上会瞬间挤满回执噪声 —— 射频下尤其致命。需要送达确认的场景
  /// （如策略地图帧）改用带 ack 的单播发送，见 [_sendStrategyFrame]。
  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    if (text.trim().isEmpty || groupCall.isEmpty) return 0;
    final id = AprsFmt.randId();
    final raw = AprsFmt.messageNoAck(
        myFullCall, groupCall, text.trim(), id, path: txPathMsg);
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued && _sendRawMsg(raw) != null) return 0;
    AchievementCenter.instance.bump('sendMsg'); // 我发出去了吗？
    messages.insert(
      0,
      AprsMsg(
        myFullCall,
        groupCall,
        text.trim(),
        DateTime.now(),
        sent: true,
        id: id,
        groupId: groupId,
      ),
    );
    _saveMessages();
    if (!k10Queued) packetsTx++;
    if (!k10Queued && msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
    }
    _log(LogLevel.info, '群发', '发送到 $groupCall：$text');
    _pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'message',
        DateTime.now(),
        source: dataSourceMsg,
        info: '群发到 $groupCall：$text',
      ),
    );
    _notify();
    return 1;
  }

  // ─── 群聊管理 ───
  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) {
    // 生成群呼号：{群主呼号}-G{序号}
    final gc = groupCall ?? _generateGroupCall(owner ?? myCall);
    final g = ChatGroup(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      groupCall: gc,
      owner: owner ?? myCall,
    );
    // 初始化成员状态。
    //
    // 旧实现把**所有人**（含群主自己）都置为 pending，于是成员列表里
    // 「群主」显示成「待确认」，而 recipients 只收 joined → 群主自己
    // 反而不在收件人里。现在：群主立即 joined，其余人 pending。
    g.memberStatus[g.owner.toUpperCase()] = GroupMemberStatus.joined;
    for (final m in members) {
      final who = m.toUpperCase();
      if (who == g.owner.toUpperCase()) continue;
      g.memberStatus[who] = GroupMemberStatus.pending;
    }
    chatGroups.add(g);
    _saveChatGroups();
    AchievementCenter.instance.bump('gather'); // 紧急集合！
    _log(LogLevel.info, '群聊', '创建群组 ${g.name} ($gc)');
    _notify();
    return g;
  }

  /// 生成群呼号：`{呼号}-G{序号}`（不超过 9 字符）。
  ///
  /// 射频下同样用带序号的 `-G` 呼号：APRS 呼号 9 字符上限由末尾截断兜底，
  /// 不带序号反而会让同群主的多个群复用同一呼号。
  String _generateGroupCall(String ownerCall) {
    final base = ownerCall.replaceAll(RegExp(r'-\w+$'), ''); // 去掉 SSID
    // 找到此群主最大的序号
    int maxIdx = 0;
    for (final g in chatGroups) {
      if (g.owner.toUpperCase() == ownerCall.toUpperCase()) {
        final m = RegExp(r'-G(\d+)$').firstMatch(g.groupCall);
        if (m != null) {
          final idx = int.tryParse(m.group(1)!) ?? 0;
          if (idx > maxIdx) maxIdx = idx;
        }
      }
    }
    final nextIdx = maxIdx + 1;
    final call = '$base-G$nextIdx';
    return call.length > 9 ? call.substring(0, 9) : call;
  }

  /// 群主发送邀请给成员
  /// 无论当前是否连接都尝试发送（若刚建群触发重连，connected 可能短暂为 false）
  void sendInvite(String groupCall, String memberCall, String groupName) {
    final raw = AprsFmt.message(
      myFullCall,
      memberCall,
      'INVITE $groupCall $groupName',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    _log(LogLevel.info, '群聊', '发送邀请给 $memberCall：$groupCall $groupName');
  }

  /// 成员确认加入（发给群主）
  void sendJoinConfirm(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      myFullCall,
      ownerCall,
      'JOIN_CONFIRM $groupCall',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    // 同时更新本地状态：否则「我点了同意」但成员表里自己仍是 pending，
    // 群里也看不到自己加入 —— 表现为「确认了却没进群」。
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.joined;
      _saveChatGroups();
      _addGroupSystemMsg(g.id, l10n.grpSysJoined(myCall.toUpperCase()));
      _notify();
    }
    _log(LogLevel.info, '群聊', '确认加入 $groupCall');
  }

  /// 成员离开（发给群主）
  void sendLeave(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      myFullCall,
      ownerCall,
      'LEFT $groupCall',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(myCall.toUpperCase());
      _saveChatGroups();
      _addGroupSystemMsg(g.id, l10n.grpSysLeft(myCall.toUpperCase()));
      _notify();
    }
    _log(LogLevel.info, '群聊', '离开 $groupCall');
  }

  /// 尽力发送：连接就发，未连接只记录（等待重连后由定时器补发待发队列）
  void _trySend(String raw) {
    if (dataSourceMsg == srcK10) {
      _sendRawMsg(raw);
      return;
    }
    if (msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      packetsTx++;
    } else {
      _pendingTx.add(raw);
      _log(LogLevel.debug, '消息', '未连接，加入待发队列');
    }
  }

  /// 连接成功后补发待发队列
  void _flushPendingTx() {
    if (_pendingTx.isEmpty || dataSourceMsg == srcK10) return;
    final list = List<String>.from(_pendingTx);
    _pendingTx.clear();
    for (final raw in list) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      packetsTx++;
    }
    _log(LogLevel.info, '消息', '补发 ${list.length} 条待发消息');
    _notify();
  }

  /// 更新群聊
  void updateGroup(String groupId,
      {String? name, Set<String>? members, Set<String>? remove}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    if (name != null) g.name = name;
    if (members != null) {
      // 添加新成员为 pending，不在列表中的保持不变
      for (final m in members) {
        g.memberStatus.putIfAbsent(
          m.toUpperCase(),
          () => GroupMemberStatus.pending,
        );
      }
    }
    if (remove != null) {
      for (final m in remove) {
        final who = m.toUpperCase();
        g.memberStatus.remove(who);
        g.activeMembers.remove(who);
      }
    }
    _saveChatGroups();
    _notify();
  }

  /// 按群名或群呼号查群（大小写不敏感）。找不到返回 null。
  ChatGroup? findGroup(String query) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) return null;
    return chatGroups
        .where((g) =>
            g.groupCall.toUpperCase() == q || g.name.toUpperCase() == q)
        .firstOrNull;
  }

  /// 设置自己在某个群里的成员状态（加入 / 退出）。返回群名，找不到返回 null。
  String? setMyGroupMembership(String groupId, bool joined) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return null;
    final me = myCall.toUpperCase();
    if (joined) {
      g.memberStatus[me] = GroupMemberStatus.joined;
      g.activeMembers.add(me);
    } else {
      g.memberStatus[me] = GroupMemberStatus.left;
      g.activeMembers.remove(me);
    }
    _saveChatGroups();
    _notify();
    return g.name;
  }

  void deleteGroup(String groupId) {
    chatGroups.removeWhere((g) => g.id == groupId);
    _saveChatGroups();
    _notify();
  }

  String _lastFilter = ''; // 上次连接使用的过滤器，避免无效重连

  void _saveChatGroups() {
    unawaited(_saveChatGroupsNow());
    // 群组变更 → 仅在过滤器实际变化时更新并重连
    if (connected) {
      final newFilter = filterString;
      if (_lastFilter != newFilter) {
        aprs.filter = newFilter;
        _log(LogLevel.info, '连接', '群组变更，更新过滤器: $newFilter');
        reconnect();
      }
    }
  }

  /// 群聊列表落盘（可 await，供备份导出前强制刷新）
  Future<void> _saveChatGroupsNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      final json = jsonEncode(chatGroups.map((g) => g.toJson()).toList());
      p.setString('chatGroups', json);
    } catch (_) {}
  }

  // ─── 策略地图（群内共享的标点/线/圈/集合点，走 APRS msg）───

  /// 某群的策略元素（按最后修改时间排序，新元素在后，画图时后画的盖住先画的）。
  List<StrategyItem> strategyOf(String groupCall) => strategyItems.values
      .where((e) => e.groupCall == groupCall.toUpperCase())
      .toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  /// 全部策略元素（跨群），用于「从群聊消息跳进策略地图」这类没有群上下文的地方。
  List<StrategyItem> get allStrategy =>
      strategyItems.values.toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  /// 策略元素的类型名（跟随界面语言）。
  String _strategyKindLabel(StrategyKind k) => switch (k) {
    StrategyKind.point => l10n.strategyAddPoint,
    StrategyKind.line => l10n.strategyAddLine,
    StrategyKind.circle => l10n.strategyAddCircle,
    StrategyKind.rally => l10n.strategyAddRally,
  };

  /// 在群聊里插一条「谁共享/更新/删除了什么」的可点击提示（[type]=strategy）。
  /// 策略帧本身不进聊天列表，但**留一条提示** —— 否则用户看不出图层变过。
  ///
  /// [action]：`add`（新建）/ `update`（改动，含划线）/ `delete`（删除）/ `clear`（清空）。
  /// 文案在**本机**按本机语言生成（不是从空中收来的），所以各端显示各自的语言。
  void _strategyNotice(
    String groupId,
    String owner,
    StrategyKind? kind, {
    String action = 'add',
  }) {
    final String text;
    if (action == 'clear') {
      text = l10n.strategyClearedMsg(owner);
    } else {
      final k = _strategyKindLabel(kind ?? StrategyKind.point);
      text = switch (action) {
        'delete' => l10n.strategyDeletedItem(owner, k),
        'update' => l10n.strategyUpdatedItem(owner, k),
        _ => l10n.strategySharedItem(owner, k),
      };
    }
    _addGroupSystemMsg(groupId, text, type: 'strategy');
  }

  /// 群成员里「有可用 APRS 坐标」的台站 —— 策略地图上的队友位置。
  ///
  /// 位置**不是**策略协议的一部分：它就是普通 APRS 信标（`Station`），
  /// 所以队友不需要做任何额外操作，只要在报位置就会出现在这里。方位角取
  /// [Station.course]（信标里的航向字节；静止/无航向时为 null，UI 不画角标）。
  ///
  /// 匹配用**去 SSID 的基础呼号**：群成员表里存的是 `BG7LZQ-9` 或 `BG7LZQ`，
  /// 而台站表里是设备实际报的呼号，两边 SSID 常常对不上。
  List<Station> strategyTeammates(ChatGroup g) {
    final out = <Station>[];
    final seen = <String>{};
    final me = _baseCall(myCall);
    for (final member in {...g.allMemberCalls, ...g.activeMembers}) {
      final mb = _baseCall(member);
      // 自己不用画成「队友」，我的位置地图上本来就有
      if (mb == me) continue;
      for (final s in stations) {
        if (s.baseCall.toUpperCase() != mb) continue;
        // (0,0) 是「无定位」哨兵值，画在几内亚湾外海 —— 不能当队友位置
        if (s.lat == 0 && s.lng == 0) continue;
        if (!seen.add(s.call)) continue;
        out.add(s);
      }
    }
    return out;
  }

  /// 群呼号 → 群记录
  ChatGroup? _groupByCall(String groupCall) => chatGroups
      .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
      .firstOrNull;

  /// 去掉 SSID 的基呼号。元素 owner 一律用它 —— 收信头里的 `src` 带 `-7`，
  /// 而本地 [myCall] 不带，不归一化就会把「自己发的」当成别人发的。
  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(RegExp(r'-\w+$'), '');

  /// 生成一个群内不撞的短 ID
  String _nextStrategyId(String groupCall) {
    final gc = groupCall.toUpperCase();
    var seq = (_strategySeq[gc] ?? 0) + 1;
    // 与图上已有元素（含别人放的）去重，避免 ID 碰撞覆盖别人的元素
    while (strategyItems.containsKey('$gc|${StrategyProto.makeId(myCall, seq)}')) {
      seq++;
    }
    _strategySeq[gc] = seq;
    return StrategyProto.makeId(myCall, seq);
  }

  /// 广播一条策略帧到群呼号。APRS-IS 与射频都走这条。
  ///
  /// 帧长两种媒介都按 APRS101 的 **67 字符消息文本上限**（[StrategyProto] 编码
  /// 时已保证，超长的线自动分片）—— 这是消息体自身的限制，与 AX.25 帧上限无关。
  ///
  /// 两种媒介的送达语义不同，用不同手段补「可靠性」：
  /// * **APRS-IS**：点对点 TCP 转发，缺包不是常态 → no-ack 广播即可
  ///   （每个成员都回 ack 反而制造噪声，这也是 [sendGroupMessage] 的取舍）。
  /// * **射频**：共享信道、突发丢失、半双工冲突 → 单发不保险。群呼号不是真实
  ///   台站、无人应答，所以**收件人的标准自动 ack**（见 `_autoAckEnabled`）
  ///   才是「有人收到」的唯一凭据：射频下改用带 ack 的格式发送，发方据回执
  ///   判断送达；无人回执时用 [retryStrategy] 手动重发。
  ///
  /// 返回是否成功编码发送。
  bool _sendStrategyFrame(String groupCall, String frame) {
    if (frame.isEmpty || groupCall.isEmpty) return false;
    final gc = groupCall.toUpperCase();
    if (frame.length > StrategyProto.maxFrameLen) {
      _log(LogLevel.warn, '策略地图', '单帧超长（${frame.length}），已中止');
      return false;
    }
    final id = AprsFmt.randId();
    // 射频：带 ack 发（队友的自动 ack 是唯一的送达凭据）；
    // APRS-IS：no-ack（`{id_`）广播，避免群呼号被每个成员回 ack 造成噪声。
    final raw = usingRfMsg
        ? AprsFmt.message(myFullCall, gc, frame, id, path: txPathMsg)
        : AprsFmt.messageNoAck(myFullCall, gc, frame, id, path: txPathMsg);
    _trySend(raw);
    // 只有射频才记「待确认」：APRS-IS 用的是 no-ack，本来就不会有回执，
    // 记进去只会让 UI 永远显示「未确认」。射频下队友的标准自动 ack 会带
    // 这个 id 回来（见收到分支）。
    if (usingRfMsg) {
      _strategyAckWait[id] = (DateTime.now(), frame, gc);
      _pruneStrategyAckWait();
    }
    _log(LogLevel.info, '策略地图',
        '发送到 $groupCall（${usingRfMsg ? '射频' : '网络'}）：$frame');
    _pushPacket(
      Packet(raw, myFullCall, 'APRS', 'message', DateTime.now(),
          source: dataSourceMsg, info: '策略地图 → $groupCall：$frame'),
    );
    return true;
  }

  void _pruneStrategyAckWait() {
    final cut = DateTime.now().subtract(_ackWindow);
    _strategyAckWait.removeWhere((_, v) => v.$1.isBefore(cut));
  }

  /// 新增/更新一个策略元素：本地即刻落图，再广播出去。返回是否成功编码发送。
  ///
  /// [id] 为空表示新建；非空表示编辑既有元素（owner 仍是原作者，[updatedAt] 刷新）。
  bool putStrategy(
    String groupCall,
    StrategyKind kind, {
    required double lat,
    required double lng,
    String id = '',
    int radiusM = 0,
    List<(double, double)> path = const [],
    String label = '',
    int colorIndex = -1,
  }) {
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return false;
    final eid = id.isEmpty ? _nextStrategyId(gc) : id;
    // 编辑时若调用方没给颜色（-1），保留原元素的颜色，避免「改个名字就掉色」
    final prev = strategyItems['$gc|$eid'];
    final item = StrategyItem(
      id: eid,
      kind: kind,
      owner: _baseCall(myCall),
      groupCall: gc,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      lat: lat,
      lng: lng,
      radiusM: radiusM,
      path: path,
      label: label,
      colorIndex: colorIndex >= 0 ? colorIndex : (prev?.colorIndex ?? -1),
    );
    strategyItems[item.key] = item;
    unawaited(_saveStrategyNow());
    final frames = StrategyProto.encode(item);
    if (frames.isEmpty) {
      _log(LogLevel.warn, '策略地图', '元素过长，未发送（$eid）');
      _notify();
      return false;
    }
    var ok = true;
    for (final f in frames) {
      ok = _sendStrategyFrame(gc, f) && ok;
    }
    // 新建/改动都留群聊提示（用户要求：划线/改动也要提示），区别只在动词。
    // 打开编辑框又原样确认（内容没变）不刷提示，避免无意义的“更新了”。
    final g = _groupByCall(gc);
    if (g != null && (id.isEmpty || !_sameStrategyContent(prev, item))) {
      _strategyNotice(g.id, _baseCall(myCall), kind,
          action: id.isEmpty ? 'add' : 'update');
    }
    _notify();
    return ok;
  }

  /// 删除一个策略元素并广播 `D`。同时在群聊留提示（本地删除 + 队友删除都提示）。
  void deleteStrategy(String groupCall, String id) {
    final gc = groupCall.toUpperCase();
    final key = '$gc|$id';
    final it = strategyItems[key];
    if (it == null) return;
    strategyItems.remove(key);
    unawaited(_saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} D $id');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(g.id, _baseCall(myCall), it.kind, action: 'delete');
    }
    _notify();
  }

  /// 请求群里每位成员重播自己的元素（`S`），用于新入群时补齐已有图层。
  void requestStrategySnapshot(String groupCall) {
    _sendStrategyFrame(
      groupCall.toUpperCase(),
      '\$M${StrategyProto.version} S',
    );
  }

  /// 清空本群全部策略元素并广播 `X`。同时在群聊留一条提示。
  void clearStrategy(String groupCall) {
    final gc = groupCall.toUpperCase();
    strategyItems.removeWhere((k, v) => v.groupCall == gc);
    _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
    unawaited(_saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} X');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(g.id, _baseCall(myCall), null, action: 'clear');
    }
    _notify();
  }

  /// 重发本群尚未被队友确认的帧（射频丢包时用）或全部帧（[all] 为真）。
  ///
  /// 射频下丢包是**静默**的：没人回 ack 时，发方无从分辨「大家都收到了只是
  /// 没回」还是「这一帧压根没人收到」。所以这里不自动重传（自动重传会在
  /// 弱覆盖下形成风暴），而是给用户一个明确的手动动作。
  /// 重发沿用原帧与元素 ID，接收端按 ID 幂等覆盖，不会重复落图。
  /// 返回重发的帧数。
  int retryStrategy(String groupCall, {bool all = false}) {
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return 0;
    final frames = <String>[];
    if (all) {
      for (final it in strategyOf(gc)) {
        frames.addAll(StrategyProto.encode(it));
      }
      frames.add('\$M${StrategyProto.version} S');
    } else {
      for (final v in _strategyAckWait.values) {
        if (v.$3 == gc) frames.add(v.$2);
      }
    }
    var n = 0;
    for (final f in frames) {
      if (_sendStrategyFrame(gc, f)) n++;
    }
    _log(LogLevel.info, '策略地图', '重发 $n 帧到 $gc');
    _notify();
    return n;
  }

  /// 收到本人元素的快照请求 → 重播自己在该群的元素（让新成员看到图层）。
  void _replySnapshot(String groupCall) {
    final gc = groupCall.toUpperCase();
    for (final it in strategyOf(gc)) {
      if (it.owner != _baseCall(myCall)) continue;
      for (final f in StrategyProto.encode(it)) {
        _sendStrategyFrame(gc, f);
      }
    }
  }

  /// 处理一条收到的策略帧（[frame] 已由 [StrategyProto.parse] 解析）。
  ///
  /// 信任模型：只接受**本机已知群**的帧（由 [_parseIncomingMessage] 给出 groupId）；
  /// 对他人元素只在“后写胜”时覆盖，且不允许把 owner 改成别人。
  void _ingestStrategy(String src, String groupId, StrategyFrame frame) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final gc = g.groupCall.toUpperCase();
    final key = '$gc|${frame.id}';
    final now = DateTime.now().millisecondsSinceEpoch;

    switch (frame.op) {
      case 'X':
        if (strategyItems.values.any((v) => v.groupCall == gc)) {
          strategyItems.removeWhere((k, v) => v.groupCall == gc);
          _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
          _log(LogLevel.info, '策略地图', '$gc 图层被 ${src.toUpperCase()} 清空');
          unawaited(_saveStrategyNow());
          // 群聊留提示：否则队友只会看到图层「凭空消失」
          _strategyNotice(g.id, _baseCall(src), null, action: 'clear');
        }
        _notify();
        return;
      case 'S':
        // 有人（可能是新成员）要快照 → 我重播自己的元素
        _replySnapshot(gc);
        _log(LogLevel.info, '策略地图', '${src.toUpperCase()} 请求快照，已重播本群元素');
        return;
      case 'D':
        final removed = strategyItems.remove(key);
        if (removed != null) {
          _lineParts.remove(key);
          unawaited(_saveStrategyNow());
          // 群聊留提示：谁删了什么（否则只是图层里少一个元素，看不出原因）
          _strategyNotice(g.id, _baseCall(src), removed.kind,
              action: 'delete');
          _notify();
        }
        return;
      case 'P':
      case 'R':
      case 'C':
        final kind = frame.kind!;
        final radius = kind == StrategyKind.circle ? frame.radiusM : 0;
        _upsertStrategy(
          StrategyItem(
            id: frame.id,
            kind: kind,
            owner: _baseCall(src),
            groupCall: gc,
            updatedAt: now,
            lat: frame.lat,
            lng: frame.lng,
            radiusM: radius,
            label: frame.label,
            colorIndex: frame.colorIndex,
          ),
          notifyChat: true,
        );
        return;
      case 'L':
        _ingestLine(src, gc, frame, now);
        return;
    }
  }

  /// 划线分片聚合：收齐 [StrategyFrame.partTotal] 片后才拼成一条线落图。
  void _ingestLine(String src, String gc, StrategyFrame frame, int now) {
    final key = '$gc|${frame.id}';
    if (frame.partTotal <= 1) {
      _upsertStrategy(StrategyItem(
        id: frame.id,
        kind: StrategyKind.line,
        owner: _baseCall(src),
        groupCall: gc,
        updatedAt: now,
        lat: frame.path.first.$1,
        lng: frame.path.first.$2,
        path: frame.path,
        label: frame.label,
        colorIndex: frame.colorIndex,
      ), notifyChat: true);
      return;
    }
    final parts = _lineParts.putIfAbsent(key, () => {});
    parts[frame.partIndex] = frame.path;
    // 颜色每片都带且应一致；用先到的那片记录（缺色 -1 不覆盖已记的颜色）
    if (frame.colorIndex >= 0) _linePartsColor[key] = frame.colorIndex;
    if (parts.length < frame.partTotal) return; // 还没收齐
    final merged = <(double, double)>[];
    for (var i = 1; i <= frame.partTotal; i++) {
      final seg = parts[i];
      if (seg == null) return; // 缺片，继续等
      merged.addAll(seg);
    }
    _lineParts.remove(key);
    final ci = _linePartsColor.remove(key) ?? -1;
    _upsertStrategy(StrategyItem(
      id: frame.id,
      kind: StrategyKind.line,
      owner: _baseCall(src),
      groupCall: gc,
      updatedAt: now,
      lat: merged.first.$1,
      lng: merged.first.$2,
      path: merged,
      colorIndex: ci,
    ), notifyChat: true);
  }

  void _upsertStrategy(StrategyItem it, {bool notifyChat = false}) {
    final prev = strategyItems[it.key];
    final isNew = prev == null;
    strategyItems[it.key] = it;
    if (strategyItems.length > 500) {
      // 防膨胀：丢掉最早更新的元素（避免无限增长）
      final oldest = strategyItems.values
          .reduce((a, b) => a.updatedAt <= b.updatedAt ? a : b);
      strategyItems.remove(oldest.key);
    }
    unawaited(_saveStrategyNow());
    if (notifyChat && (isNew || !_sameStrategyContent(prev, it))) {
      final g = _groupByCall(it.groupCall);
      if (g != null) {
        _strategyNotice(g.id, it.owner, it.kind,
            action: isNew ? 'add' : 'update');
      }
    }
    _notify();
  }

  /// 两个策略元素的**可见内容**是否一致（用于判断收到的是否为真的「改动」）。
  /// 不比 owner / updatedAt：同一 ID 的重播只有这些字段会漂。
  bool _sameStrategyContent(StrategyItem? a, StrategyItem b) {
    if (a == null) return false;
    if (a.kind != b.kind ||
        a.lat != b.lat ||
        a.lng != b.lng ||
        a.radiusM != b.radiusM ||
        a.label != b.label ||
        a.colorIndex != b.colorIndex ||
        a.path.length != b.path.length) {
      return false;
    }
    for (var i = 0; i < a.path.length; i++) {
      if (a.path[i].$1 != b.path[i].$1 || a.path[i].$2 != b.path[i].$2) {
        return false;
      }
    }
    return true;
  }

  /// 策略元素落盘（可 await，供备份导出前强制刷新）
  Future<void> _saveStrategyNow() async {
    try {
      final p = await SharedPreferences.getInstance();
      final json = jsonEncode(
        strategyItems.values.map((e) => e.toJson()).toList(),
      );
      p.setString('strategyItems', json);
    } catch (_) {}
  }

  /// 立即持久化群聊并通知刷新（群管理面板操作后调用）
  void saveGroupNow() {
    _saveChatGroups();
    _notify();
  }

  /// 校验一条手写 TNC2 报文能否发送；返回 null 表示格式可以。
  ///
  /// 判据与 `Ax25.encodeTnc2` 一致，但**在发送前**给出可本地化的错误码 ——
  /// 手写报文最常见的问题就是漏了 `>` 或 `:`，而这两种情况在旧实现里是
  /// 静默失败（界面照旧显示「已发送」）。
  String? validateTnc2(String raw) {
    final line = raw.trim();
    if (line.isEmpty) return 'bad-format';
    final gt = line.indexOf('>');
    if (gt <= 0) return 'bad-format';
    final rest = line.substring(gt + 1);
    final colon = rest.indexOf(':');
    if (colon < 0) return 'bad-format';
    if (rest.substring(0, colon).trim().isEmpty) return 'bad-format';
    return null;
  }

  /// 手动注入并发送一条原始报文（数据包控制台用）。
  ///
  /// 返回 null 表示已交给链路，否则是错误码（界面用 `linkErrorText` 本地化）。
  ///
  /// 与信标/消息/测试帧保持一致：**先校验 → 再计数 → 如实返回错误**。
  /// 旧实现不管发没发出去都自增发包计数、也没有任何返回 —— 射频（TNC/音频）
  /// 下格式写错或链路没连上时，界面显示如常，用户只能干等（实为静默失败）。
  String? sendPacket(String raw) {
    final line = raw.trim();
    final bad = validateTnc2(line);
    if (bad != null) {
      _log(LogLevel.warn, '发送',
          '手动注入被拒绝（格式应为 SRC>DEST,PATH:info）：${_trunc(line)}');
      return bad;
    }
    // 射频上不能带 TCPIP*/TCPXX*（那是 APRS-IS 的路径）：Ax25 会剔掉它们，
    // 但用户手写时多半是复制了 IS 上的报文，值得提醒一句
    if (usingRf && line.toUpperCase().contains('TCPIP')) {
      _log(LogLevel.warn, '发送', '报文含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）');
    }
    if (!connected) {
      _log(LogLevel.warn, '发送',
          '未连接（${_sourceName(dataSource)}），未发送：${_trunc(line)}');
      return 'not-connected';
    }
    if (usingK10) return _sendVia(srcK10, line);
    // 手动注入是我们**自己发出**的包：只进列表与发包计数。
    // 不能走 _pushPacket —— 那条路自增收包数、还会计入「世界聆听者」成就
    // （把「我发的」当成「我收到的」）。
    final src = line.substring(0, line.indexOf('>')).trim();
    packets.insert(
      0,
      Packet(line, src.isEmpty ? myCall : src, 'APRS', 'unknown',
          DateTime.now(), info: line),
    );
    if (packets.length > maxPackets) packets.removeLast();
    final err = _sendVia(dataSource, line);
    if (err == null) {
      packetsTx++;
      _lastTx = DateTime.now();
      _log(LogLevel.info, '发送', '手动注入已发出：${_trunc(line)}');
    } else {
      _log(LogLevel.warn, '发送', '手动注入发送失败（$err）：${_trunc(line)}');
    }
    _notify();
    return err;
  }

  // ─── 开发者工具 ───

  /// 注入一条原始 APRS 数据包（用于解析测试 / 手动模拟接收）
  /// 返回解析结果描述，供界面提示
  String injectRawPacket(String raw) {
    if (raw.trim().isEmpty) return '输入为空';
    try {
      // 与射频/网络来包共用同一套拆头 + 解第三方包：注入工具的结果必须与
      // 真实报文一致，否则「注入能解析、真机不解析」这种偏差查不出来。
      final hdr = _unwrapThirdParty(_splitTnc2Header(raw));
      if (hdr.src.isEmpty) {
        _pushPacket(
          Packet(
            raw.trim(),
            '?',
            'APRS',
            'unknown',
            DateTime.now(),
            source: 'local',
            info: raw.trim(),
          ),
        );
        _notify();
        return '格式异常：缺少 > 或 :';
      }
      final src = hdr.src;
      final body = hdr.body;
      final toCall = hdr.toCall;
      if (body.startsWith('!') ||
          body.startsWith('=') ||
          body.startsWith('/') ||
          body.startsWith('@') ||
          body.startsWith("'") ||
          body.startsWith('`')) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          _upsertStation(src, p, raw: raw, toCall: toCall);
          _pushPacket(
            Packet(
              raw.trim(),
              src,
              'APRS',
              'position',
              DateTime.now(),
              info:
                  '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
                  ' · ${maidenhead(p.lat, p.lng)}',
            ),
          );
          _notify();
          return '已解析台站 $src：'
              '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}'
              ' 网格 ${maidenhead(p.lat, p.lng)}';
        }
      }
      // 类型判定与接收路径共用同一个出口（见 _packetType）
      final type = _packetType(body);
      var info = body;
      // 消息：与接收路径一样进会话列表 —— 本工具就是「手动模拟接收」，
      // 不这么做的话「注入一条消息」在消息页什么都看不到（测试当场抓到）。
      if (body.startsWith(':')) {
        final parsed = _parseIncomingMessage(src, body);
        if (parsed != null) info = parsed.$1;
      }
      // 第三方包：标记文案与接收路径**逐字一致**，否则同一个包在数据包页
      // 会显示成两种样子（转发路径那段只有接收路径有：注入没有「路径」概念）
      if (hdr.relay.isNotEmpty) info = '$info  ·  [转递 ${hdr.relay}]';
      _pushPacket(
        Packet(raw.trim(), src, 'APRS', type, DateTime.now(),
            source: 'local', info: info),
      );
      _notify();
      return '已加入数据包（$src · $type）';
    } catch (e) {
      return '解析异常：$e';
    }
  }

  /// 清除收到的数据包（保留台站）
  void clearPackets() {
    packets.clear();
    packetsRx = 0;
    acnRx = 0;
    _notify();
  }

  /// 只清除**台站列表**（收到的台站及其各自的轨迹）。
  ///
  /// 与 [clearAllData] 的区别：这里**不动**消息 / 群聊 / 日志 / 数据包，
  /// 也**不动**「我的轨迹」与信标点 —— 那些是「我的位置」，不属于台站列表。
  void clearStations() {
    stations.clear();
    _bumpStationsVersion();
    _saveStations();
    _notify();
  }

  /// 清除所有本地数据
  void clearAllData() {
    stations.clear();
    myTrack.clear();
    // 信标标记与轨迹同属「我的位置」这一组：清了轨迹却留着标记，
    // 地图上会剩下一串没有轨迹穿过的孤点。
    beaconMarks.clear();
    _resetSelfFix();
    _bumpStationsVersion();
    messages.clear();
    chatGroups.clear();
    logs.clear();
    packets.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    packetsTx = 0;
    packetsRx = 0;
    acnRx = 0;
    unreadMessages = 0;
    _saveStations();
    _saveMessages();
    _saveChatGroups();
    clearLogs();
    _notify();
  }

  // ─── 演示模拟（未连接时让地图活起来） ───
  void _simTick() {
    final moving = stations.where((s) => s.status == St.moving).toList();
    if (moving.isNotEmpty) {
      final s = moving[math.Random().nextInt(moving.length)];
      s.lat += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lng += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lastHeard = DateTime.now();
      s.track = [...s.track, TrackPt(s.lat, s.lng, DateTime.now())];
      if (s.track.length > maxTrackPts) {
        s.track = s.track.sublist(s.track.length - maxTrackPts);
      }
    }
    _bumpStationsVersion();
    _notify();
  }

  // ─── 地图焦点（台站列表 → 地图定位） ───
  Station? mapFocus;
  int mapFocusSeq = 0;

  void focusOnMap(Station s) {
    mapFocus = s;
    mapFocusSeq++;
    _notify();
  }

  /// 「打开策略地图」请求：从群聊消息点进来时，外壳据此**切到地图页签**，
  /// 地图页再据此打开对应群的策略地图。
  ///
  /// 为什么要走序号 + 状态、而不是直接 `Navigator.push`：
  /// 请求来自消息页（可能是窄屏左侧面板里的页面），而策略地图是**全屏页**；
  /// 由外壳统一切页签、由地图页（永远挂在 IndexedStack 里）来 push，
  /// 才不会在面板被裁切的上下文里推一个半截页面 —— 与 [focusOnMap] 同一套
  /// 「页面 → 外壳 → 地图」的请求机制。
  int strategyJumpSeq = 0;

  /// 本次请求要打开的群呼号（空=让策略地图用默认群/弹群选择）。
  String strategyJumpGroupCall = '';

  /// 发起「打开策略地图」请求。[groupCall] 为空时按当前群/第一个群打开。
  void openStrategyMap([String groupCall = '']) {
    strategyJumpGroupCall = groupCall.toUpperCase();
    strategyJumpSeq++;
    _notify();
  }

  /// 「把外壳的内容面板展开到最高档」的请求序号（见 [requestSheetExpand]）。
  int sheetExpandSeq = 0;

  /// 请求外壳把内容面板展开到最高档。
  ///
  /// 为什么需要它：2.0 的面板**按最高档高度布局、只裁出可视区**（治「拖动卡」
  /// 的设计，见 shell2），于是半屏档下页面只显示上半部分。而聊天页的输入框
  /// 在页面的最底部 —— 正好落在裁切线之下，**半屏时根本看不见它**，
  /// 用户必须先手动把面板拉到最高才能打字。
  ///
  /// 为什么走状态而不是回调：发起方是**面板里的页面**（消息页），执行方是
  /// **外壳**（它管面板高度），中间隔着两层 widget。逐个把回调透传下去要改
  /// 四层构造函数；而 `focusOnMap` / `pickSeq` 已经是「页面 → 外壳」的同一类
  /// 请求，这里沿用它 —— 一致性比「省一个字段」重要。
  void requestSheetExpand() {
    sheetExpandSeq++;
    _notify();
  }

  /// 「切到某个页签」的请求序号与目标页签（见 [requestTab]）。
  ///
  /// 复用 [requestSheetExpand] 的「页面 → 外壳」请求模式：目标页签编号两套外壳
  /// 一致（0 地图 / 1 台站 / 2 消息 / 3 数据 / 4 设置）。智能体把结果展示给用户时，
  /// 需要先把界面切到对应页签，否则用户会觉得「它只说不动」。
  int tabJumpSeq = 0;
  int tabJumpIndex = 0;

  /// 请求外壳切到页签 [index]（越界会被两套壳各自 clamp）。
  void requestTab(int index) {
    tabJumpIndex = index;
    tabJumpSeq++;
    _notify();
  }

  // ─── 地图选点定位 ───
  bool pickMode = false;
  int pickSeq = 0;

  /// 进入地图选点模式（设置 → 在地图选点）
  void startPick() {
    pickMode = true;
    pickSeq++;
    _notify();
  }

  /// 结束选点
  void finishPick() {
    pickMode = false;
    _notify();
  }

  String get myPosStr => myHasFix
      ? '${myLat!.toStringAsFixed(4)}, ${myLng!.toStringAsFixed(4)}'
      : '--';

  String get myGrid => myHasFix ? maidenhead(myLat!, myLng!) : '--';

  /// 按当前 [locale] 取本地化实例。
  /// 状态层没有 BuildContext（ChangeNotifier），故这里直接按语言构造；
  /// 供通知栏等无法拿到 context 的场合使用。
  ///
  /// ⚠️ 本应用存储的语言码是**下划线**形式：'' / 'zh' / 'zh_TW' / 'en'
  /// （见 OOBE 与设置页的 options；app.dart 的 `_localeOf` 也是按 '_' 切分）。
  /// 不是 BCP-47 的 'zh-TW'——此处两种都认，避免繁體用户回落成简体。
  AppLocalizations get l10n {
    switch (locale) {
      case 'en':
        return AppLocalizationsEn();
      case 'es':
        return AppLocalizationsEs();
      case 'ja':
        return AppLocalizationsJa();
      case 'id':
        return AppLocalizationsId();
      case 'zh_TW':
      case 'zh-TW':
        return AppLocalizationsZhTw();
      default:
        return AppLocalizationsZh();
    }
  }

  /// 距下次自动上报剩余秒数（仅在 [BeaconPhase.counting] 时有意义）
  int get beaconSecondsLeft {
    final remain =
        beaconIntervalNow - DateTime.now().difference(_lastBeacon).inSeconds;
    return remain > 0 ? remain : 0;
  }

  BeaconPhase get beaconPhase {
    if (!beaconEnabled) return BeaconPhase.off;
    if (!connected) return BeaconPhase.disconnected;
    // 射频来源没开「射频信标」时**绝不能显示倒计时**：tick 里的 canAutoBeacon
    // 会直接跳过发射，倒计时却照走 —— 用户看到的正是「倒计时结束什么也没发生」。
    // 这一类 bug 的根因是把「是否会发射」判断散落在两处，所以此处必须与
    // canAutoBeacon 用同一个条件（rfBeaconEnabled）。
    if (!rfBeaconEnabled) return BeaconPhase.rfDisabled;
    // 连上之后用户还没点「开始上报」：即使有坐标也**先不自动发**（见 user 要求，
    // 与 canAutoBeacon 条件 ④ 同源）。这一档要盖过下面的来源/粗定位说明 ——
    // 因为此刻用户首先要做的动作是「确认开始」，其它细节都是确认之后的事。
    if (!beaconArmed) return BeaconPhase.needConfirm;
    // **顺序有讲究**：外接 GPS 模块优先于佳明，佳明优先于粗定位 —— 位置来自
    // 模组时，佳明那条与粗定位那条都已经不生效（见 _onFix 的接管顺序
    // sim > 外接模块 > 佳明 > 手机），显示「佳明上报」/「网络定位中」都会是错的。
    if (nmeaGpsSupplying) return BeaconPhase.spp;
    if (garmin.on && garmin.fresh) return BeaconPhase.garmin;
    // 粗定位（网络/基站）**不自动上报**（见 [canAutoBeacon]），所以也不能显示一个
    // 照走的倒计时 —— 那正是「倒计时结束什么也没发生」的老症状。
    //
    // 开了强制开关时它**确实会发射**，所以这里必须给出倒计时；但绝不能退回到
    // 普通的 counting —— 那会让界面显示成一个正常的绿色倒计时，用户就再也看不出
    // 「现在发出去的是网络定位」。单独一档，由 UI 用颜色与文案说清。
    if (myFixCoarse && locationMode != 'network') {
      return beaconForceCoarse
          ? BeaconPhase.coarseForced
          : BeaconPhase.coarseFix;
    }
    // 本轮还没重新拿到定位（当前只是上次保存的位置 / 系统交回的旧点）→
    // 不能倒计时，如实报「等待定位」。否则倒计时走着，到点却因上报闸
    // （myPositionReportable）拦住什么都不发 —— 又是「倒计时结束不发射」。
    if (!myPositionReportable) return BeaconPhase.waitingFix;
    return beaconSecondsLeft > 0 ? BeaconPhase.counting : BeaconPhase.imminent;
  }

  /// 信标倒计时文案（已本地化）。保留此 getter 供通知栏/设置页等直接使用。
  String get nextBeaconIn {
    final l = l10n;
    switch (beaconPhase) {
      case BeaconPhase.off:
        return l.beaconDisabled;
      case BeaconPhase.disconnected:
        return l.beaconNotConnected;
      case BeaconPhase.rfDisabled:
        return l.beaconRfBeaconOff;
      case BeaconPhase.needConfirm:
        return l.beaconNeedConfirm;
      case BeaconPhase.coarseFix:
        return l.beaconCoarseFix;
      case BeaconPhase.coarseForced:
        // 与 counting 一样给**真实倒计时**（它确实会发射）。「这是网络定位」
        // 由引用它的界面用颜色 / 附加文案说明，不塞进倒计时字符串 ——
        // 这个 getter 有三个界面与通知栏在读，塞进去会让同一句话各处长不一样。
        return '${beaconSecondsLeft}s';
      case BeaconPhase.garmin:
        return l.beaconGarminSource;
      case BeaconPhase.spp:
        return l.beaconSppSource;
      case BeaconPhase.waitingFix:
        return l.beaconWaitingFix;
      case BeaconPhase.imminent:
        return l.beaconSoon;
      case BeaconPhase.counting:
        return '${beaconSecondsLeft}s';
    }
  }

  /// 更新状态栏通知（前台服务常驻通知）
  void _updateNotification() {
    final l = l10n;
    final parts = <String>[];
    // 心率异常告警也要进**系统通知**（issue #21-8 的「系统通知弹出警告」）：
    // 弹窗在用户没看屏幕时是看不见的，而通知栏会一直挂着。
    final hr = hrAlarm;
    if (hr != null) parts.add('⚠ ${l.hrAlarmNotif('$hr')}');
    // 碰撞/摔倒（issue #26）：与心率告警同理 —— 用户没看屏幕时只有通知栏能说话。
    if (crashAlarm != null) parts.add('⚠ ${l.crashNotif}');
    // 更新包下载进度（issue #22-5）：放在最前 —— 它是「正在发生的事」，
    // 也是用户切到后台后唯一能确认「还在跑」的地方。
    if (notifExtra.isNotEmpty) parts.add(notifExtra);
    if (connected) {
      // TNC 模式：明确标出「射频」，否则用户会以为走的是网络，
      // 从而忽略「发射要在自己呼号/执照下操作」这件事。
      final radioName = audio.config.icomLan.model.id;
      parts.add(usingTnc
          ? l.notifTncConnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 已连接' : l.notifAudioConnected)
              : l.notifConnected));
    } else if (connecting) {
      parts.add(l.notifConnecting);
    } else if (readOnlyMode) {
      // 只读模式：没有发射链路，但报文在收。
      // 这里必须说「只读接收」而不是「未连接」—— 台站已经在图上，
      // 通知栏却写「未连接」会让人以为链路坏了。
      parts.add(l.pkwdwplReadOnly);
    } else {
      final radioName = audio.config.icomLan.model.id;
      parts.add(usingTnc
          ? l.notifTncDisconnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 未连接' : l.notifAudioDisconnected)
              : l.notifDisconnected));
    }
    if (myHasFix) {
      parts.add('GPS·$myGrid');
    }
    // 各条链路的收/发计数**分别追加**（而不是 if/else 二选一）：
    // 多选下可能同时开着 APRS-IS 与 PKWDWPL，二选一会漏报一条。
    if (usingTnc) {
      parts.add('RF·${tnc.rxFrames}/${tnc.txFrames}');
    } else if (usingAudio) {
      final radioName = audio.config.icomLan.model.id;
      parts.add('${isIcomLanTx ? radioName : "AFSK"}·${audio.rxFrames}/${audio.txFrames}');
    }
    if (aprsIsOn) {
      parts.add(l.notifOnline('$online'));
      parts.add(l.notifRx('$packetsRx'));
    }
    if (pkwdwplOn) {
      parts.add('PKWDWPL·${pkwdwpl.rxFrames}');
    }
    // 信标倒计时仅在真会发射时显示：TNC 模式下未开启射频信标时显示倒计时
    // 会让用户误以为正在发射；只读模式下同理（压根没有发射链路）。
    if (beaconEnabled &&
        !readOnlyMode &&
        rfBeaconEnabled) {
      parts.add(l.notifBeacon(nextBeaconIn));
    }
    // 实时更新的胶囊里只放一行超短文本（建议 ≤7 字符），内容可选。
    // 倒计时不能靠这行文本 —— 换一次要重发一次通知，而我们重发的时机
    // 跟不上一秒一跳，胶囊会停在旧值上。所以倒计时交给系统的 chronometer
    // （[countdown]），其余选项才用这行文本。
    var short = '';
    var countdown = 0;
    final counting = beaconPhase == BeaconPhase.counting ||
        beaconPhase == BeaconPhase.coarseForced;
    switch (notifLiveText) {
      case 'counts':
        short = usingTnc
            ? '${tnc.rxFrames}/${tnc.txFrames}'
            : (usingAudio
                ? '${audio.rxFrames}/${audio.txFrames}'
                : (aprsIsOn ? '$packetsRx/$packetsTx' : ''));
        break;
      case 'msgs':
        // 未读才是「有事发生」的那个数：已读的条数一直在涨，看它没意义。
        short = '✉$unreadMessages';
        break;
      case 'near':
        // 没定位就没有「附近」：写 0 会被读成「周围一个人都没有」，而真的没有
        // 定位时胶囊应当说「--」，不是空着退回标题（空短文本 = 系统显示 App 名，
        // 看起来像没在刷新）。
        short = (myHasFix && myLat != null && myLng != null)
            ? l.notifLiveNearShort(
                '${nearbyStationCount(filterRadius.toDouble())}')
            : l.notifLiveNearShort('--');
        break;
      case 'speed':
        final sp = mySpeed;
        short = sp == null ? '--km/h' : '${sp.round()}km/h';
        break;
      case 'alt':
        final al = myAlt;
        short = al == null ? '--m' : '${al.round()}m';
        break;
      case 'hr':
        final bp = myHr;
        final hat = myHrAt;
        final hrFresh = bp != null &&
            bp > 0 &&
            hat != null &&
            DateTime.now().difference(hat).inMinutes < 5;
        short = hrFresh ? '❤$bp' : '❤--';
        break;
      case 'batt':
        short = _battery >= 0 ? '$_battery%' : '--';
        break;
      case 'trip':
        short = '${tripMileageKm.toStringAsFixed(1)}km';
        break;
      case 'grid':
        short = myHasFix ? myGrid : '--';
        break;
      case 'course':
        final c = myCourse;
        short = c == null ? '--°' : '${c.round()}°';
        break;
      case 'beacon':
        if (counting) {
          // 只把「离下次上报还有多久」交给系统的 chronometer（countdown），
          // 不塞一个会立刻不准的文字：那行字只在通知重建时才换，
          // 中间十几秒里它一直是旧值，看起来像死掉了。
          countdown = beaconSecondsLeft;
          // 计时器只在部分 ROM 的胶囊里画得出来。这台 HyperOS 的胶囊只认
          // 短文本，短文本空着就退回标题（用户实测：倒计时位置显示 APRSlocus）。
          // 两者都给：画得出计时器就看计时器，画不出就看这行秒数。
          short = '${beaconSecondsLeft}s';
        } else if (beaconPhase == BeaconPhase.imminent) {
          short = l.beaconSoon;
        }
        break;
      default:
        break;
    }
    loc.updateNotification(parts.join(' · '),
        live: notifLiveUpdates, short: short, countdown: countdown);
    // iOS：灵动岛与锁屏上的那条实时活动读同一份文案（Android 用的是
    // 上面那条常驻通知的提升）。关掉实时更新就把活动收掉。
    if (notifLiveUpdates) {
      unawaited(LiveActivity.update(
        call: myFullCall,
        line: parts.join(' · '),
        short: short,
        endsAt: counting
            ? DateTime.now().add(Duration(seconds: beaconSecondsLeft))
            : null,
      ));
    } else {
      unawaited(LiveActivity.end());
    }
  }
}

enum PositionSourceNow { sim, spp, garmin, phone, none }

/// **哪个输入框的历史**（见 [AppState.rememberInput]）。
///
/// 抽成枚举的理由与 [PositionSourceNow] 一样：用裸字符串当键，早晚会在两个
/// 调用点之间写歪一个字母，而错的那一处只表现为「历史没记住」。
enum InputHistory {
  /// 数据包页的搜索框
  packetSearch,

  /// 连接设置里的服务器地址
  server,
}

enum StepsStatus {
  /// 这台设备没有计步传感器
  unsupported,

  /// 有传感器，但没给 ACTIVITY_RECOGNITION 权限（Android 10+）→ 给授权按钮
  needPermission,

  /// 有权限，但还没收到硬件事件 → **不是**「请授权」，而是「等一下就有的」
  waiting,

  /// 有数据
  ok,
}

/// [AppState.toggleAutoReport] 的结果：界面据此提示「开了 / 关了 / 顺带开了射频信标」。
class AutoReportResult {
  /// 切换后自动上报是否开启。
  final bool on;

  /// 本次是否顺带打开了射频信标（只有打开时才可能为 true）。
  final bool rfEnabled;

  const AutoReportResult({required this.on, required this.rfEnabled});
}

/// 自动上报阶段（结构化，供 UI 本地化；见 [AppState.beaconPhase]）
enum BeaconPhase {
  off,
  disconnected,

  /// 射频来源（TNC / 音频）未打开「射频信标」——此时不会自动发射，
  /// UI 必须显示原因并提供一键开启，而不是继续倒计时。
  rfDisabled,
  /// 已连上服务器，但用户还没点「开始上报」（[AppState.beaconArmed] 为假）——
  /// 此时不会自动发射，UI 必须给一个正式的「开始上报」按钮，而不是继续倒计时。
  /// 这是每次连接的一次性确认（见 user 要求：手动确认后才开始上报）；
  /// **计划外**的掉线自愈会保留确认，所以这档不会因为链路抖动反复回来。
  needConfirm,
  /// 当前是**粗定位**（网络/基站/被动）——自动上报已暂停（见 [canAutoBeacon]），
  /// UI 必须说明原因，而不是继续倒计时。
  coarseFix,
  /// 当前是粗定位，但用户开了**强制接受网络定位自动上报**
  /// （[AppState.beaconForceCoarse]）—— 会照常倒计时并真的发射。
  /// 必须与 [counting] 分开：界面要如实告诉用户「发出去的是网络定位（粗）」，
  /// 否则一个正常的绿色倒计时会让人以为发的是 GPS 位置（两者常差几百米）。
  coarseForced,
  /// 位置来自**佳明 LiveTrack**（手表比手机准，手机 GPS 会让位）。
  /// 这一档不是「不能上报」，而是「要告诉用户**上报的是手表的位置**」——
  /// 否则用户看着倒计时会以为发的是手机定位，而两者可能差几十公里。
  garmin,
  /// 位置来自**外接 GPS 模块**（蓝牙 SPP / 串口上的 NMEA 0183，常架在车顶或
  /// 窗外，比手机与手表都准；见 [AppState.nmeaGpsSupplying]）。
  /// 与 [garmin] 同理：不是「不能上报」，而是「要告诉用户上报的是**模组**的
  /// 位置」—— 否则用户会以为发的是手机定位。
  spp,
  waitingFix,
  counting,
  imminent,
}

/// 连接状态阶段（结构化，供 UI 本地化；见 [AppState.connInfo]）
enum ConnPhase {
  idle,
  connectingServer,
  connectingTnc,
  connectingAudio,

  /// PKWDWPL（Kenwood 航点语句，只收不发）。
  ///
  /// 只保留「连接中 / 已连接」两个阶段：失败与掉线**故意不占用主横幅**
  /// —— 多来源下横幅表达的是「发射链路通不通」，一条只读链路失败
  /// 却把横幅变红，会让人以为整个应用都连不上（而实际上只是收不到台账）。
  /// 它的连通状态在「设备 → 当前链路」那行与自己的卡片上显示。
  connectingPkwdwpl,
  online,
  tncConnected,
  audioConnected,
  pkwdwplConnected,
  unverified,
  retryServer,
  retryTnc,
  retryAudio,
  linkLostServer,
  linkLostTnc,
  linkLostAudio,
  manual,

  /// 位置报文已发送（三档按当前发射来源分）。
  ///
  /// ⚠ **只用于位置报文**。状态报文是另一种帧（DTI `>`、不含坐标），
  /// 它有自己的 `statusSent*` 三档 —— 混用会让主横幅在「只发了状态帧」时
  /// 显示「位置已上报」，而一个位置包都没发。
  positionSent,
  positionSentTnc,
  positionSentAudio,

  /// 状态报文已发送（三档按当前发射来源分；见 [ConnPhase.positionSent]）。
  statusSent,
  statusSentTnc,
  statusSentAudio,

  demoBeacon,
}

/// 链路（TNC / 音频）错误码 → 可读文案。
///
/// 数据层只暴露稳定的**错误码**（`open-write-failed` 等），不是句子 ——
/// 这样错误文本不会散落在各平台实现里，也不会漏掉本地化。
String linkErrorText(AppLocalizations l, String code) {
  final c = code.toLowerCase();
  if (c.contains('no-device')) return l.tncErrNoDevice;
  if (c.contains('no-permission')) return l.audioNeedPermission;
  if (c.contains('tx-disabled')) return l.tncErrNotConnected;
  // 只读链路（PKWDWPL）被要求发射：明确告知原因，而不是报「未连接」
  if (c.contains('read-only')) return l.pkwdwplErrReadOnly;
  if (c.contains('unsupported')) return l.tncErrUnsupported;
  if (c.contains('not-connected')) return l.tncErrNotConnected;
  if (c.contains('open-read')) return l.tncErrOpenRead;
  if (c.contains('open-write')) return l.tncErrOpenWrite;
  if (c.contains('bad-format')) return l.tncErrBadFormat;
  if (c.contains('frame-too-long')) return l.tncErrFrameTooLong;
  if (c.contains('timeout')) return l.tncErrTimeout;
  // 未识别的（如系统原始异常）：保留原文，便于上报排查
  return code;
}

/// 连接状态 + 参数。文案在这里按语言生成，UI 不再需要任何哨兵映射。
class ConnStatus {
  final ConnPhase phase;

  /// 目标主机 / 呼号 / 设备名 / 错误详情
  final String arg;
  final int seconds;

  const ConnStatus(this.phase, {this.arg = '', this.seconds = 0});

  String localized(AppLocalizations l) {
    switch (phase) {
      case ConnPhase.idle:
        return l.connTapToConnect;
      case ConnPhase.connectingServer:
        return l.connConnectingTarget(arg);
      case ConnPhase.connectingTnc:
        return l.connectingToTnc(arg);
      case ConnPhase.connectingAudio:
        return l.connConnectingAudio(arg);
      case ConnPhase.connectingPkwdwpl:
        return l.connConnectingPkwdwpl(arg);
      case ConnPhase.online:
        return l.connOnline(arg);
      case ConnPhase.tncConnected:
        return l.connTncConnected(arg);
      case ConnPhase.audioConnected:
        return l.connAudioConnected(arg);
      case ConnPhase.pkwdwplConnected:
        return l.connPkwdwplConnected(arg);
      case ConnPhase.unverified:
        return l.connPasscodeInvalid;
      case ConnPhase.retryServer:
        return l.connRetry(seconds);
      case ConnPhase.retryAudio:
        // 与 retryTnc 同样：先把内部错误码换成「下一步该做什么」，再拼进句子
        return arg.isEmpty
            ? l.connRetryAudio(seconds)
            : l.connRetryAudioDetail(linkErrorText(l, arg), seconds);
      case ConnPhase.retryTnc:
        // 带错误详情：射频连接失败的常见原因各不相同（权限、设备被占用、
        // 平台不支持…），只写「失败」用户无从排查；但直接把
        // `open-write-failed: ...` 这种内部串抛给用户同样没用，
        // 所以先经 [linkErrorText] 换成「下一步该做什么」。
        return arg.isEmpty
            ? l.connRetryTnc(seconds)
            : l.connRetryTncDetail(linkErrorText(l, arg), seconds);
      case ConnPhase.linkLostServer:
        return l.connAutoReconnect(seconds);
      case ConnPhase.linkLostTnc:
        return l.connTncLinkLost(seconds);
      case ConnPhase.linkLostAudio:
        return l.connAudioLinkLost(seconds);
      case ConnPhase.manual:
        return l.connManuallyDisconnected;
      case ConnPhase.positionSent:
        return l.connPositionSent(arg);
      case ConnPhase.positionSentTnc:
        return l.connTncPositionSent(arg);
      case ConnPhase.positionSentAudio:
        return l.connAudioPositionSent(arg);
      case ConnPhase.statusSent:
        return l.connStatusSent(arg);
      case ConnPhase.statusSentTnc:
        return l.connTncStatusSent(arg);
      case ConnPhase.statusSentAudio:
        return l.connAudioStatusSent(arg);
      case ConnPhase.demoBeacon:
        return l.connDemoBeacon;
    }
  }
}

/// 在后台 isolate 里把保存的台站 JSON 变成 [Station]。
List<Station> _parseSavedStations(String json) {
  final out = <Station>[];
  final list = jsonDecode(json) as List;
  for (final j in list) {
    final m = j as Map<String, dynamic>;
    final apMap = m['aprslocus'];
    final toCall = m['toCall'] as String?;
    out.add(Station(
      call: m['call'] as String,
      symbol: m['symbol'] as String? ?? '/',
      lat: (m['lat'] as num?)?.toDouble() ?? 0,
      lng: (m['lng'] as num?)?.toDouble() ?? 0,
      lastHeard: DateTime.fromMillisecondsSinceEpoch(
        m['lastHeard'] as int? ?? 0,
      ),
      status: St.values[m['status'] as int? ?? 0],
      comment: m['comment'] as String?,
      favorite: m['favorite'] as bool? ?? false,
      manual: m['manual'] as bool? ?? false,
      remote: m['remote'] as bool? ?? false,
      heardVia: m['via'] as String?,
      path: m['path'] as String?,
      toCall: (toCall != null && toCall.isNotEmpty) ? toCall : null,
      aprslocus: apMap is Map
          ? apMap.map((k, v) => MapEntry(k.toString(), v.toString()))
          : null,
    ));
  }
  return out;
}
