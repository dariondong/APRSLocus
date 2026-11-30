import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import 'theme.dart';
import 'material.dart';
import 'models.dart';
import 'state.dart';
import 'l10n/app_localizations.dart';

/// 界面本地化便捷别名
typedef S = AppLocalizations;

/// 系统导航栏（三大金刚键 / 手势条）占的高度。
///
/// 取值是 `max(padding.bottom, viewPadding.bottom)`，但**键盘弹出时只用
/// padding.bottom**：那时 window 被键盘顶起，而 viewPadding 依旧是「键盘不可见
/// 时会有的内边距」（也就是导航栏高度），拿它算会让弹层凭空浮在键盘上方一段。
///
/// 为什么不能只信 `padding.bottom`：有些 ROM 在 edge-to-edge 下只报
/// `viewPadding`，`padding` 给 0 —— 于是自绘的底部按钮正好压在三大金刚键底下
/// （用户报过两次：#12 的页面底按钮、#25 的「速度档」编辑弹层保存按钮）。
///
/// 为什么不是 `SafeArea`：SafeArea 读的是 `padding`，在这些 ROM 上同样是 0。
/// 需要精确控制的场合（底部弹层的内边距）用它更直接。
double sysBottomInset(BuildContext context) {
  final mq = MediaQuery.of(context);
  final pad = mq.padding.bottom;
  if (mq.viewInsets.bottom > 0) return pad;
  final vp = mq.viewPadding.bottom;
  return vp > pad ? vp : pad;
}

String _aprsSymbolKey(String symbol) => switch (symbol) {
  '>' => 'car',
  '!' => 'police',
  '"' => 'person',
  '#' => 'digitalRepeater',
  r'$' => 'telephone',
  '%' => 'dxCluster',
  '&' => 'hfGateway',
  "'" => 'smallAircraft',
  '(' => 'mobileSatellite',
  ')' => 'disabled',
  '*' => 'snowmobile',
  '+' => 'redCross',
  ',' => 'scouts',
  '-' => 'house',
  '.' => 'redX',
  '/' => 'redDot',
  ':' => 'fire',
  ';' => 'campground',
  '<' => 'motorcycle',
  '=' => 'train',
  '?' => 'fileServer',
  '@' => 'hurricane',
  '[' => 'person',
  '\\' => 'dfTriangle',
  ']' => 'postOffice',
  '^' => 'largeAircraft',
  '_' => 'weatherStation',
  '`' => 'satelliteDish',
  'a' => 'ambulance',
  'b' => 'bicycle',
  'c' => 'commandPost',
  'd' => 'fireStation',
  'e' => 'horse',
  'f' => 'fireTruck',
  'g' => 'glider',
  'h' => 'hospital',
  'i' => 'fmoStation',
  'j' => 'jeep',
  'k' => 'truck',
  'l' => 'laptop',
  'm' => 'micERepeater',
  'n' => 'node',
  'o' => 'emergencyOps',
  'p' => 'dog',
  'q' => 'gridSquare',
  'r' => 'repeaterTower',
  's' => 'boat',
  't' => 'truckStop',
  'u' => 'semiTrailer',
  'v' => 'van',
  'w' => 'waterStation',
  'y' => 'yagi',
  'z' => 'shelter',
  'R' => 'rv',
  'W' => 'weatherSymbol',
  'O' => 'balloon',
  'U' => 'bus',
  'S' => 'shuttle',
  'P' => 'policeCar',
  'Y' => 'sailboat',
  'K' => 'school',
  'H' => 'lodging',
  'J' => 'hotel',
  _ => 'other',
};

String localizedAprsSymbolName(BuildContext context, String symbol) =>
    S.of(context).aprsSymbolName(_aprsSymbolKey(symbol));

String localizedSymbolCategory(BuildContext context, String category) {
  final key = switch (category) {
    '车辆 / 交通' => 'vehicles',
    '建筑 / 设施' => 'facilities',
    '气象 / 自然' => 'weatherNature',
    '应急救援' => 'emergencyRescue',
    '飞行 / 水域' => 'airWater',
    '通信 / 其他' => 'communications',
    _ => 'other',
  };
  return S.of(context).symbolCategoryName(key);
}

String localizedStatusLabel(BuildContext context, St status) =>
    switch (status) {
      St.online => S.of(context).online,
      St.moving => S.of(context).moving,
      St.stopped => S.of(context).stationary,
      St.emergency => S.of(context).emergency,
      St.offline => S.of(context).offline,
    };

String localizedLastSeen(BuildContext context, Station station) {
  final d = DateTime.now().difference(station.lastHeard);
  if (d.inSeconds < 60) return S.of(context).secondsAgo(d.inSeconds);
  if (d.inMinutes < 60) return S.of(context).minutesAgo(d.inMinutes);
  if (d.inHours < 24) return S.of(context).hoursAgo(d.inHours);
  if (d.inDays < 7) return S.of(context).daysAgo(d.inDays);
  return '${station.lastHeard.year}-${station.lastHeard.month.toString().padLeft(2, '0')}';
}

String localizedLocationStatus(BuildContext context, String value) {
  final s = S.of(context);
  if (value == '未定位') return s.locationNotFixed;
  if (value == '模拟位置') return s.simulatedLocation;
  if (value == '已保存位置') return s.savedLocation;
  if (value == '模拟位置 · 后台保活') return s.simulatedKeepAlive;
  if (value == '定位失败') return s.locationFailed;
  if (value == '定位已停止') return s.locationStopped;
  if (value == '已定位') return s.locationFixed;
  // 静止防抖判定为静止（见 lib/pos_quality.dart 的 SelfFixFilter）。
  // 这里是**白名单**：新增一个状态串却忘在这里登记，界面就会直接漏出中文
  // —— 这个坑踩过（`模拟位置 · 后台保活`），所以 tool/check_pos_quality.py
  // 会把「所有 locStatus 字面量都已登记」当成断言在 CI 里查。
  if (value == '静止') return s.locationStill;
  // 粗定位：来源是基站/Wi-Fi（或被动定位），误差常在几百米量级。
  // 必须和「已定位」在界面上可区分 —— 否则用户会以为 GPS 明明很准却画歪了。
  if (value == '网络定位（粗）') return s.locationCoarse;
  // 佳明 LiveTrack（见 lib/garmin.dart）：与「GPS / 粗定位」并列的第三种来源。
  // 这里是**白名单**，新增一个状态串不登记就会在非中文界面漏出中文
  // （tool/check_pos_quality.py 会把「所有 locStatus 字面量都已登记」当断言查）。
  if (value == '佳明 LiveTrack') return s.locationGarmin;
  // 外接 GPS 模块（蓝牙 SPP / USB-TTL 上的 NMEA 0183）：与手机 GPS、
  // 佳明并列的第三种来源。同样是白名单，不登记就会在非中文界面漏出中文。
  if (value == '外接 GPS（蓝牙）') return s.locationExtGps;
  if (value == '请授予定位权限…') return s.locationPermission;
  if (value == 'GPS 定位中…') return s.gpsLocating;
  // 外置 GPS（佳明）与手机 GPS 的交接（issue #21-4）：三档都要登记 ——
  // 这一段的判据是**白名单**，不登记就会在非中文界面漏出中文
  // （tool/check_pos_quality.py 会把「所有 locStatus 字面量都已登记」当断言查）。
  if (value == '外置 GPS 供位 · 手机 GPS 已待机') return s.locExtGpsActive;
  if (value == '外置 GPS 已失效 · 改用手机 GPS') return s.locExtGpsLost;
  if (value == '手机 GPS 已接管') return s.locPhoneGpsActive;
  if (value == 'Web 平台暂不支持自动定位，请手动输入坐标') {
    return s.webLocationUnsupported;
  }
  final stream = RegExp(r'^定位流异常:\s*(.*)$').firstMatch(value);
  if (stream != null) return s.locationStreamError(stream.group(1)!);
  final init = RegExp(r'^定位初始化失败:\s*(.*)$').firstMatch(value);
  if (init != null) return s.locationInitError(init.group(1)!);
  return value;
}

// 说明：原 `localizedNextBeaconValue()` 已移除。
// 它属于「状态层返回中文串 → 此处映射回本地化文案」的旧模式；
// 现 AppState.nextBeaconIn 已按 locale 自行本地化（并新增结构化的
// AppState.beaconPhase / beaconSecondsLeft），故此映射不再需要。

/// 连接状态说明。
///
/// `AppState.connInfo` 现在由状态层直接按当前语言生成（见 ConnStatus），
/// 因此这里不再需要「拿中文当哨兵再映射」的老做法 —— 那种写法漏登记
/// 一个新状态就会让界面在所有语言下漏出中文。
/// 保留此函数作为调用点，避免各页面重复判断。
String localizedConnectionInfo(BuildContext context, String value) => value;

String localizedMapTypeLabel(BuildContext context, String name) =>
    switch (name) {
      'gaode' => S.of(context).mapTypeAmap,
      'gaode_sat' => S.of(context).mapTypeAmapSatellite,
      'vector' => S.of(context).mapTypeVector,
      'vector_positron' => S.of(context).mapTypeCartoPositron,
      'carto' => S.of(context).mapTypeCarto,
      'carto_dark' => S.of(context).mapTypeCartoDark,
      'carto_voyager' => S.of(context).mapTypeCartoVoyager,
      'osm' => S.of(context).mapTypeOsm,
      'osm_hot' => S.of(context).mapTypeOsmHot,
      'open_topo' => S.of(context).mapTypeOpenTopo,
      'esri_topo' => S.of(context).mapTypeEsriTopo,
      'esri_relief' => S.of(context).mapTypeEsriRelief,
      'esri_hillshade' => S.of(context).mapTypeEsriHillshade,
      'esri_street' => S.of(context).mapTypeEsriStreet,
      'esri_sat' => S.of(context).mapTypeEsriSat,
      'tianditu' => S.of(context).mapTypeTianditu,
      'tianditu_img' => S.of(context).mapTypeTiandituImg,
      'tianditu_ter' => S.of(context).mapTypeTiandituTer,
      _ => name,
    };

String localizedLogLevelName(BuildContext context, LogLevel level) =>
    switch (level) {
      LogLevel.debug => S.of(context).debugLabel,
      LogLevel.info => S.of(context).information,
      LogLevel.warn => S.of(context).warning,
      LogLevel.error => S.of(context).errorLabel,
    };

String localizedSystemMessage(BuildContext context, String value) {
  var m = RegExp(r'^(.+) 加入了群聊$').firstMatch(value);
  if (m != null) return S.of(context).systemMemberJoined(m.group(1)!);
  m = RegExp(r'^(.+) 离开了群聊$').firstMatch(value);
  if (m != null) return S.of(context).systemMemberLeft(m.group(1)!);
  m = RegExp(r'^(.+) 拒绝了邀请$').firstMatch(value);
  if (m != null) return S.of(context).systemInviteDeclined(m.group(1)!);
  m = RegExp(r'^(.+) 已加入群组$').firstMatch(value);
  if (m != null) return S.of(context).systemMemberJoined(m.group(1)!);
  m = RegExp(r'^(.+) 已退出群组$').firstMatch(value);
  if (m != null) return S.of(context).systemMemberLeft(m.group(1)!);
  return value;
}

/// Soft elevated card
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
    this.onTap,
    this.color,
  });
  @override
  Widget build(BuildContext context) {
    // 用普通 Container 而不是 AnimatedContainer：全应用几十张卡片，
    // 每张都挂一个隐式动画控制器，重建设置页/列表时都要重算一遍 tween。
    // 卡片底色只在切主题时变，那一瞬间的过渡不值得每次重建都付这笔钱。
    return Container(
      padding: padding,
      decoration: cardDeco(bg: color, r: radius),
      child: onTap != null
          ? InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap,
              child: child,
            )
          : child,
    );
  }
}

/// Small stat box with icon
class StatBox extends StatelessWidget {
  final String label, value;
  final Color color, bg;
  final IconData icon;
  const StatBox({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: ts(16, c: color, w: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: ts(9, c: C.slate, w: FontWeight.w600, ls: 0.8),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip
class FilterChip2 extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const FilterChip2({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : C.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.4) : C.border,
          ),
        ),
        child: Text(
          label,
          style: ts(
            12,
            c: selected ? color : C.slate,
            w: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// Status badge
class StatusBadge extends StatelessWidget {
  final St status;
  const StatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        localizedStatusLabel(context, status),
        style: ts(9, c: c, w: FontWeight.w700, ls: 0.5),
      ),
    );
  }
}

/// 这台台站是从哪条链路听来的：APRS-IS / APRSNETCN / TNC / 声卡。
///
/// 同一台站可能从两条链路都收到，台站上只留最后一条的来源；`remote`（24 小时
/// 台站接口补进来的）也算 APRSNETCN 那一档 —— 那时我们根本没收到过它。
class SourceBadge extends StatelessWidget {
  final String? via;
  final bool remote;
  const SourceBadge(this.via, {super.key, this.remote = false});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final v = via;
    final String label;
    final Color c;
    if (v == AppState.srcAcn || (v == null && remote)) {
      label = s.packetSrcAcn;
      c = C.cyan;
    } else if (v == AppState.srcTnc) {
      label = s.dataSourceTnc;
      c = C.orange;
    } else if (v == AppState.srcAudio) {
      label = s.dataSourceAudio;
      c = C.orange;
    } else if (v == AppState.srcPkwdwpl) {
      label = 'PKWDWPL';
      c = C.orange;
    } else if (v == AppState.srcAcn) {
      label = s.packetSrcAcn;
      c = C.cyan;
    } else if (v == AppState.srcAprsIs) {
      label = s.dataSourceAprsIs;
      c = C.blue;
    } else {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: ts(9, c: c, w: FontWeight.w700, ls: 0.5),
      ),
    );
  }
}

/// APRS symbol badge (icon in tinted box)
class SymbolBadge extends StatelessWidget {
  final Station station;
  final double size;
  const SymbolBadge(this.station, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final c = station.color;
    // 优先使用 APRS 标准符号 PNG（存在才加载），缺失回退 Material 图标
    final png = AprsSym.iconAsset(station.symbolTable, station.symbol);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: c.withValues(alpha: 0.2)),
      ),
      child: png != null
          ? Image.asset(
              png,
              width: size * 0.6,
              height: size * 0.6,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Icon(station.icon, color: c, size: size * 0.5),
            )
          : Icon(station.icon, color: c, size: size * 0.5),
    );
  }
}

/// KV row used in detail pages
class KV extends StatelessWidget {
  final String label, value;
  final IconData? icon;
  final Color? valueColor;
  const KV(this.label, this.value, {super.key, this.icon, this.valueColor});
  @override
  Widget build(BuildContext context) {
    // 走 LabelValueRow：值常常是用户数据（呼号、设备名、距离、时间），
    // 而原来的 `Text + Spacer + Text` 两端都是自然宽 —— 值一长就整行溢出。
    return LabelValueRow(
      label,
      value,
      labelStyle: ts(12, c: C.slate),
      valueStyle: ts(12, c: valueColor ?? C.ink, w: FontWeight.w600),
      leading: icon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(icon, size: 14, color: C.grey),
            ),
    );
  }
}

/// Section card with title
class SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final List<Widget> children;
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trailing,
    required this.children,
  });
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 17),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: ts(13, c: color, w: FontWeight.w700)),
                      if (subtitle != null) ...[
                        SizedBox(height: 2),
                        Text(subtitle!,
                            style: ts(10, c: C.slate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
          ),
          Divider(height: 1, color: C.border),
          ...children,
        ],
      ),
    );
  }
}

/// 「标签 …… 值」的行式布局：标签最多占 [maxLabelFactor] 的比例（超出省略号），
/// 值吃掉剩余全部宽度并右对齐，**两端都不会溢出**。
///
/// 为什么不用 `Flexible(标签) + Expanded(值)` 这个常见写法：Row 的弹性空间是
/// **按 flex 权重一次分配**的（`RenderFlex._computeSizes` 里 `spacePerFlex` 只算
/// 一次，宽松子项没用完的那份不会再分给兄弟）—— 于是标签短的时候，值只拿到自己
/// 那一份（约一半），右边留一截空隙，看起来「值没贴右」。这里让标签走**限宽的自然
/// 宽**、值走 `Expanded`：只有一个弹性子项时，它拿到的就是全部剩余，行为确定。
///
/// 为什么要 Tooltip：省略号一旦出现，用户总得有个办法看到全文。这两端本来就不
/// 可点（设置项只读），加 Tooltip 不会和点击手势打架。
class LabelValueRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  /// 标签前的小图标（不参与弹性分配）
  final Widget? leading;

  /// 标签最多占的宽度比例。0.42 能容下现有各语言里最长的几个标签
  /// （「射频信标」/「Bound device」），又把大头留给值 —— 而**值**才是长的
  /// 那个（设备名、呼号、服务器地址）。
  final double maxLabelFactor;
  final double gap;

  const LabelValueRow(
    this.label,
    this.value, {
    super.key,
    this.labelStyle,
    this.valueStyle,
    this.leading,
    this.maxLabelFactor = 0.42,
    this.gap = 10,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final maxLabel = (c.maxWidth * maxLabelFactor).clamp(0.0, c.maxWidth);
        return Row(
          children: [
            if (leading != null) leading!,
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxLabel),
              child: _tip(
                label,
                Text(
                  label,
                  style: labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              child: _tip(
                value,
                Text(
                  value,
                  style: valueStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 空串不加 Tooltip：否则会弹出一个空白提示框，比不加更难理解
  Widget _tip(String msg, Widget child) =>
      msg.trim().isEmpty ? child : Tooltip(message: msg, child: child);
}

/// Row in settings
class SettingRow extends StatelessWidget {
  final String label, value;
  const SettingRow(this.label, this.value, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: LabelValueRow(
        label,
        value,
        labelStyle: ts(12, c: C.slate),
        valueStyle: ts(12, w: FontWeight.w500),
      ),
    );
  }
}

/// ─── 音频声压条（主页状态条用）───
///
/// 用户要求：「若应用了音频输入功能，需要在主页的状态条上显示音频声压条」。
/// 声卡 TNC 收报文时，最容易出错的就是**进来多大声音**——太小解不出帧、太大
/// 削顶失真，而这两件事在手机上看不出来。所以把「音频」页那个电平表缩成一条
/// 细条，摆在状态条最下面：只看它就能知道信道里有没有声、是不是快满刻度。
///
/// 数据源是 [AudioLink.levelNotifier]（采集回调里节流），不是每秒的 tick——
/// 挂 tick 的话它一秒跳一格，看着像卡住。这一层订阅只重建这条三个像素的小条，
/// 不惊动状态条里的文案与按钮。
class AudioLevelStrip extends StatelessWidget {
  /// 0~1 的实时电平
  final ValueListenable<double> level;

  /// 高度（状态条里给 3，独立显示时可以给大一点）
  final double height;

  const AudioLevelStrip({super.key, required this.level, this.height = 3});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: level,
      builder: (_, v, _) {
        final x = v.clamp(0.0, 1.0);
        // 快到满刻度转橙：这就是「要削顶了」的信号，与音频页的电平表同口径
        final c = x >= 0.9 ? C.orange : C.cyan;
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: C.greyBg)),
                // 至少留一个像素：0 电平也要看得见这条轨存在（否则分不清
                // 「没声」与「没面」）。
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: x <= 0.02 ? 0.02 : x,
                      heightFactor: 1,
                      child: ColoredBox(color: c),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 主页状态条要不要挂声压条：只在**声卡这条链路真的在收**的时候挂。
///
/// 只看「开了没有」不够：开关开着但采集没起来时，条子会一直贴在 0，
/// 看起来就像「有声卡但一直没声」。
bool showAudioLevel(AppState st) => st.audioOn && st.audio.connected;

/// 给**自绘**的可点区域一个桌面端手型指针。
///
/// 为什么需要它：`GestureDetector` **没有** `mouseCursor` 参数（那是 `InkWell` /
/// `MouseRegion` 的），而这些自绘按钮（导航项、地图工具钮、立即上报…）又不是
/// `InkWell` —— 于是 Windows 上把鼠标移到它们上面时指针还是普通箭头，看不出
/// 哪些东西能点（触屏无影响）。
///
/// 包一层 `MouseRegion` 是最小的做法，而且它只改指针、**不抢手势**：
/// 命中测试先走子节点，`GestureDetector` 仍然在命中路径上。
/// 顶栏 / 上报条里小胶囊的统一高度。
///
/// 天气、连接状态、连接按钮、快捷按钮、上报动作组经常并排出现；之前
/// 26 / 26 / 29 / 32 混着，看起来像几套控件。统一用这一个值。
const double kChipControlHeight = 30;

class ClickCursor extends StatelessWidget {
  final Widget child;
  const ClickCursor({super.key, required this.child});
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: child,
      );
}

/// 一行放不下的长字段：自己慢慢横向滚，不用省略号截断。
///
/// 为什么不靠手拉：手拉看不全（用户：「没有横向滚动啊」、「我要自动滚动」）。
/// 溢出时才滚，速度恒定，到两头各停一下再往回，来回循环；手指／鼠标按下去
/// 先停四秒，让手拉优先。不溢出时根本不启动画，一个多余的 ticker 都不留。
///
/// Flutter 默认的滚动行为只认手指与手写笔，这里顺手把鼠标与触控板也加进
/// `dragDevices` —— 桌面版上鼠标按着拉也能拉。
class HScroll extends StatefulWidget {
  final String text;
  final TextStyle style;

  const HScroll(this.text, {super.key, required this.style});

  @override
  State<HScroll> createState() => _HScrollState();
}

class _HScrollState extends State<HScroll>
    with SingleTickerProviderStateMixin {
  final ScrollController _c = ScrollController();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  int _dir = 1;
  double _hold = 0; // 秒：到端停一下、以及手压住时不抢
  bool _auto = false; // 真的溢出了才滚

  static const double _speed = 24; // px/s，比读字快一点，不抢眼
  static const double _edgeHold = 1.4; // 到端停顿
  static const double _touchHold = 4; // 手指/鼠标按下后让路

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(covariant HScroll old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _dir = 1;
      _hold = 0;
      if (_c.hasClients) _c.jumpTo(0);
      _arm();
    }
  }

  /// 一帧后量一次：真的溢出才启动，装得下就停（不白跑动画）。
  void _arm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_c.hasClients) return;
      final over = _c.position.maxScrollExtent > 0.5;
      if (over == _auto) return;
      _auto = over;
      if (over) {
        _last = Duration.zero;
        if (!_ticker.isActive) _ticker.start();
      } else if (_ticker.isActive) {
        _ticker.stop();
      }
    });
  }

  void _onTick(Duration elapsed) {
    if (!mounted || !_c.hasClients) return;
    if (_last == Duration.zero) {
      _last = elapsed;
      return;
    }
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt <= 0) return;
    if (_hold > 0) {
      _hold -= dt;
      return;
    }
    final max = _c.position.maxScrollExtent;
    if (max <= 0.5) return;
    var next = _c.offset + _speed * dt * _dir;
    if (next >= max) {
      next = max;
      _dir = -1;
      _hold = _edgeHold;
    } else if (next <= 0) {
      next = 0;
      _dir = 1;
      _hold = _edgeHold;
    }
    _c.jumpTo(next);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _arm();
    return Listener(
      onPointerDown: (_) {
        if (_auto) _hold = _touchHold;
      },
      child: ScrollConfiguration(
        behavior: const _AnyDrag(),
        child: SingleChildScrollView(
          controller: _c,
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Text(
            widget.text,
            style: widget.style,
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}

/// 手指、笔、鼠标、触控板都能拖的滚动行为（不画滚动条）。
class _AnyDrag extends ScrollBehavior {
  const _AnyDrag();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.unknown,
      };
}

/// ─── 上报动作组（地图状态栏 / 我的位置面板 / 沉浸页 共用）───
///
/// 用户反馈「上报的开关散得到处都是，很乱」。整改后只有一条规则：
///
///   **自动上报与手动上报是同一件事的两个按钮，永远并排出现。**
///
///   * 左：**状态切换**胶囊 —— 显示当前模式（自动 / 单次），点一下切换；
///   * 右：**立即上报** —— 无论哪个模式都立刻发一次。
///
/// 这三个界面以前各写了一套「立即上报」的逻辑与文案，慢慢长歪；现在只有这一份。
/// 「自动上报」背后其实不止一个开关（射频信标 / 粗定位强制 / 智能分档），
/// 但**用户只需要面对这一个总开关**：打开时若卡在射频信标，[AppState.toggleAutoReport]
/// 会顺手一并打开（并如实提示），免得又出现「点了没反应」。
///
/// 布局刻意用短标签（自动 / 单次）而不是整句：这三处都很窄（横屏竖条内的
/// 「我的位置」面板只有约 184px 可用），整句一定溢出。完整含义放在 tooltip 与
/// 无障碍标签里（`reportToggleHint` / `reportAutoStart`）。
class ReportActions extends StatelessWidget {
  final AppState state;

  /// 深色底（沉浸页的黑卡片）：用浅色文字与描边。
  final bool onDark;

  const ReportActions({
    super.key,
    required this.state,
    this.onDark = false,
  });

  /// 三枚按钮（切换 / 立即上报 / 开始上报）共用同一套尺寸：
  /// 一样高、一样圆角、一样字号与图标 —— 并排时不再高低不齐。
  static const double _h = kChipControlHeight;
  static const double _r = 9;
  static const double _icon = 14;
  static const double _font = 11;

  Future<void> _toggle(BuildContext context) async {
    final r = await state.toggleAutoReport();
    if (!context.mounted) return;
    final s = S.of(context);
    final msg = !r.on
        ? s.reportDisabledToast
        : (r.rfEnabled ? s.reportRfEnabledToast : s.reportEnabledToast);
    _toast(context, msg);
  }

  void _reportNow(BuildContext context) {
    final s = S.of(context);
    final reportable = state.myPositionReportable;
    final connected = state.connected;
    state.sendBeacon();
    // 上报闸会挡住「还没本轮定位」的点；未连接时也只是本地点、不会真的发出去。
    // 两种情况都如实提示 —— 别弹一个假的「已发送」让用户以为按钮没反应。
    _toast(
      context,
      !reportable
          ? s.beaconWaitingFix
          : (!connected
              ? s.beaconNotConnected
              : s.positionBeaconDetail(state.myGrid, state.beaconAttachedDetail)),
    );
  }

  /// 用户点了正式的「开始上报」：确认坐标有效后开始（本次连接内）自动上报。
  void _startReporting(BuildContext context) {
    final s = S.of(context);
    state.beginReporting();
    _toast(context, s.reportEnabledToast);
  }

  static void _toast(BuildContext context, String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final on = state.beaconEnabled;

    // ── 上报前的正式确认 ──
    //
    // 用户要求：连上服务器后**不要**自动上报；给一个正式的「开始上报」按钮，
    // 由用户手动确认后再开始。做成一枚醒目的实心按钮，而不是弹窗（用户明确说
    // 不用提示、只要按钮）。坐标还没拿到本轮定位时按钮置灰 —— 「确认坐标有效」
    // 之后它才可点（与 myPositionReportable 同源）。
    //
    // ⚠ 这枚按钮**不取代**左边那枚模式开关（用户 2026-10-24 报的问题）：
    // 以前它是整块替换，于是「连着但还没点开始上报」的那段时间里首页只剩下
    // 这一枚按钮 —— 界面上看不到自动/单次的开关，想再开自动就只能跑设置页。
    final needsConfirm =
        state.connected && !state.beaconArmed && state.beaconEnabled;
    final ready = state.myPositionReportable;

    // 状态胶囊：绿=自动上报中；灰=单次。文字直接写模式，点它切换。
    final toggleFg = on ? Colors.white : (onDark ? Colors.white : C.slate);
    final toggleBg = on
        ? C.green
        : (onDark ? Colors.white.withValues(alpha: 0.16) : C.greyBg);
    final toggle = ClickCursor(
      child: GestureDetector(
        // opaque + 更大的纵向留白：地图上的小胶囊不能只靠 13px 高那点命中区，
        // 手指稍微一动就会被地图的缩放手势吃掉（表现为「点了没反应」）。
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(context),
        child: Tooltip(
          message: s.reportToggleHint,
          child: Semantics(
            button: true,
            label: on ? s.reportAutoStop : s.reportAutoStart,
            child: Container(
              height: _h,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: toggleBg,
                borderRadius: BorderRadius.circular(_r),
                border: Border.all(
                  color: on ? C.green : (onDark ? Colors.white30 : C.grey),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    on
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    size: _icon,
                    color: toggleFg,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    on ? s.reportTagAuto : s.reportTagOnce,
                    style: ts(_font, c: toggleFg, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // 立即上报：始终可用（关自动上报时它就是唯一的上报方式）。
    final now = ClickCursor(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _reportNow(context),
        child: Container(
          height: _h,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: onDark ? Colors.white : C.blue,
            borderRadius: BorderRadius.circular(_r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.send_rounded,
                  size: _icon, color: onDark ? C.blue : Colors.white),
              const SizedBox(width: 4),
              Text(s.reportNow,
                  style: ts(_font,
                      c: onDark ? C.blue : Colors.white, w: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );

    // 动作按钮两选一：还没接过本次连接时是「开始上报」（实心绿，确认那一下），
    // 其余时候都是「立即上报」（发一次）。模式开关永远在它左边 —— 两枚一起出现，
    // 用户不必为了开关自动上报而离开当前页。
    final action = needsConfirm
        ? ClickCursor(
            child: FilledButton.icon(
              // 不要用 onPressed:null：按钮会**彻底没反应**，用户只能反复点。
              // 没拿到本轮定位时也让它可点，点了如实说「等待定位」。
              onPressed: () {
                if (!ready) {
                  _toast(context, s.beaconWaitingFix);
                  return;
                }
                _startReporting(context);
              },
              icon: Icon(
                ready ? Icons.send_rounded : Icons.location_searching_rounded,
                size: _icon,
              ),
              label: Text(
                ready ? s.reportStartNow : s.beaconWaitingFix,
                style: ts(_font,
                    w: FontWeight.w700, c: ready ? Colors.white : C.slate),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: ready ? C.green : C.greyBg,
                foregroundColor: ready ? Colors.white : C.slate,
                disabledBackgroundColor: C.greyBg,
                disabledForegroundColor: C.slate,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, _h),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_r),
                ),
              ),
            ),
          )
        : now;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [toggle, const SizedBox(width: 6), action],
    );
  }
}

/// 上报状态条那一句话：当前档位 → 文案。
///
/// 地图页底部那条横杠与精简模式的状态条共用这一份。以前这段 switch 只活在地图页
/// 里，精简模式想要一句同样的文案就只能再拄一遍 —— 两套文案分开演化过一次，
/// 结果是同一件事在两个界面上说法不一样。
String beaconBarText(BuildContext context, AppState st) {
  final s = S.of(context);
  return switch (st.beaconPhase) {
    BeaconPhase.off => s.beaconOffChip,
    BeaconPhase.rfDisabled => s.beaconRfBeaconOff,
    // 连上但还没点「开始上报」：提示去点那个正式按钮（见 ReportActions）。
    BeaconPhase.needConfirm => s.beaconNeedConfirm,
    BeaconPhase.coarseFix => s.beaconCoarseFix,
    // 开了「强制接受网络定位自动上报」时它**会真的发射**，所以这一档跟的是
    // 倒计时；但文案里必须点明「发的是网络定位（粗）」。
    BeaconPhase.coarseForced => s.beaconCoarseForced(st.nextBeaconIn),
    // 佳明档：把**来源**说清楚 + 心率（用户明确要「主屏能看到心率」）。
    BeaconPhase.garmin => s.beaconGarminNext(
        st.nextBeaconIn,
        st.myHr == null ? '--' : '${st.myHr}',
      ),
    // 外接 GPS 模块档：同理把来源说清楚；模块没带心率，所以没有那一段。
    BeaconPhase.spp => s.beaconSppNext(st.nextBeaconIn),
    BeaconPhase.imminent => s.beaconImminent,
    BeaconPhase.counting => s.beaconNextIn(st.nextBeaconIn),
    BeaconPhase.disconnected => s.beaconNotConnected,
    BeaconPhase.waitingFix => st.nextBeaconIn,
  };
}

/// 上报状态条的颜色：非绿 = 「现在这一发不能当作正常 GPS 上报看」。
///
/// 与 [beaconBarText] 同源，两处界面共用的就是这一份判据。
Color beaconBarColor(AppState st) {
  if (!st.beaconEnabled) return C.slate;
  return switch (st.beaconPhase) {
    BeaconPhase.needConfirm => C.orange,
    BeaconPhase.coarseFix => C.orange,
    BeaconPhase.coarseForced => C.orange,
    BeaconPhase.garmin => C.red,
    _ => C.green,
  };
}

/// Round small button
class RoundIconBtn extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;
  final String? tooltip;
  const RoundIconBtn(
    this.icon, {
    super.key,
    this.color,
    required this.onTap,
    this.tooltip,
  });
  @override
  Widget build(BuildContext context) {
    // 圆形按钮基本都是**压在地图/列表上**的浮层：材质开启时给它真模糊，
    // 但用更小的半径 —— 38px 的按钮上套全屏级别的模糊，边缘会糊成一团灰，
    // 看起来像按钮没画好，而不是像磨砂。
    final btn = ClickCursor(
      child: GestureDetector(
        onTap: onTap,
        // ⚠ 显式 opaque，与 `_toolBtn` 同一个坑：底色是 `BoxDecoration`，而
        // `DecoratedBox` 不吸收点击 —— 默认 `deferToChild` 会把 38px 按钮的
        // 可点区域缩到中心那个 20px 图标上（详见 map_page._toolBtn 的注释）。
        behavior: HitTestBehavior.opaque,
        child: MaterialSurface(
          radius: 12,
          blurSigma: C.chipBlur,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: chipTint(C.white),
              borderRadius: BorderRadius.circular(12),
              // 同上：投影负责分层，描边去掉（圆形工具钮常年压在地图上）
              boxShadow: elev1(),
            ),
            child: Icon(icon, color: color ?? C.slate, size: 20),
          ),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

/// ─── APRSlocus Logo ───

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 88});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A5CFF), Color(0xFF003D99)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: CustomPaint(
        painter: _LogoPainter(),
        child: SizedBox.square(dimension: size),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 512;

    // 中心实心圆
    canvas.drawCircle(
      Offset(cx, cy),
      46 * scale,
      Paint()..color = Colors.white,
    );

    // 三层同心圆环
    for (final (r, w, a) in [
      (84.0, 16.0, 1.0),
      (124.0, 14.0, 1.0),
      (162.0, 12.0, 0.65),
    ]) {
      canvas.drawCircle(
        Offset(cx, cy),
        r * scale,
        Paint()
          ..color = Colors.white.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * scale,
      );
    }

    // 左右信号点
    for (final dx in [-144.0, 144.0]) {
      canvas.drawCircle(
        Offset(cx + dx * scale, cy),
        12 * scale,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ─── 方位角「小角角」指示器 ───
///
/// 叠在「我的位置」圆点上，从圆边缘朝**航向**（真北顺时针，与 [Station.course]
/// 一致）伸出一个三角箭头。为什么要有它：地图页原来只有一个圆点 + 内部图标，
/// 完全看不出「我朝哪边走」（而其它移动台站的符号本身带方向）。
///
/// 造型是**两色三角**：白色描边的三角 + 内部 [accent] 填充，与圆点「蓝底白边」
/// 同一套视觉语言 —— 一眼就认得出是朝外指的箭头，而不是圆边上长了个疙瘩。
/// 三角的**底边落在圆点内部**（[inset] 缩进量），被叠在上面的圆点盖住，
/// 于是屏幕上只剩圆环外露出的那个尖角，看起来就是圆点长出的一个尖鼻子。
///
/// 与 [Transform.rotate] 的 `child` 叠加使用：外层负责缩放（脉冲/尺寸），
/// 本组件负责按 [course] 旋转。航向朝上（0°）时角角指向正上方。
///
/// **务必将本组件叠在圆点 *之下***（Stack 里放在圆点 Container 前面）：三角底边
/// 落在圆点内部，被圆点本体盖住，屏幕上只剩圆环外露出的那个尖角 —— 否则底边
/// 会在蓝圆上留下一道白疤。所以 [inset] 要大于 0，让底边缩进圆内。
///
/// **无航向时不画**（[course] 为 null / 负值 / 静止未取得航向）：宁可没有角标，
/// 也不要拿一个猜的方向误导用户。
class HeadingCornerIndicator extends StatelessWidget {
  final double? course;

  /// 圆环**中心线**半径（即圆点半径，描边以它为中心）。
  final double radius;

  /// 箭头伸出圆环外的长度。
  final double size;

  /// 三角底边的半宽。
  final double halfWidth;

  /// 底边相对圆环中心线向内缩进，让底边完全藏进圆点、不留白疤。
  final double inset;

  /// 描边/外三角颜色。
  final Color color;

  /// 内三角填充色；为 null 则画成纯色三角。
  final Color? accent;
  const HeadingCornerIndicator({
    super.key,
    required this.course,
    this.radius = 13,
    this.size = 9,
    this.halfWidth = 8,
    this.inset = 5,
    this.color = Colors.white,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final crs = course;
    if (crs == null || crs < 0) return const SizedBox.shrink();
    // 画布要容得下「圆心到箭头尖」这一整段，且以圆心为正中心。
    final reach = radius + size;
    final d = reach * 2 + 4;
    return Transform.rotate(
      angle: crs * math.pi / 180,
      child: CustomPaint(
        size: Size.square(d),
        painter: _HeadingCornerPainter(
          radius: radius,
          size: size,
          halfWidth: halfWidth,
          inset: inset,
          color: color,
          accent: accent,
        ),
      ),
    );
  }
}

class _HeadingCornerPainter extends CustomPainter {
  final double radius, size, halfWidth, inset;
  final Color color;
  final Color? accent;
  _HeadingCornerPainter({
    required this.radius,
    required this.size,
    required this.halfWidth,
    required this.inset,
    required this.color,
    required this.accent,
  });

  /// 以原点为中心、朝屏幕上方的一组三角路径（y 轴向下，故取负）。
  Path _tri(double apexR, double baseR, double hw) => Path()
    ..moveTo(0, -apexR)
    ..lineTo(-hw, -baseR)
    ..lineTo(hw, -baseR)
    ..close();

  @override
  void paint(Canvas canvas, Size canvasSize) {
    canvas.translate(canvasSize.width / 2, canvasSize.height / 2);
    // 注意：这里的成员 size（箭头长度）会与 paint 的 Size 形参重名，
    // 故形参命名 canvasSize，避免遮蔽成员。
    final baseR = radius - inset;
    // 外三角：白边 + 尖端，从圆环中心线一路伸到 radius+size。
    canvas.drawPath(
      _tri(radius + size, baseR, halfWidth),
      Paint()..color = color,
    );
    // 内三角：同色于圆点本体（蓝），与外三角的白边组成「蓝底白边」的箭头。
    final acc = accent;
    if (acc != null) {
      canvas.drawPath(
        _tri(radius + size * 0.58, baseR + 1.5, halfWidth * 0.5),
        Paint()..color = acc,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeadingCornerPainter old) =>
      old.radius != radius ||
      old.size != size ||
      old.halfWidth != halfWidth ||
      old.inset != inset ||
      old.color != color ||
      old.accent != accent;
}

/// 真实 APRS 官方符号图标：优先加载官方符号表 PNG（透明底彩色），
/// 资源缺失/超出范围回退 Material 图标；offline 等场景可整图灰度弱化。
class AprsSymbolImage extends StatelessWidget {
  final String symbol; // 符号码，如 '>' / 'k'
  final String symbolTable; // 符号表字符，默认主表 '/'
  final double size;
  final bool grayscale;

  /// 可读性光晕：图案四周描一圈柔和深色，让图标压在明亮/花哨的卫星影像上
  /// 也分辨得出。默认关（大多数场合底图够干净，不需要多这一层）。
  final bool halo;
  const AprsSymbolImage(
    this.symbol,
    this.symbolTable, {
    super.key,
    this.size = 20,
    this.grayscale = false,
    this.halo = false,
  });

  /// 灰度滤镜：保留透明度，只把彩色像素去饱和，用于离线台站弱化
  static const List<double> _grayscale = <double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final table = symbolTable.isEmpty ? '/' : symbolTable;
    final png = AprsSym.iconAsset(table, symbol);
    final fallback = Icon(AprsSym.icon(symbol), size: size);
    Widget child;
    if (png == null) {
      child = fallback;
    } else {
      child = Image.asset(
        png,
        width: size,
        height: size,
        fit: BoxFit.contain,
        // 地图标记大量同 asset 复用；小图按固定像素解码降内存
        cacheWidth: (size * 3).clamp(32, 128).round(),
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    if (!grayscale) return _maybeHalo(child);
    return _maybeHalo(ColorFiltered(
      colorFilter: const ColorFilter.matrix(_grayscale),
      child: child,
    ));
  }

  /// 在图案四周画一圈深色柔光：把图案染成深色、糊一层、垫在原图背后。
  ///
  /// 只用一个 `ImageFilter.blur`（而不是铺 8 个方向的偏移副本）：模糊本身
  /// 就会把剪影**向四周**扩散，原图盖住中心后剩下的就是一圈均匀的通边暗环，
  /// 代价固定且与图案形状无关。`ImageFilter.dilate` 本该更合适，但它在
  /// Impeller 上并不保证可用，宁可要这一层「软但一定画得出」的光晕。
  Widget _maybeHalo(Widget child) {
    if (!halo) return child;
    // 光晕宽度随图标大小走：大图标要更宽才看得见
    final double r = (size * 0.14).clamp(1.2, 3.5).toDouble();
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: r, sigmaY: r),
          child: ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0xE6101418),
              BlendMode.srcIn,
            ),
            child: child,
          ),
        ),
        child,
      ],
    );
  }
}

/// ─── 省电模式的界面提示 ───
///
/// 用户要求「开启了省电模式，界面上要有相应的提示」：省电会**悄悄**改掉两件
/// 事（GPS 采样拉长到 30 秒、地图上的脉冲动画停掉），不提示的话表现就是
/// 「定位怎么半天不动」「台站怎么不闪了」，像是坏了。
///
/// 三套外壳的顶栏都摆这一颗小胶囊。点一下弹一层说明，顺手给出「关掉省电模式」
/// 与「在界面上提示」两个开关 —— 后者就是用户说的「省电模式可禁用提示」：
/// 关掉之后省电照旧生效，只是不再占着一行。
class PowerSaveHint extends StatelessWidget {
  final AppState state;

  /// 精简模式用的小号（那一行本来就矮）。
  final bool dense;

  const PowerSaveHint({super.key, required this.state, this.dense = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (!state.powerSave || !state.powerSaveNotice) {
          return const SizedBox.shrink();
        }
        final s = S.of(context);
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ClickCursor(
            child: GestureDetector(
              onTap: () => showPowerSaveSheet(context, state),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: dense ? 24 : 26,
                padding: EdgeInsets.symmetric(horizontal: dense ? 7 : 8),
                decoration: BoxDecoration(
                  color: C.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: C.green.withValues(alpha: 0.22)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.battery_saver_rounded,
                        size: dense ? 12 : 13, color: C.green),
                    const SizedBox(width: 4),
                    Text(
                      s.powerSave,
                      style: ts(dense ? 10 : 10.5,
                          c: C.green, w: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 省电模式那颗胶囊点开之后的一层说明。
///
/// 两个开关都在这儿：关掉省电本身，或者只关掉「在界面上提示」
/// （用户的「省电模式可禁用提示」）。文案简短，只说用户能看见的差别。
void showPowerSaveSheet(BuildContext context, AppState state) {
  final s = S.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: state,
            builder: (ctx, _) {
              final l = S.of(ctx);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.battery_saver_rounded,
                          size: 18, color: C.green),
                      const SizedBox(width: 8),
                      Text(l.powerSaveOn,
                          style: ts(16, w: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.powerSaveTip, style: ts(12.5, c: C.slate, h: 1.5)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.powerSaveNotice, style: ts(13)),
                      ),
                      Switch(
                        value: state.powerSaveNotice,
                        activeThumbColor: C.green,
                        onChanged: state.setPowerSaveNotice,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: C.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(C.fieldRadius),
                        ),
                      ),
                      onPressed: () {
                        state.setPowerSave(false);
                        Navigator.of(ctx).pop();
                      },
                      child: Text(l.powerSaveTurnOff),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(s.close),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
