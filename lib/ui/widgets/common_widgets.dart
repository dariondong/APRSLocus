import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import '../theme/theme.dart';
import '../theme/symbol_images.dart';
import 'app_surface.dart';
import '../../model/station.dart';
import '../../model/log_entry.dart';
import '../../model/aprs_symbol_meta.dart';
import '../../domain/beacon/beacon_phase.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/repositories/beacon_repository.dart';
import '../../domain/repositories/device_links_repository.dart';
import '../../domain/repositories/power_save_repository.dart';
import '../../l10n/app_localizations.dart';
import '../presentation/symbol_presentation.dart';
import '../presentation/station_presentation.dart';
import 'common_widgets_view_model.dart';

typedef S = AppLocalizations;

String beaconSendMessage(S s, BeaconSendResult result) {
  final heartRate = result.heartRate;
  final attachment = heartRate == null ? null : s.beaconAttachedHr('$heartRate bpm');
  return switch (result.status) {
    BeaconSendStatus.waitingFix => s.beaconWaitingFix,
    BeaconSendStatus.consentRequired => s.beaconNeedConfirm,
    BeaconSendStatus.rejected => s.beaconSendRejected,
    BeaconSendStatus.recordedLocally => s.beaconRecordedLocally(result.grid),
    BeaconSendStatus.queued => attachment == null
        ? s.beaconQueuedForRadio(result.grid)
        : '${s.beaconQueuedForRadio(result.grid)} · $attachment',
    BeaconSendStatus.submitted => attachment == null
        ? s.positionBeacon(result.grid)
        : s.positionBeaconDetail(result.grid, attachment),
  };
}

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
  if (value == '静止') return s.locationStill;
  if (value == '网络定位（粗）') return s.locationCoarse;
  if (value == '佳明 LiveTrack') return s.locationGarmin;
  if (value == '外接 GPS（蓝牙）') return s.locationExtGps;
  if (value == '请授予定位权限…') return s.locationPermission;
  if (value == 'GPS 定位中…') return s.gpsLocating;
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
    if (v == DeviceSources.acn || (v == null && remote)) {
      label = s.packetSrcAcn;
      c = C.cyan;
    } else if (v == DeviceSources.tnc) {
      label = s.dataSourceTnc;
      c = C.orange;
    } else if (v == DeviceSources.audio) {
      label = s.dataSourceAudio;
      c = C.orange;
    } else if (v == DeviceSources.pkwdwpl) {
      label = 'WPL';
      c = C.orange;
    } else if (v == DeviceSources.acn) {
      label = s.packetSrcAcn;
      c = C.cyan;
    } else if (v == DeviceSources.aprsIs) {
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

class SymbolBadge extends StatelessWidget {
  final Station station;
  final double size;
  const SymbolBadge(this.station, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final c = station.color;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: c.withValues(alpha: 0.2)),
      ),
      child: AprsSymbolImage(
        station.symbol,
        station.symbolTable,
        size: size * 0.6,
        fallback: Icon(station.icon, color: c, size: size * 0.5),
      ),
    );
  }
}

class KV extends StatelessWidget {
  final String label, value;
  final IconData? icon;
  final Color? valueColor;
  const KV(this.label, this.value, {super.key, this.icon, this.valueColor});
  @override
  Widget build(BuildContext context) {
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

class LabelValueRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  final Widget? leading;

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
            ?leading,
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

  Widget _tip(String msg, Widget child) =>
      msg.trim().isEmpty ? child : Tooltip(message: msg, child: child);
}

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

class AudioLevelStrip extends StatelessWidget {
  final ValueListenable<double> level;

  final double height;

  const AudioLevelStrip({super.key, required this.level, this.height = 3});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: level,
      builder: (_, v, _) {
        final x = v.clamp(0.0, 1.0);
        final c = x >= 0.9 ? C.orange : C.cyan;
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: C.greyBg)),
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

bool showAudioLevel(DeviceLinksRepository st) =>
    st.audioOn && st.audio.connected;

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
  double _hold = 0;
  bool _auto = false;

  static const double _speed = 24;
  static const double _edgeHold = 1.4;
  static const double _touchHold = 4;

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

class ReportActions extends StatelessWidget {
  final BeaconRepository state;

  final bool onDark;

  final ReportActionsViewModel? viewModel;

  const ReportActions({
    super.key,
    required this.state,
    this.onDark = false,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<ReportActionsViewModel>.value(
        value: vm,
        child: _ReportActionsView(onDark: onDark),
      );
    }
    return ChangeNotifierProvider<ReportActionsViewModel>(
      key: ObjectKey(state),
      create: (_) => ReportActionsViewModel(beacon: state),
      child: _ReportActionsView(onDark: onDark),
    );
  }
}

class _ReportActionsView extends StatelessWidget {
  final bool onDark;

  const _ReportActionsView({required this.onDark});

  static const double _h = kChipControlHeight;
  static const double _icon = 12;
  static const double _font = 11;
  static const double _tagFont = 9.5;

  Future<void> _toggle(BuildContext context, ReportActionsViewModel state) async {
    final r = await state.toggleAutoReport();
    if (r == null || !context.mounted) return;
    final s = S.of(context);
    final msg = !r.on
        ? s.reportDisabledToast
        : (r.rfEnabled ? s.reportRfEnabledToast : s.reportEnabledToast);
    _toast(context, msg);
  }

  void _reportNow(BuildContext context, ReportActionsViewModel state) {
    final result = state.sendBeacon();
    _toast(context, beaconSendMessage(S.of(context), result));
  }

  void _startReporting(BuildContext context, ReportActionsViewModel state) {
    final s = S.of(context);
    state.beginReporting();
    _toast(context, s.reportEnabledToast);
  }

  static void _toast(BuildContext context, String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _segment(
    String label, {
    required bool active,
    required Color activeBg,
    required Color activeFg,
    required Color inactiveFg,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      height: _h - 4,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: active ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        boxShadow: active
            ? [
                BoxShadow(
                  color: activeBg.withValues(alpha: 0.32),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: ts(
          _tagFont,
          c: active ? activeFg : inactiveFg,
          w: active ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = context.watch<ReportActionsViewModel>();
    final on = state.beaconEnabled;

    final needsConfirm =
        state.connected && !state.beaconArmed && state.beaconEnabled;
    final ready = state.myPositionReportable;

    final inactiveFg =
        onDark ? Colors.white.withValues(alpha: 0.72) : C.slate;
    final toggle = Tooltip(
      message: s.reportToggleHint,
      child: Semantics(
        button: true,
        label: on ? s.reportAutoStop : s.reportAutoStart,
        child: ClickCursor(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggle(context, state),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: _h,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: onDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : C.greyBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: onDark
                      ? Colors.white.withValues(alpha: 0.20)
                      : C.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _segment(
                    s.reportTagAuto,
                    active: on,
                    activeBg: C.green,
                    activeFg: Colors.white,
                    inactiveFg: inactiveFg,
                  ),
                  _segment(
                    s.reportTagOnce,
                    active: !on,
                    activeBg: C.slate,
                    activeFg: C.white,
                    inactiveFg: inactiveFg,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final nowShadow = [
      BoxShadow(
        color: (onDark ? Colors.white : C.blue)
            .withValues(alpha: onDark ? 0.18 : 0.22),
        blurRadius: 6,
        offset: const Offset(0, 1),
      ),
    ];
    final nowDeco = onDark
        ? BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(999),
            boxShadow: nowShadow,
          )
        : BoxDecoration(
            color: C.blue,
            borderRadius: BorderRadius.circular(999),
            boxShadow: nowShadow,
          );
    final now = Tooltip(
      message: s.reportNow,
      child: Semantics(
        button: true,
        label: s.reportNow,
        child: ClickCursor(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _reportNow(context, state),
            child: Container(
              height: _h,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: nowDeco,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.send_rounded,
                    size: _icon,
                    color: onDark ? C.blue : Colors.white,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    s.reportNow,
                    style: ts(
                      _font,
                      c: onDark ? C.blue : Colors.white,
                      w: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final action = needsConfirm
        ? ClickCursor(
            child: FilledButton.icon(
              onPressed: () {
                if (!ready) {
                  _toast(context, s.beaconWaitingFix);
                  return;
                }
                _startReporting(context, state);
              },
              icon: Icon(
                ready ? Icons.send_rounded : Icons.location_searching_rounded,
                size: _icon,
              ),
              label: Text(
                ready ? s.reportStartNow : s.beaconWaitingFix,
                style: ts(
                  _font,
                  w: FontWeight.w800,
                  c: ready
                      ? Colors.white
                      : (onDark
                          ? Colors.white.withValues(alpha: 0.86)
                          : C.slate),
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: ready
                    ? C.green
                    : (onDark
                        ? Colors.white.withValues(alpha: 0.16)
                        : C.greyBg),
                foregroundColor: ready
                    ? Colors.white
                    : (onDark ? Colors.white : C.slate),
                disabledBackgroundColor: C.greyBg,
                disabledForegroundColor: C.slate,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                minimumSize: const Size(0, _h),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: const StadiumBorder(),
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

String beaconBarText(BuildContext context, BeaconRepository st) {
  final s = S.of(context);
  return switch (st.beaconPhase) {
    BeaconPhase.off => s.beaconOffChip,
    BeaconPhase.rfDisabled => s.beaconRfBeaconOff,
    BeaconPhase.needConfirm => s.beaconNeedConfirm,
    BeaconPhase.coarseFix => s.beaconCoarseFix,
    BeaconPhase.coarseForced => s.beaconCoarseForced(st.nextBeaconIn),
    BeaconPhase.garmin => s.beaconGarminNext(
        st.nextBeaconIn,
        st.myHr == null ? '--' : '${st.myHr}',
      ),
    BeaconPhase.spp => s.beaconSppNext(st.nextBeaconIn),
    BeaconPhase.imminent => s.beaconImminent,
    BeaconPhase.counting => s.beaconNextIn(st.nextBeaconIn),
    BeaconPhase.disconnected => s.beaconNotConnected,
    BeaconPhase.waitingFix => st.nextBeaconIn,
  };
}

Color beaconBarColor(BeaconRepository st) {
  if (!st.beaconEnabled) return C.slate;
  return switch (st.beaconPhase) {
    BeaconPhase.needConfirm => C.orange,
    BeaconPhase.coarseFix => C.orange,
    BeaconPhase.coarseForced => C.orange,
    BeaconPhase.garmin => C.red,
    _ => C.green,
  };
}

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
    final btn = ClickCursor(
      child: GestureDetector(
        onTap: onTap,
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

    canvas.drawCircle(
      Offset(cx, cy),
      46 * scale,
      Paint()..color = Colors.white,
    );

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

class HeadingCornerIndicator extends StatelessWidget {
  final double? course;

  final double radius;

  final double size;

  final double halfWidth;

  final double inset;

  final Color color;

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

  Path _tri(double apexR, double baseR, double hw) => Path()
    ..moveTo(0, -apexR)
    ..lineTo(-hw, -baseR)
    ..lineTo(hw, -baseR)
    ..close();

  @override
  void paint(Canvas canvas, Size canvasSize) {
    canvas.translate(canvasSize.width / 2, canvasSize.height / 2);
    final baseR = radius - inset;
    canvas.drawPath(
      _tri(radius + size, baseR, halfWidth),
      Paint()..color = color,
    );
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

class AprsSymbolImage extends StatelessWidget {
  final String symbol;
  final String symbolTable;
  final double size;
  final bool grayscale;
  final bool halo;
  final Widget? fallback;

  const AprsSymbolImage(
    this.symbol,
    this.symbolTable, {
    super.key,
    this.size = 20,
    this.grayscale = false,
    this.halo = false,
    this.fallback,
  });

  static const List<double> _grayscale = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final table = symbolTable.isEmpty ? '/' : symbolTable;
    final base = AprsSym.baseSlot(table, symbol);
    if (base < 0) {
      return fallback ?? Icon(aprsSymIcon(symbol), size: size);
    }
    final overlay = AprsSym.overlaySlot(table);
    return ListenableBuilder(
      listenable: AprsSymbolImages.updates,
      builder: (context, _) {
        final atlas = AprsSymbolImages.atlas();
        if (atlas == null) {
          return SizedBox(width: size, height: size);
        }
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _AprsSymbolAtlasPainter(
              atlas: atlas,
              baseSlot: base,
              overlaySlot: overlay,
              grayscale: grayscale,
              halo: halo,
            ),
          ),
        );
      },
    );
  }
}

class _AprsSymbolAtlasPainter extends CustomPainter {
  final ui.Image atlas;
  final int baseSlot;
  final int overlaySlot;
  final bool grayscale;
  final bool halo;

  const _AprsSymbolAtlasPainter({
    required this.atlas,
    required this.baseSlot,
    required this.overlaySlot,
    required this.grayscale,
    required this.halo,
  });

  static final Paint _normalPaint = Paint()
    ..filterQuality = FilterQuality.medium;
  static final Paint _grayPaint = Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = const ColorFilter.matrix(AprsSymbolImage._grayscale);

  @override
  void paint(Canvas canvas, Size size) {
    final dst = Offset.zero & size;
    if (halo) {
      final double r = (size.shortestSide * 0.14).clamp(1.2, 3.5).toDouble();
      final haloPaint = Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = const ColorFilter.mode(
          Color(0xE6101418),
          BlendMode.srcIn,
        )
        ..imageFilter = ui.ImageFilter.blur(sigmaX: r, sigmaY: r);
      canvas.drawImageRect(
        atlas,
        AprsSymbolImages.srcRect(baseSlot),
        dst,
        haloPaint,
      );
    }
    AprsSymbolImages.draw(
      canvas,
      atlas,
      baseSlot,
      overlaySlot,
      dst,
      grayscale ? _grayPaint : _normalPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AprsSymbolAtlasPainter old) =>
      !identical(old.atlas, atlas) ||
      old.baseSlot != baseSlot ||
      old.overlaySlot != overlaySlot ||
      old.grayscale != grayscale ||
      old.halo != halo;
}

class PowerSaveHint extends StatelessWidget {
  final bool dense;
  final PowerSaveViewModel? viewModel;

  const PowerSaveHint({super.key, this.dense = false, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<PowerSaveViewModel>.value(
        value: vm,
        child: _PowerSaveHintView(dense: dense),
      );
    }
    return ChangeNotifierProvider<PowerSaveViewModel>(
      create: (ctx) => PowerSaveViewModel(
        powerSave: ctx.read<PowerSaveRepository>(),
      ),
      child: _PowerSaveHintView(dense: dense),
    );
  }
}

class _PowerSaveHintView extends StatelessWidget {
  final bool dense;

  const _PowerSaveHintView({required this.dense});

  @override
  Widget build(BuildContext context) {
    final show = context.select<PowerSaveViewModel, bool>(
      (vm) => vm.state.showHint,
    );
    if (!show) {
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ClickCursor(
        child: GestureDetector(
          onTap: () => _showPowerSaveSheetWithVm(
            context,
            context.read<PowerSaveViewModel>(),
          ),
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
  }
}

void showPowerSaveSheet(BuildContext context, PowerSaveRepository state) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ChangeNotifierProvider<PowerSaveViewModel>(
      create: (_) => PowerSaveViewModel(powerSave: state),
      child: const _PowerSaveSheetBody(),
    ),
  );
}

void _showPowerSaveSheetWithVm(BuildContext context, PowerSaveViewModel vm) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ChangeNotifierProvider<PowerSaveViewModel>.value(
      value: vm,
      child: const _PowerSaveSheetBody(),
    ),
  );
}

class _PowerSaveSheetBody extends StatelessWidget {
  const _PowerSaveSheetBody();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<PowerSaveViewModel>();
    final st = vm.state;
    return MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.battery_saver_rounded,
                      size: 18, color: C.green),
                  const SizedBox(width: 8),
                  Text(s.powerSaveOn,
                      style: ts(16, w: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              Text(s.powerSaveTip, style: ts(12.5, c: C.slate, h: 1.5)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(s.powerSaveNotice, style: ts(13)),
                  ),
                  Switch(
                    value: st.powerSaveNotice,
                    activeThumbColor: C.green,
                    onChanged: vm.setPowerSaveNotice,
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
                    vm.setPowerSave(false);
                    Navigator.of(context).pop();
                  },
                  child: Text(s.powerSaveTurnOff),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(s.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
