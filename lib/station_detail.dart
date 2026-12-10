import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme.dart';
import 'material.dart';
import 'huangyan_island.dart';
import 'aprs_telemetry.dart';
import 'models.dart';
import 'onair.dart';
import 'services.dart';
import 'map_links.dart';
import 'state.dart';
import 'widgets.dart';
import 'coord.dart';
import 'coord_format.dart';
import 'net/ovital.dart';
import 'early_member.dart';
import 'honor_wall_page.dart';
import 'station_note.dart';
import 'satellite.dart';

class StationDetail extends StatefulWidget {
  final AppState state;
  final Station station;
  const StationDetail({super.key, required this.state, required this.station});
  @override
  State<StationDetail> createState() => _StationDetailState();
}

class _StationDetailState extends State<StationDetail> {
  final _msg = TextEditingController();

  /// 遥测图表时间范围（秒，0 = 全部）
  int _telSec = 1800;
  static const _telOptions = <(int, String)>[
    (600, '10m'),
    (1800, '30m'),
    (3600, '1h'),
    (10800, '3h'),
    (0, 'All'),
  ];

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  /// 按当前时间范围过滤遥测，返回 (速度点, 高度点)
  (List<_TrendPt>, List<_TrendPt>) _telData(Station s) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final fromMs = _telSec > 0 ? nowMs - _telSec * 1000 : 0;
    final speed = <_TrendPt>[];
    final alt = <_TrendPt>[];
    for (final t in s.telemetry) {
      final ms = t.time.millisecondsSinceEpoch;
      if (ms < fromMs) continue;
      if (t.speed != null) speed.add(_TrendPt(t.time, t.speed!));
      if (t.alt != null) alt.add(_TrendPt(t.time, t.alt!));
    }
    return (speed, alt);
  }

  /// 速度/高度变化图表卡片
  /// APRS 遥测卡：有定义就显示名称/单位/换算值，没有定义就显示原始值。
  Widget _aprsTelemetryCard(AprsTelemetry t) {
    final l = S.of(context);
    final analog = <Widget>[];
    for (var i = 0; i < t.analog.length && i < 5; i++) {
      final raw = t.analog[i];
      final value = t.analogValue(i);
      final unit = t.analogUnit(i);
      final changed = (value - raw).abs() > 0.0001;
      analog.add(
        Container(
          constraints: const BoxConstraints(minWidth: 92),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.blue.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.analogName(i),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(10, c: C.slate, w: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_telNum(value),
                      style: ts(14, c: C.ink, w: FontWeight.w800)),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 3),
                    Text(unit, style: ts(9, c: C.grey)),
                  ],
                ],
              ),
              if (changed)
                Text('raw ${_telNum(raw)}', style: ts(8.5, c: C.grey)),
            ],
          ),
        ),
      );
    }

    final bits = <Widget>[];
    for (var i = 0; i < t.bits.length && i < 8; i++) {
      final on = t.bitActive(i);
      final label = t.bitLabel(i);
      bits.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: on ? C.greenBg : C.bgSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: on ? C.green.withValues(alpha: 0.3) : C.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                on
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 13,
                color: on ? C.green : C.grey,
              ),
              const SizedBox(width: 4),
              Text(
                t.bitName(i),
                style: ts(10, c: on ? C.green : C.slate, w: FontWeight.w600),
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  on ? label : l.tncSwitchOff,
                  style: ts(9, c: on ? C.green : C.grey),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final timeText = t.at == null ? '' : _telTime(t.at!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.blue.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sensors_rounded, size: 18, color: C.blue),
              const SizedBox(width: 6),
              Text(l.aprsTelemetry,
                  style: ts(12, c: C.blue, w: FontWeight.w800)),
              const Spacer(),
              if (t.sequence.isNotEmpty)
                Text('T#${t.sequence}', style: mono(9.5, c: C.slate)),
              if (timeText.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(timeText, style: ts(9, c: C.grey)),
              ],
            ],
          ),
          if (t.project.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('${l.telemetryProject}: ${t.project}',
                style: ts(10, c: C.slate)),
          ],
          if (!t.hasData) ...[
            const SizedBox(height: 6),
            Text(l.telemetryWaiting, style: ts(10.5, c: C.grey)),
          ],
          if (t.hasData) ...[
            if (analog.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: analog),
            ],
            if (bits.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: bits),
            ],
            if (!t.hasMeta) ...[
              const SizedBox(height: 6),
              Text(l.telemetryRawOnly, style: ts(9.5, c: C.grey)),
            ],
          ],
        ],
      ),
    );
  }

  String _telNum(double v) {
    if (v.isNaN || v.isInfinite) return '—';
    if (v.abs() >= 1000 || v == v.roundToDouble()) {
      return v.toStringAsFixed(0);
    }
    if (v.abs() >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  String _telTime(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}';
  }

  Widget _trendChartCard(Station s) {
    final (speed, alt) = _telData(s);
    if (speed.isEmpty && alt.isEmpty) return const SizedBox.shrink();
    final labelOf = <int, String>{
      600: S.of(context).range10m,
      1800: S.of(context).range30m,
      3600: S.of(context).range1h,
      10800: S.of(context).range3h,
      0: S.of(context).rangeAll,
    };
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, size: 16, color: C.blue),
              SizedBox(width: 6),
              Text(
                S.of(context).telemetryTitle,
                style: ts(12, w: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8),
          // 时间范围选择（单独一行，窄屏不溢出）
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (sec, label) in _telOptions)
                GestureDetector(
                  onTap: () => setState(() => _telSec = sec),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _telSec == sec ? C.blue : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _telSec == sec
                            ? C.blue
                            : C.border.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      labelOf[sec] ?? label,
                      style: ts(
                        9,
                        c: _telSec == sec ? Colors.white : C.slate,
                        w: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2),
          if (speed.isNotEmpty) ...[
            _trendSubtitle(S.of(context).speedLabel, C.blue, 'km/h'),
            SizedBox(
              height: 84,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(
                  data: speed,
                  color: C.blue,
                  fromZero: true,
                ),
              ),
            ),
          ],
          if (speed.isNotEmpty && alt.isNotEmpty) SizedBox(height: 10),
          if (alt.isNotEmpty) ...[
            _trendSubtitle(S.of(context).altitude, C.purple, 'm'),
            SizedBox(
              height: 84,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(data: alt, color: C.purple),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _trendSubtitle(String title, Color c, String unit) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 2),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        SizedBox(width: 5),
        Text(
          '$title ($unit)',
          style: ts(10, c: C.slate, w: FontWeight.w600),
        ),
      ],
    ),
  );

  /// 一行「标签 + 内容」：台站备注与状态报文各用它排一行。
  ///
  /// 标签是给「这是哪种报文」的，字号比正文小一档、灰一档，读的时候不会
  /// 抢正文；两行的正文颜色也不同（备注灰、状态紫），扫一眼就能分开。
  /// 标签宽度固定，两行的正文从同一条竖线开始。
  Widget _noteLine(String label, Widget value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 62,
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(label, style: ts(10, c: C.greyLight)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: value),
      ],
    );
  }

  /// 台站备注与状态报文：两种报文各占一行，整宽给足。
  ///
  /// 原来挤在呼号下面那一小列里，稍长一点的备注就折成四五行；现在按「设备
  /// 识别」那张卡的形状单独成卡，一行说一种。
  Widget? _textCard(BuildContext context, Station s) {
    final note = (s.comment ?? '').trim();
    final status = (s.statusText ?? '').trim();
    if (note.isEmpty && status.isEmpty) return null;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.isNotEmpty)
            _noteLine(
              S.of(context).callComment,
              StationNote(note, style: ts(12, c: C.slate)),
            ),
          if (note.isNotEmpty && status.isNotEmpty) const SizedBox(height: 8),
          if (status.isNotEmpty)
            _noteLine(
              S.of(context).txPartStatus,
              StationNote(
                status,
                style: ts(12, c: C.purple),
                icon: Icons.campaign_rounded,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    // 对面如果报了卫星过境（信标备注里的 `OAS:`），位置卡里多一行
    final satInfo = SatQso.decode(s.comment);
    final pkt = widget.state.packets
        .where((p) => p.src == s.call)
        .take(5)
        .toList();
    final telemetry = widget.state.telemetryFor(s.call);

    // 同基础呼号的相关台站（含不同 SSID）
    final related =
        widget.state.stations
            .where((x) => x.baseCall == s.baseCall && x.call != s.call)
            .toList()
          ..sort((a, b) => a.call.compareTo(b.call));

    // 内容超过屏幕高度时可滚动，不会溢出
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: SafeArea(
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 拖动指示条
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 头部
                        Row(
                          children: [
                            SymbolBadge(s, size: 56),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        s.call,
                                        style: ts(
                                          20,
                                          w: FontWeight.w800,
                                          ls: -0.4,
                                        ),
                                      ),
                                      // 用 effectiveStatus：超过 5 分钟未上报即显示离线，
                                      // 避免标签一直停留在「在线」
                                      StatusBadge(s.effectiveStatus),
                                      // 从哪条链路听来的：主链路、第二条链路、
                                      // 电台接线，一台台站只留最后一条。
                                      SourceBadge(s.heardVia,
                                          remote: s.remote),
                                    ],
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    localizedAprsSymbolName(context, s.symbol),
                                    style: ts(12, c: C.slate),
                                  ),
                                ],
                              ),
                            ),
                            // 台站操作：收藏 / 复制呼号 / 删除台站
                            // 用可见的菜单入口，不依赖隐藏手势（长按等）
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert_rounded,
                                color: C.grey,
                              ),
                              tooltip: S.of(context).stationActions,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onSelected: (v) => _onStationAction(v, s),
                              itemBuilder: (ctx) => [
                                PopupMenuItem(
                                  value: 'fav',
                                  child: Row(
                                    children: [
                                      Icon(
                                        s.favorite
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 18,
                                        color: C.orange,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        s.favorite
                                            ? S.of(ctx).unfavorite
                                            : S.of(ctx).favorite,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'copy',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.copy_rounded,
                                        size: 18,
                                        color: C.blue,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).copyCallsign,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'share',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.share_location_rounded,
                                        size: 18,
                                        color: C.cyan,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).shareStation,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'sub',
                                  child: Row(
                                    children: [
                                      Icon(
                                        widget.state
                                                .isSubscribedStation(s.call)
                                            ? Icons.notifications_off_rounded
                                            : Icons.notifications_active_rounded,
                                        size: 18,
                                        color: C.blue,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        widget.state
                                                .isSubscribedStation(s.call)
                                            ? S.of(ctx).subsMenuOff
                                            : S.of(ctx).subsMenuOn,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: C.red,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).deleteStation,
                                        style: ts(13, c: C.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Icon(Icons.close_rounded, color: C.grey),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        // 发送消息（详情面板最常用操作，置于头部之后，避免沉到页面底部）
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _msg,
                                style: ts(13),
                                decoration: InputDecoration(
                                  hintText: S.of(context).sendMessageTo(s.call),
                                  hintStyle: ts(13, c: C.grey),
                                  filled: true,
                                  fillColor: C.bgSoft,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                if (_msg.text.isNotEmpty) {
                                  widget.state.sendMessage(
                                    s.call,
                                    _msg.text.trim(),
                                  );
                                  _msg.clear();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(S.of(context).messageSent),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: C.blue,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: elev2(),
                                ),
                                child: const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // 台站荣誉徽章（该呼号在荣誉墙名单中时展示）
                        _honorRow(s.call),
                        // 黄岩岛彩蛋：命中 BS7H 时在标准面板里追加「介绍 + 历史由来」网页卡
                        if (isHuangyanCall(s.call)) ...[
                          const SizedBox(height: 14),
                          const HuangyanIntroCard(),
                        ],
                        if (related.isNotEmpty) ...[
                          SizedBox(height: 14),
                          // 相关台站（同基础呼号）
                          SoftCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      size: 15,
                                      color: C.cyan,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '${S.of(context).relatedStations} (${related.length})',
                                      style: ts(
                                        12,
                                        c: C.cyan,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final r in related)
                                      GestureDetector(
                                        onTap: () {
                                          // 切换到相关台站的面板
                                          Navigator.pop(context);
                                          showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            isScrollControlled: true,
                                            builder: (_) => StationDetail(
                                              state: widget.state,
                                              station: r,
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: C.cyanBg,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: C.cyan.withValues(
                                                alpha: 0.3,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: r.status == St.offline
                                                      ? C.grey
                                                      : C.green,
                                                ),
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                r.call,
                                                style: ts(
                                                  11,
                                                  c: C.cyan,
                                                  w: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 16),
                        // 指标
                        Row(
                          children: [
                            Expanded(
                              child: _metric(
                                S.of(context).speedLabel,
                                s.speedStr,
                                Icons.speed_rounded,
                                C.blue,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _metric(
                                S.of(context).altitude,
                                s.altStr,
                                Icons.height_rounded,
                                C.purple,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _metric(
                                S.of(context).courseLabel,
                                s.course != null
                                    ? '${s.course!.toStringAsFixed(0)}°'
                                    : '--',
                                Icons.navigation_rounded,
                                C.cyan,
                              ),
                            ),
                          ],
                        ),
                        // PHG（功率 / 天线高度 / 增益 / 方向）：报文里带了才出现。
                        // 做成一张**独立小卡片**、四项各自带标签 —— 上一版是一行
                        // 灰字（`4W · 6.1m · 2dB · omni`），不显眼也不好读。
                        if (AprsPhg.decode(s.comment ?? '') case final phg?) ...[
                          const SizedBox(height: 12),
                          _phgCard(S.of(context), phg),
                        ],
                        // 标准 APRS 守听频率（AFRS / QSY）：备注里带了才出现。
                        // 与 PHG 一样做成独立卡片 —— 频率是「能不能直接喊到他」
                        // 的关键信息，不该埋在备注原文里。
                        if (OnAirInfo.decode(s.comment ?? '') case final air?) ...[
                          const SizedBox(height: 12),
                          _onAirCard(air),
                        ],
                        const SizedBox(height: 12),
                        // 快捷操作（Wrap 自动换行，窄屏不溢出）
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _action(
                              Icons.content_copy_rounded,
                              S.of(context).copyCoords,
                              () {
                                Clipboard.setData(ClipboardData(text: s.posStr));
                                _toast(S.of(context).copiedCoordsValue(s.posStr));
                              },
                            ),
                            _action(
                              Icons.grid_4x4_rounded,
                              S.of(context).copyGrid,
                              () {
                                Clipboard.setData(ClipboardData(text: s.grid));
                                _toast(S.of(context).copiedGridValue(s.grid));
                              },
                            ),
                            _action(
                              Icons.map_rounded,
                              S.of(context).openInMap,
                              () {
                                widget.state.focusOnMap(s);
                                Navigator.pop(context);
                              },
                            ),
                            _action(
                              Icons.navigation_rounded,
                              S.of(context).navigate,
                              () {
                                _openNavigation(s);
                              },
                            ),
                            _action(
                              Icons.explore_rounded,
                              S.of(context).openInOvital,
                              () => _openOvital(s),
                            ),
                            // 在线查询：QRZ（去 SSID 查基础呼号）/ aprs.fi（完整呼号）
                            _action(
                              Icons.badge_rounded,
                              S.of(context).lookupQrz,
                              () => _openUrl(
                                'https://www.qrz.com/db/${s.baseCall}',
                              ),
                            ),
                            _action(
                              Icons.public_rounded,
                              S.of(context).lookupAprsFi,
                              () => _openUrl(
                                'https://aprs.fi/info/a/${s.call}',
                              ),
                            ),
                            // APRS.tv：点击后弹面板再选「详情页 / 地图」
                            _action(
                              Icons.travel_explore_rounded,
                              S.of(context).aprsTv,
                              () => _showAprsTvSheet(s),
                            ),
                            _action(
                              Icons.map_rounded,
                              S.of(context).viewOnOtherMaps,
                              () => openOnOtherMaps(
                                context,
                                label: s.call,
                                lat: s.lat,
                                lng: s.lng,
                              ),
                            ),
                          ],
                        ),
                        // 台站备注 / 状态文本（两种报文各一行）
                        if (_textCard(context, s) != null) ...[
                          SizedBox(height: 14),
                          _textCard(context, s)!,
                        ],
                        // 设备识别信息（官方 tocalls 目的呼号识别）
                        if (_deviceCard(context, s) != null) ...[
                          SizedBox(height: 14),
                          _deviceCard(context, s)!,
                        ],
                        if (widget.state.myStation != null) ...[
                          SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: C.blueBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: C.blue.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.navigation_rounded,
                                  color: C.blue,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  S
                                      .of(context)
                                      .distanceBearing(
                                        s
                                            .distKm(
                                              widget.state.myLat!,
                                              widget.state.myLng!,
                                            )
                                            .toStringAsFixed(1),
                                        s
                                            .bearingFrom(
                                              widget.state.myLat!,
                                              widget.state.myLng!,
                                            )
                                            .toStringAsFixed(0),
                                      ),
                                  style: ts(12, c: C.blue, w: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (s.wx != null) ...[
                          SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: C.cyanBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: C.cyan.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.cloud_rounded,
                                  color: C.cyan,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    S.of(context).weatherDataValue(s.wx!),
                                    style: ts(12, c: C.cyan, w: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (telemetry != null) ...[
                          SizedBox(height: 12),
                          _aprsTelemetryCard(telemetry),
                        ],
                        SizedBox(height: 16),
                        // 位置信息
                        SoftCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              KV(
                                S.of(context).grid,
                                s.grid,
                                icon: Icons.grid_4x4_rounded,
                              ),
                              SizedBox(height: 8),
                              if (satInfo != null) ...[
                                KV(
                                  S.of(context).satSatellite,
                                  '${satInfo.name} · ${satInfo.label}',
                                  icon: Icons.satellite_alt_rounded,
                                ),
                                SizedBox(height: 8),
                              ],
                              KV(
                                S.of(context).latitude,
                                fmtLat(s.lat, widget.state.coordFmt),
                                icon: Icons.explore_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).longitude,
                                fmtLng(s.lng, widget.state.coordFmt),
                                icon: Icons.explore_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).lastSeen,
                                localizedLastSeen(context, s),
                                icon: Icons.access_time_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).symbolLabel,
                                '${s.symbol}  ${localizedAprsSymbolName(context, s.symbol)}',
                                icon: Icons.tag_rounded,
                              ),
                            ],
                          ),
                        ),
                        // 转发路径（独立区块，箭头串联，中继台可点击跳转）
                        if (s.path != null && s.path!.isNotEmpty) ...[
                          SizedBox(height: 14),
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.route_rounded,
                                      size: 14,
                                      color: C.orange,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      S.of(context).forwardingPath,
                                      style: ts(
                                        12,
                                        c: C.orange,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                Wrap(
                                  spacing: 2,
                                  runSpacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: _buildPathHops(_pathHops(s.path!)),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  S.of(context).digipeaterTapHint,
                                  style: ts(9, c: C.greyLight),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 14),
                        // FMO 台站信息
                        if (s.fmo != null && s.fmo!.isNotEmpty) ...[
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: C.greenBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.radio_rounded,
                                        color: C.green,
                                        size: 15,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      S.of(context).fmoInfo,
                                      style: ts(
                                        13,
                                        c: C.green,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        final txt = s.fmo!.entries
                                            .map((e) => '${e.key}: ${e.value}')
                                            .join('\n');
                                        Clipboard.setData(
                                          ClipboardData(text: txt),
                                        );
                                        _toast(S.of(context).copiedFmoInfo);
                                      },
                                      child: Icon(
                                        Icons.copy_rounded,
                                        color: C.grey,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                ...s.fmo!.entries.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(e.key, style: ts(11, c: C.slate)),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            textAlign: TextAlign.right,
                                            style: ts(
                                              11,
                                              c: C.ink,
                                              w: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14),
                        ],
                        // APRSlocus 专属信息（同款软件台站）
                        if (s.isAprslocusStation) ...[
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: C.blueBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.terminal_rounded,
                                        color: C.blue,
                                        size: 15,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      S.of(context).aprslocusInfo,
                                      style: ts(
                                        13,
                                        c: C.blue,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        final txt =
                                            (s.aprslocus ??
                                                    _aprslocusFromComment(s))
                                                .entries
                                                .map(
                                                  (e) => '${e.key}: ${e.value}',
                                                )
                                                .join('\n');
                                        Clipboard.setData(
                                          ClipboardData(text: txt),
                                        );
                                        _toast(S.of(context).copiedAprslocusInfo);
                                      },
                                      child: Icon(
                                        Icons.copy_rounded,
                                        color: C.grey,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                ..._aprslocusEntries(s).entries.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(e.key, style: ts(11, c: C.slate)),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            textAlign: TextAlign.right,
                                            style: ts(
                                              11,
                                              c: C.ink,
                                              w: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14),
                        ],
                        // 轨迹预览
                        SoftCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.route_rounded,
                                    size: 16,
                                    color: C.slate,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    S.of(context).trackPoints(s.track.length),
                                    style: ts(12, c: C.slate, w: FontWeight.w600),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              SizedBox(
                                height: 90,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _TrackPainter(s.track, s.color),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // 速度 / 高度变化图表
                        if (s.telemetry.isNotEmpty) ...[
                          SizedBox(height: 14),
                          _trendChartCard(s),
                        ],
                        SizedBox(height: 14),
                        // 最近数据包
                        if (pkt.isNotEmpty) ...[
                          Text(
                            S.of(context).recentPackets,
                            style: ts(13, w: FontWeight.w600),
                          ),
                          SizedBox(height: 8),
                          ...pkt.map(
                            (p) => Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: C.bgSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              // 原始报文整条折行显示。详情面板正是给人逐字核对
                              // 报文的地方，省略号藏起来的恰好是要看的尾巴。
                              child: Text(
                                p.raw,
                                style: mono(10, c: C.slate),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 设备识别信息卡：识别到官方设备（或可显示目的呼号）时展示。
  /// 未识别返回 null（不占位）。
  Widget? _deviceCard(BuildContext context, Station s) {
    final dev = s.device;
    final toCall = (s.toCall ?? '').trim();
    final showCall = toCall.isNotEmpty &&
        toCall.toUpperCase() != 'APRS' &&
        toCall.toUpperCase() != 'BEACON';
    // APRSlocus 同款软件台站已有专属信息卡，不再重复展示目的呼号
    final isSelf = (s.aprslocus?.isNotEmpty ?? false);
    if (dev == null && (!showCall || isSelf)) return null;
    final name = s.deviceName;
    final clsKey = s.deviceClassKey;
    final clsLabel = clsKey == null ? '' : s.deviceClassLabel(context);
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.devices_rounded, size: 14, color: C.indigo),
              SizedBox(width: 6),
              Text(
                S.of(context).deviceInfoTitle,
                style: ts(12, c: C.indigo, w: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 10),
          if (showCall && !isSelf)
            ...[KV(S.of(context).deviceToCall, toCall, icon: Icons.tag_rounded), SizedBox(height: 8)],
          if (name != null) ...[KV(S.of(context).deviceModel, name, icon: Icons.router_rounded), SizedBox(height: 8)],
          if (clsLabel.isNotEmpty)
            KV(S.of(context).deviceClass, clsLabel, icon: Icons.category_rounded),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    final w = (MediaQuery.of(context).size.width - 64) / 4;
    return SizedBox(
      width: w.clamp(70.0, 110.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: C.blue),
              SizedBox(height: 3),
              Text(
                label,
                style: ts(10, c: C.slate, w: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// APRS.tv 查看：先弹底部面板让用户选入口，再交给系统浏览器。
  ///
  /// 两个入口不是同一件事，所以不直接跳：
  /// - `aprs.tv/info/<呼号>` —— 该台站的详情页
  /// - `aprs.tv/?call=<呼号>` —— 在地图上定位该台站
  ///
  /// 呼号用**完整呼号（含 SSID）**，与 aprs.fi 一致；APRS 服务需要靠 SSID
  /// 区分同一操作员的多个设备（如 `BG7ABC-9` 车载台 / `BG7ABC-7` 手持）。
  Future<void> _showAprsTvSheet(Station s) async {
    final loc = S.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          // 不能加 const：C.white 是 static 字段（非常量）
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 拖动指示条（与其他面板一致）
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.travel_explore_rounded,
                        size: 18,
                        color: C.blue,
                      ),
                      const SizedBox(width: 8),
                      Text(loc.aprsTv, style: T.h3),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          s.call,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(12, c: C.grey, w: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                _aprsTvOption(
                  ctx,
                  icon: Icons.article_rounded,
                  label: loc.aprsTvInfo,
                  url: 'https://aprs.tv/info/${s.call}',
                ),
                _aprsTvOption(
                  ctx,
                  icon: Icons.map_rounded,
                  label: loc.aprsTvMap,
                  url: 'https://aprs.tv/?call=${s.call}',
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// APRS.tv 面板里的一行：图标 + 名称 + 实际链接（便于核对）
  Widget _aprsTvOption(
    BuildContext sheetCtx, {
    required IconData icon,
    required String label,
    required String url,
  }) {
    return InkWell(
      onTap: () {
        // 先关面板再开外链：否则回来后仍停在这层面板上
        Navigator.pop(sheetCtx);
        _openUrl(url);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: C.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ts(13, w: FontWeight.w700)),
                  const SizedBox(height: 1),
                  // 去掉 https:// 前缀，避免长 URL 被挤掉关键部分
                  Text(
                    url.replaceFirst('https://', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(10, c: C.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 用系统浏览器打开外站查询链接（QRZ / aprs.fi / APRS.tv），失败提示
  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri);
    } catch (_) {
      _toast(S.of(context).linkOpenFailed);
    }
  }

  /// 打开本机奥维互动地图并定位到台站。
  ///
  /// 奥维需要先在「设置 → 高级 → Web 第三方接口」里开启，默认监听
  /// `127.0.0.1:57699`。连接失败时退回「复制坐标 + 明确提示」，而不是
  /// 让按钮看起来没反应。
  Future<void> _openOvital(Station s) async {
    final ok = await openInOvital(s.lat, s.lng);
    if (!mounted) return;
    if (ok) {
      _toast(S.of(context).ovitalOpened);
      return;
    }
    await Clipboard.setData(ClipboardData(text: s.posStr));
    if (!mounted) return;
    _toast(S.of(context).ovitalFallback);
  }

  Future<void> _openNavigation(Station s) async {
    // 高德使用 GCJ-02 坐标，APRS 是 WGS-84，需转换
    final (gLat, gLng) = Gcj.wgsToGcj(s.lat, s.lng);
    final name = Uri.encodeComponent(s.call);

    // 尝试启动一个 URI，成功返回 true
    Future<bool> tryLaunch(
      Uri uri, {
      LaunchMode mode = LaunchMode.externalApplication,
    }) async {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: mode);
          return true;
        }
        // 部分 ROM 忽略包可见性，直接尝试启动
        await launchUrl(uri, mode: mode);
        return true;
      } catch (_) {
        return false;
      }
    }

    // 1. 高德导航（androidamap scheme）
    final gaodeUri = Uri.parse(
      'androidamap://navi?sourceApplication=aprslocus'
      '&lat=${gLat.toStringAsFixed(6)}'
      '&lon=${gLng.toStringAsFixed(6)}'
      '&poiname=$name&style=2&dev=0',
    );
    if (await tryLaunch(gaodeUri)) return;
    // 1b. 高德路线规划（amapuri scheme 变体）
    final amapUri = Uri.parse(
      'amapuri://route/plan/?dname=$name'
      '&dlat=${gLat.toStringAsFixed(6)}'
      '&dlon=${gLng.toStringAsFixed(6)}&dev=0&t=0',
    );
    if (await tryLaunch(amapUri)) return;

    // 2. 系统地图
    final geoUri = Uri.parse(
      'geo:${s.lat},${s.lng}?q=${s.lat},${s.lng}($name)',
    );
    if (await tryLaunch(geoUri)) return;

    // 3. 兜底：浏览器 OpenStreetMap
    final osmUri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${s.lat}&mlon=${s.lng}#map=16/${s.lat}/${s.lng}',
    );
    if (await tryLaunch(osmUri)) {
      return;
    }
    _toast(S.of(context).navigationUnavailable);
  }

  /// 从台站备注推断 APRSlocus 信息（未走位置解析时兜底）
  Map<String, String> _aprslocusFromComment(Station s) {
    final map = <String, String>{S.of(context).software: 'APRSlocus'};
    final c = s.comment ?? '';
    final vm = RegExp(
      r'APRSLOCUS\s*v?(\d[\d.]*)',
      caseSensitive: false,
    ).firstMatch(c);
    if (vm != null) map[S.of(context).version] = 'v${vm.group(1)}';
    final pm = RegExp(
      r'APRSLOCUS\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
      caseSensitive: false,
    ).firstMatch(c);
    if (pm != null) {
      final raw = pm.group(1)!;
      map[S.of(context).platform] = raw.toLowerCase() == 'ios'
          ? 'iOS'
          : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
    final bm = RegExp(r'Bat:(\d+)%', caseSensitive: false).firstMatch(c);
    if (bm != null) map[S.of(context).phoneBattery] = '${bm.group(1)}%';
    // 高度/速度来自台站已解析字段（s.alt/s.speed 米、km/h）
    if (s.alt != null && s.alt! > 0) {
      map[S.of(context).altitude] = '${s.alt!.toStringAsFixed(0)}m';
    }
    if (s.speed != null && s.speed! > 0) {
      map[S.of(context).speed] = '${s.speed!.toStringAsFixed(0)}km/h';
    }
    return map;
  }

  /// APRSlocus 信息：优先用解析后的结构化数据，缺失时从备注推断
  Map<String, String> _aprslocusEntries(Station s) {
    if (s.aprslocus != null && s.aprslocus!.isNotEmpty) {
      return s.aprslocus!;
    }
    return _aprslocusFromComment(s);
  }

  /// 台站荣誉徽章行：呼号命中荣誉名单时展示，点击进入荣誉墙
  Widget _honorRow(String call) {
    return ValueListenableBuilder<int>(
      valueListenable: memberListVersion,
      builder: (context, _, _) {
        final honors = honorsOf(call);
        if (honors.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final h in honors)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => HonorWallPage(call,
                            symbol: null,
                            symbolTable: null,
                            showAchievements: false)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: h.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: h.color.withValues(alpha: 0.5)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(h.icon, size: 14, color: h.color),
                      const SizedBox(width: 5),
                      Text(h.labelOf(honorLangOf(context)),
                          style: TextStyle(
                              fontSize: 11,
                              color: h.color,
                              fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  /// 台站操作菜单：收藏 / 复制呼号 / 删除台站
  /// 「更多 → 分享台站」：选一个会话，把该台站的**坐标 + 呼号**作为一条位置
  /// 消息发过去（走既有的 [AppState.sendLocation]，与私聊里的「发送位置点」同一
  /// 套协议 —— APRS 位置点报文 + 呼号，接收端渲染成台站卡片）。
  Future<void> _shareStation(Station s) async {
    final st = widget.state;
    final loc = S.of(context);
    final partners = AppState.partnersOf(
        st.messages, st.chatGroups, st.stations)
      ..remove(s.call);
    if (!st.connected) {
      _toast(loc.chatNeedConnect);
      return;
    }
    final target = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 18,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          loc.shareStationPick,
                          style: ts(14, w: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                if (partners.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Text(loc.noConversations, style: ts(12, c: C.grey)),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final p in partners)
                          ListTile(
                            dense: true,
                            leading: Icon(Icons.person_rounded,
                                size: 18, color: C.blue),
                            title: Text(p, style: ts(13, w: FontWeight.w600)),
                            onTap: () => Navigator.pop(ctx, p),
                          ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (target == null || !mounted) return;
    if (st.sendLocation(target, s.lat, s.lng, asStation: s.call)) {
      _toast(loc.shareStationSent(s.call));
    } else {
      _toast(loc.needFixToSendLocation);
    }
  }

  Future<void> _onStationAction(String action, Station s) async {
    final st = widget.state;
    if (action == 'share') {
      await _shareStation(s);
      return;
    }
    if (action == 'fav') {
      st.toggleFavorite(s.call);
      if (!mounted) return;
      setState(() {});
      return;
    }
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: s.call));
      if (!mounted) return;
      _toast(S.of(context).callsignCopied);
      return;
    }
    if (action == 'sub') {
      final on = st.toggleStationSubscription(s.call);
      if (!mounted) return;
      setState(() {});
      _toast(on ? S.of(context).subsAdded(s.baseCall) : S.of(context).subsRemoved);
      return;
    }
    if (action != 'delete') return;
    // 先把文案与 messenger 取好，避免 await 之后再碰 context
    final loc = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.deleteStation, style: T.h2),
        content: Text(loc.deleteStationConfirm(s.call), style: ts(13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    st.removeContact(s.call);
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(loc.stationDeleted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 解析转发路径为跳段列表（可点击的真实中继台 vs 仅路径标识如 WIDE1-1）
  List<({String call, bool isClickable})> _pathHops(String path) {
    final hops = <({String call, bool isClickable})>[];
    for (final raw in path.split(',')) {
      var hop = raw.trim().replaceAll('*', '');
      if (hop.isEmpty) continue;
      // IGate 确认标识：qAR:BG7XYZ / qAo / qAX，只保留冒号前的 qXX 作为标识
      final qm = RegExp(r'^(q[A-Z]+)[:_-]').firstMatch(hop);
      final base0 = hop.split(':').first.split('-').first.toUpperCase();
      // 协议/路径标识（WIDE/TRACE/RELAY/TCPIP、qA 确认符、T2 节点、纯数字等）不可点击
      const skip = {
        'WIDE',
        'TRACE',
        'RELAY',
        'TCPIP',
        'APRS',
        'NOGATE',
        'SAT',
        'ARISS',
        'T2CS',
        'T2HUB',
        'T2PHX',
        'T2NZ',
        'T2EUROPE',
        'T2ANZ',
      };
      final isT2Node = base0.startsWith('T2');
      final isQConf = qm != null || base0.startsWith('QA');
      // 纯数字 / 单字符路径段也视为标识
      final isNumeric = RegExp(r'^\d+$').hasMatch(base0);
      final isClickable =
          !skip.contains(base0) &&
          !isT2Node &&
          !isQConf &&
          !isNumeric &&
          AppState.isValidCallsign(hop);
      hops.add((call: hop, isClickable: isClickable));
    }
    return hops;
  }

  /// 构建转发路径可视化（箭头串联，中继台可点击）
  List<Widget> _buildPathHops(List<({String call, bool isClickable})> hops) {
    final widgets = <Widget>[];
    for (var i = 0; i < hops.length; i++) {
      if (i > 0) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 12,
              color: C.greyLight,
            ),
          ),
        );
      }
      final hop = hops[i];
      if (hop.isClickable) {
        widgets.add(
          GestureDetector(
            onTap: () => _jumpToHop(hop.call),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: C.orange.withValues(alpha: 0.35)),
              ),
              child: Text(
                hop.call,
                style: ts(11, c: C.orange, w: FontWeight.w700),
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: C.greyBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              hop.call,
              style: ts(10, c: C.grey, w: FontWeight.w500),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  /// 点击路径中的中继台，跳转到该台站详情
  void _jumpToHop(String call) {
    final target = widget.state.stations
        .where((s) => s.call.toUpperCase() == call.toUpperCase())
        .firstOrNull;
    if (target == null) {
      _toast(S.of(context).stationNoData(call));
      return;
    }
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StationDetail(state: widget.state, station: target),
    );
  }

  /// 标准 APRS 守听频率卡片（AFRS / QSY）：频率、模式、音调/偏移、附加参数。
  ///
  /// 只显示**解析成功**的标准段（[OnAirInfo.decode]），普通备注不硬猜；
  /// 旧版 `OAF:` 标记也能解出来（兼容）。
  Widget _onAirCard(OnAirInfo air) {
    final l = S.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: C.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.green.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(Icons.radio_rounded, size: 16, color: C.green),
          const SizedBox(width: 8),
          Text(l.onAirFreq, style: ts(11, c: C.slate, w: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              air.label,
              style: ts(12, c: C.green, w: FontWeight.w700),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// PHG 卡片：一张橙色小卡，四项（功率 / 高度 / 增益 / 方向）各自带标签。
  Widget _phgCard(S l, ({int watts, int heightM, int gainDb, String dir}) phg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: C.orangeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.orange.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.bolt_rounded, size: 15, color: C.orange),
          const SizedBox(width: 6),
          Text(l.phgTitle,
              style: ts(12, c: C.orange, w: FontWeight.w800, ls: 0.3)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _phgCell(l.phgPower, '${phg.watts} W')),
          Expanded(child: _phgCell(l.phgHeight, '${phg.heightM} m')),
          Expanded(child: _phgCell(l.phgGain, '${phg.gainDb} dB')),
          Expanded(
            child: _phgCell(
              l.phgDirection,
              phg.dir == '360°' ? l.phgOmni : phg.dir,
            ),
          ),
        ]),
      ]),
    );
  }

  /// PHG 卡片里的一格：上面小标签、下面加粗数值。
  Widget _phgCell(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ts(9, c: C.slate, ls: 0.2)),
          const SizedBox(height: 2),
          Text(value,
              style: ts(13, c: C.orange, w: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      );

  Widget _metric(String label, String value, IconData icon, Color c) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: c, size: 18),
          SizedBox(height: 6),
          Text(
            value,
            style: ts(13, c: c, w: FontWeight.w700),
          ),
          Text(
            label,
            style: ts(9, c: C.grey, w: FontWeight.w600, ls: 0.8),
          ),
        ],
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final List<TrackPt> pts;
  final Color color;
  _TrackPainter(this.pts, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    final minLat = pts.map((p) => p.lat).reduce((a, b) => a < b ? a : b);
    final maxLat = pts.map((p) => p.lat).reduce((a, b) => a > b ? a : b);
    final minLng = pts.map((p) => p.lng).reduce((a, b) => a < b ? a : b);
    final maxLng = pts.map((p) => p.lng).reduce((a, b) => a > b ? a : b);
    final dLat = (maxLat - minLat).clamp(0.0001, 1.0);
    final dLng = (maxLng - minLng).clamp(0.0001, 1.0);

    Offset map(double lat, double lng) => Offset(
      (lng - minLng) / dLng * (size.width - 16) + 8,
      size.height - 8 - (lat - minLat) / dLat * (size.height - 16),
    );

    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    bool first = true;
    for (final p in pts) {
      final pos = map(p.lat, p.lng);
      if (first) {
        path.moveTo(pos.dx, pos.dy);
        first = false;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
    }
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      map(pts.first.lat, pts.first.lng),
      3,
      Paint()..color = C.greyLight,
    );
    canvas.drawCircle(
      map(pts.last.lat, pts.last.lng),
      4,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) => old.pts != pts;
}


/// 遥测图表数据点
class _TrendPt {
  final DateTime time;
  final double value;
  const _TrendPt(this.time, this.value);
}

/// 速度/高度变化折线图（自绘，无第三方依赖）
class _TrendPainter extends CustomPainter {
  final List<_TrendPt> data;
  final Color color;
  final bool fromZero;
  _TrendPainter({required this.data, required this.color, this.fromZero = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const padL = 34.0, padR = 8.0, padT = 8.0, padB = 16.0;
    final w = size.width, h = size.height;
    final plotW = w - padL - padR, plotH = h - padT - padB;
    if (plotW <= 0 || plotH <= 0) return;

    // 数值范围
    var minV = data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    var maxV = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    if (fromZero && minV > 0) minV = 0;
    var span = maxV - minV;
    if (span <= 0) span = maxV > 0 ? maxV * 0.5 : 1.0;
    final yMin = minV - span * 0.2;
    final yMax = maxV + span * 0.2;
    final t0 = data.first.time.millisecondsSinceEpoch;
    final t1 = data.last.time.millisecondsSinceEpoch;
    final tSpan = (t1 - t0) <= 0 ? 1.0 : (t1 - t0).toDouble();

    double x(DateTime t) =>
        (t.millisecondsSinceEpoch - t0) / tSpan * plotW + padL;
    double y(double v) => h - padB - (v - yMin) / (yMax - yMin) * plotH;

    // 网格 + Y 轴刻度（3 段）
    final gridPaint = Paint()
      ..color = C.border.withValues(alpha: 0.6)
      ..strokeWidth = 0.6;
    final labelStyle = ts(9, c: C.greyLight);
    for (var i = 0; i <= 3; i++) {
      final vy = yMin + (yMax - yMin) * i / 3;
      final yy = y(vy);
      canvas.drawLine(Offset(padL, yy), Offset(w - padR, yy), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: vy >= 100 ? vy.round().toString() : vy.toStringAsFixed(1),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padL - tp.width - 4, yy - tp.height / 2));
    }

    // 时间轴标签：起止 HH:mm
    String fmt(int ms) {
      final d = DateTime.fromMillisecondsSinceEpoch(ms);
      final hh = d.hour.toString().padLeft(2, '0');
      final mm = d.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    final leftLabel = TextPainter(
      text: TextSpan(text: fmt(t0), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    leftLabel.paint(canvas, Offset(padL, h - padB + 3));
    final rightLabel = TextPainter(
      text: TextSpan(text: fmt(t1), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    rightLabel.paint(canvas, Offset(w - padR - rightLabel.width, h - padB + 3));

    // 折线
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    bool first = true;
    for (final d in data) {
      final px = x(d.time), py = y(d.value);
      if (first) {
        path.moveTo(px, py);
        first = false;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, linePaint);

    // 渐变填充（线下方淡色）
    final fillPath = Path.from(path)
      ..lineTo(x(data.last.time), h - padB)
      ..lineTo(x(data.first.time), h - padB)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, padT, w, plotH)),
    );

    // 数据点（稀疏绘制，避免过密）
    final step = (data.length / 40).ceil().clamp(1, 5).toInt();
    final dot = Paint()..color = color;
    for (var i = 0; i < data.length; i += step) {
      canvas.drawCircle(Offset(x(data[i].time), y(data[i].value)), 1.6, dot);
    }
    // 最新值强调点
    final last = data.last;
    canvas.drawCircle(Offset(x(last.time), y(last.value)), 3.5, Paint()..color = color);
    canvas.drawCircle(
      Offset(x(last.time), y(last.value)),
      1.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.data != data || old.color != color || old.fromZero != fromZero;
}
