import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio.dart';
import 'audio_page.dart';
import 'box_device_page.dart';
import 'ext_gps_device_page.dart';
import 'garmin_page.dart';
import 'hr_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import 'link_test_card.dart';
import 'pkwdwpl_device_page.dart';
import 'platform_caps.dart';
import 'rf_relay.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'tnc_device_page.dart';
import 'tnc_page.dart';
import 'widgets.dart';

/// ─── 设备页（概览）：数据来源 + 网关 + 链路状态 + 子页入口 ───
///
/// 页面组织原则：**按「使用者此刻要回答的问题」排序，高级内容折叠**。
///
///   ① 我现在用哪些来源？        → 数据来源（多选）
///   ② 我要不要当网关？          → 网关
///   ③ 现在通不通？             → 链路（每来源一行）
///   ④ 要改参数 / 排查 → 子页    → TNC 设备与参数 / 音频 / PKWDWPL
///   ⑤ 出问题了要证据            → 链路自检、日志（**折叠**）
///
/// 上一版把这些平铺在一页里，其中「自检结果」与「日志」两块**很高又不常看**，
/// 于是最常看的「通不通」被顶到需要滚动才能看到 —— 这就是「还是有点乱」的
/// 来源。折叠后默认一屏内能看到 ①②③ 与两个入口。
class DeviceOverviewPage extends StatefulWidget {
  final AppState state;
  final String? initialSection;
  const DeviceOverviewPage({super.key, required this.state, this.initialSection});

  @override
  State<DeviceOverviewPage> createState() => _DeviceOverviewPageState();
}

class _DeviceOverviewPageState extends State<DeviceOverviewPage> {
  bool _testOpen = false;
  bool _logOpen = false;
  bool _relayOpen = false;

  AppState get state => widget.state;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialSection == S.of(context).rfRelayTitle) _relayOpen = true;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsStateBuilder(
      state: state,
      builder: (context) => SettingsPageShell(
        guideId: 'device',
        title: s.deviceOverviewTitle,
        // 页副标题「数据来源、链路状态与自检」只是把这页有几块念了一遍 ——
        // 用户说「设备页太多小字了」，这类描述结构的小字先删。
        icon: Icons.devices_other_rounded,
        color: C.indigo,
        initialSection: widget.initialSection,
        sections: [
          s.igateTitle,
          s.rfRelayTitle,
          s.deviceCurrentLink,
          s.deviceEntries,
          s.diagTitle,
          s.deviceLogTitle,
        ],
        body: Column(children: [
          // 数据来源（多选 + 发射来源）
          DataSourceCard(
            state: state,
            extra: s.dataSourceSwitchHint,
          ),
          const SizedBox(height: 16),
          // ① 网关
          _igateCard(context, s),
          const SizedBox(height: 16),
          _rfCard(s),
          const SizedBox(height: 16),
          // ② 每条链路的状态（只读结论，避免在概览页误改参数）
          _linksCard(context, s),
          const SizedBox(height: 16),
          // ③ 子页入口
          _entriesCard(context, s),
          const SizedBox(height: 16),
          // ④ 自检（折叠：结果很长，但排查时最有用）
          SettingsFold(
            title: s.diagTitle,
            subtitle: s.diagSubtitle,
            icon: Icons.health_and_safety_rounded,
            color: C.cyan,
            open: _testOpen,
            onToggle: () => setState(() => _testOpen = !_testOpen),
            children: [
              // showHeader: false —— 外层 SettingsFold 已经画过「链路自检」
              // 的标题与副标题，卡片再画一遍就会出现两遍相同元素。
              LinkTestCard(
                state: state,
                source: state.audioOn && !state.tncOn
                    ? LinkTestSource.audio
                    : LinkTestSource.tnc,
                showHeader: false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ⑥ 日志（折叠：平时不需要看，出问题才展开）
          SettingsFold(
            title: s.deviceLogTitle,
            subtitle: s.deviceLogDesc,
            icon: Icons.receipt_long_rounded,
            color: C.slate,
            open: _logOpen,
            onToggle: () => setState(() => _logOpen = !_logOpen),
            children: [_logBody(context, s)],
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  /// 网关「为什么没在转递」的界面文案（空串 = 条件齐了）
  String _igateIdleText(S s) {
    switch (state.igateIdleReason) {
      case 'no-rf-source':
        return s.igateNeedRf;
      case 'rf-down':
        return s.igateRfDown;
      case 'is-down':
        return s.igateIsDown;
      case 'is-unverified':
        return 'APRS-IS: unverified';
      case 'consent-required':
        return 'iGate: consent required';
      case 'all-rejected':
        return s.igateAllRejected;
      default:
        return '';
    }
  }

  /// ② 网关（iGate）
  Widget _igateCard(BuildContext context, S s) {
    return SettingsSectionCard(
      title: s.igateTitle,
      subtitle: s.igateSubtitle,
      icon: Icons.hub_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          s.igateEnable,
          value: state.igateEnabled,
          color: C.purple,
          onChanged: state.setIgateEnabled,
        ),
        // 原来这里还有一段两行的长说明（同样的意思副标题已经说过一遍）。
        // 真正缺条件时下面那条橙色提示会指名道姓缺什么，不必常驻一条。
        // 启用前置条件没满足时**明确说缺什么**，而不是静默不工作。
        // 四种情形由 AppState.igateIdleReason 统一判定（勾没勾、连没连、
        // 是不是全被环路防护拒收），这里只负责把它翻成人话。
        if (_igateIdleText(s).isNotEmpty)
          SettingsHint(_igateIdleText(s), color: C.orange),
        if (state.igateEnabled && state.igateLastRfReject.isNotEmpty)
          SettingsHint('RF → IS: ${state.igateLastRfReject}', color: C.orange),
        if (state.igateTwoWay && state.igateLastReject.isNotEmpty)
          SettingsHint('IS → RF: ${state.igateLastReject}', color: C.orange),
        if (state.igateEnabled) ...[
          SettingsSwitch(
            s.igateTwoWay,
            value: state.igateTwoWay,
            color: C.orange,
            onChanged: state.setIgateTwoWay,
          ),
          SettingsHint(s.igateTwoWayHint, color: C.orange),
          // 本机呼号的包该不该上传：电台自己的信标可能只能经这条蓝牙
          // 链路出去，而 own-packet 规则会把它们全挡在互联网之外 ——
          // 这正是「别人的包能上传、电台自己的包上传不了」的软件成因。
          SettingsSwitch(
            s.igateAllowOwn,
            value: state.igateAllowOwn,
            color: C.purple,
            onChanged: state.setIgateAllowOwn,
          ),
          SettingsHint(s.igateAllowOwnHint),
          // 条件全齐、射频却一条都没收到 —— 这最容易被当成「网关坏了」，
          // 而它其实与网关无关：报文根本没进到应用里。先把责任划清，
          // 用户才不会在网关的开关上反复折腾。
          if (state.igateActive && state.igateRfSeen == 0)
            SettingsHint(s.igateNoRfTraffic, color: C.orange),
          // 先给「射频到底收到了没有」。统计全是 0 时，这一行立刻把
          // 「射频没流量」与「收到了但没转递」分开 —— 否则只有一串 0。
          SettingsRow2(
            s.igateStatRfSeen,
            '${state.igateRfSeen}',
            valueColor: state.igateRfSeen > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatToIs, '${state.igateGated}',
              valueColor: state.igateGated > 0 ? C.green : C.grey),
          SettingsRow2(
            s.igateStatToRf,
            '${state.igateToRf}',
            valueColor: state.igateToRf > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatDup, '${state.igateDupDropped}'),
          // 环路防护拒收的数原先只在日志里（还得按节流才看得见），
          // 如果它一直在涨，那「已转递 = 0」是有原因的，得让人看见
          SettingsRow2(s.igateStatBlocked, '${state.igateBlocked}'),
          // 被 own-packet 挡下的条数。它涨而「已转递」不涨，就直接说明
          // 包已经收到、只是被呼号规则拦了 —— 与「电台没回传」是两回事。
          SettingsRow2(
            s.igateStatOwn,
            '${state.igateOwnDropped}',
            valueColor: state.igateOwnDropped > 0 ? C.orange : C.grey,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(children: [
              TextButton.icon(
                onPressed: state.resetIgateStats,
                icon: const Icon(Icons.restart_alt_rounded, size: 15),
                label: Text(s.igateResetStats, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
            ]),
          ),
        ],
      ],
    );
  }

  /// ③ 链路状态：每一行就是一条链路，不会混淆
  Widget _linksCard(BuildContext context, S s) {
    final rows = <Widget>[];
    for (final src in [
      AppState.srcAprsIs,
      AppState.srcAcn,
      AppState.srcTnc,
      AppState.srcK10,
      AppState.srcAudio,
      AppState.srcPkwdwpl,
      AppState.srcNmeaGps,
    ]) {
      // K10 不在 enabledSources（它不能发射），但连接后同样要出现在链路摘要里。
      if (src == AppState.srcK10) {
        if (!state.k10On && !state.k10.connected) continue;
      } else if (!state.enabledSources.contains(src)) {
        continue;
      }
      final up = state.isUp(src);
      final isTx = state.posTxHas(src) || state.dataSourceMsg == src;
      final isIcom = src == AppState.srcAudio &&
          state.audio.config.source == AudioSource.icomLan;
      final radioModel = state.audio.config.icomLan.model;
      final name = switch (src) {
        AppState.srcAprsIs => s.dataSourceAprsIs,
        AppState.srcAcn => s.acnCardTitle,
        AppState.srcTnc => s.dataSourceTnc,
        AppState.srcK10 => s.k10DeviceTitle,
        AppState.srcAudio =>
          isIcom ? 'WLAN 电台（${radioModel.id}）' : s.dataSourceAudio,
        AppState.srcPkwdwpl => s.dataSourcePkwdwpl,
        _ => s.dataSourceNmeaGps,
      };
      final detail = switch (src) {
        AppState.srcAprsIs => '${state.aprs.server}:${state.aprs.port}',
        AppState.srcAcn => '${state.acnServer}:${state.acnPort}',
        AppState.srcTnc => state.tnc.device?.label ?? s.tncNotBound,
        AppState.srcK10 => state.k10.device?.label ?? s.tncNotBound,
        AppState.srcPkwdwpl =>
          state.pkwdwpl.device?.label ?? s.tncNotBound,
        AppState.srcNmeaGps =>
          state.nmeaGps.device?.label ?? s.tncNotBound,
        _ => isIcom
            ? (state.audio.config.icomLan.host.isNotEmpty
                ? '${radioModel.displayName} · ${state.audio.config.icomLan.host}:${state.audio.config.icomLan.controlPort}'
                : 'WLAN 电台（${radioModel.id}）')
            : '${state.audio.config.afsk.sampleRate} Hz · ${state.audio.backendName}',
      };
      final stats = switch (src) {
        AppState.srcAprsIs => s.notifRx('${state.packetsRx}'),
        AppState.srcAcn => s.notifRx('${state.acnRx}'),
        AppState.srcTnc => s.tncStats(
            '${state.tnc.rxFrames}', '${state.tnc.txFrames}'),
        AppState.srcK10 => '${s.k10Frames} ${state.k10.rxFrames}',
        AppState.srcPkwdwpl => s.pkwdwplStats('${state.pkwdwpl.rxFrames}'),
        AppState.srcNmeaGps => s.extGpsStats('${state.nmeaGps.fixes}'),
        _ => s.tncStats(
            '${state.audio.rxFrames}', '${state.audio.txFrames}'),
      };
      // 只读链路额外标一下：否则「只有收没有发」看着像统计坏了
      final badge = (src == AppState.srcPkwdwpl ||
              src == AppState.srcNmeaGps ||
              (src == AppState.srcK10 && !state.k10GlobalTxReady && !state.k10ForwardArmed))
          ? ' · ${s.pkwdwplRxOnly}'
          : (isTx ? ' · ${s.dataSourceTxBadge}' : '');
      rows.add(SettingsRow2(
        '$name$badge',
        '$detail  ${up ? '· $stats' : ''}',
        valueColor: up ? C.green : C.slate,
      ));
    }
    // 「会不会真的发射」是射频来源最关键的一条
    if (state.usingRf) {
      rows.add(SettingsRow2(
        s.kissRfBeacon,
        state.rfBeaconEnabled ? s.tncSwitchOn : s.tncSwitchOff,
        valueColor: state.rfBeaconEnabled ? C.green : C.grey,
      ));
    }
    return SettingsSectionCard(
      title: s.deviceCurrentLink,
      // 「只读摘要 · 改参数请进对应子页」是讲这页怎么用的小字，删。
      icon: Icons.sensors_rounded,
      color: C.green,
      children: rows,
    );
  }

  Widget _rfCard(S s) => SettingsFold(
    title: s.rfRelayTitle,
    icon: Icons.cell_tower_rounded,
    color: C.cyan,
    open: _relayOpen,
    onToggle: () => setState(() => _relayOpen = !_relayOpen),
    children: [
      SettingsHint(s.rfRelayHint),
      if (!state.rfRelayReady) SettingsHint(s.igateRfDown, color: C.orange),
      if (state.rfRelaySource == AppState.srcK10) SettingsHint(s.rfK10Hint),
      SettingsChoice<String>(
        s.txChannel,
        value: state.rfRelaySource,
        options: const [AppState.srcTnc, AppState.srcAudio, AppState.srcK10],
        labelOf: (source) => switch (source) {
          AppState.srcTnc => s.dataSourceTnc,
          AppState.srcAudio => s.dataSourceAudio,
          _ => s.k10DeviceTitle,
        },
        onChanged: state.setRfRelaySource,
      ),
      SettingsSwitch(s.k10RfDigi, value: state.rfDigipeater,
          onChanged: (enabled) async {
        // RF→RF 中继会替别人发射，属于有法规责任的动作：开之前先确认一次。
        if (enabled) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(s.rfDigiConfirmTitle),
              content: Text(s.rfDigiConfirmBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(s.confirm),
                ),
              ],
            ),
          );
          if (ok != true || !mounted) return;
        }
        state.setRfOptions(digi: enabled);
      }),
      if (state.rfDigipeater) ...[
        SettingsChoice<int>(s.k10RfWideLimit,
          value: state.rfWideLimit,
          options: const [1, 2, 3, 4, 5, 6, 7],
          labelOf: (limit) => limit == 1 ? 'WIDE1-1' : 'WIDE1–WIDE$limit',
          onChanged: (limit) => state.setRfOptions(wideLimit: limit)),
        SettingsHint(s.k10RfWideHint),
      ],
      SettingsHint(s.igateTwoWayHint),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: TextFormField(
          key: ValueKey(state.rfRelaySource),
          initialValue: state.rfForwardCalls.join(', '),
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: s.k10RfAllowlist,
            hintText: s.rfForwardCallsHint,
          ),
          onFieldSubmitted: (value) => state.setRfOptions(calls: value
              .toUpperCase()
              .split(',')
              .map((call) => call.trim())
              .where(RfRelay.validCall)
              .toSet()),
        ),
      ),
      if (state.rfForwardCalls.isNotEmpty)
        SettingsHint(state.rfForwardCalls.join(', ')),
      SettingsSwitch(s.kissAutoAck, value: state.rfAutoAck,
          onChanged: (enabled) => state.setRfOptions(ack: enabled)),
      SettingsSwitch(s.k10RfBeaconFeedback, value: state.rfFeedbackEnabled,
          onChanged: (enabled) => state.setRfOptions(feedback: enabled)),
      if (state.rfFeedback != RfStatus.idle)
        SettingsHint(state.rfFeedbackText(s)),
      if (state.rfMessageFeedback != RfStatus.idle)
        SettingsHint(state.rfMessageFeedbackText(s)),
      if (state.rfRelayStatus != RfStatus.idle)
        SettingsHint(state.rfRelayStatusText(s)),
      // Stable technical reason codes, also useful in non-Chinese locales.
      if (state.rfRelaySource == AppState.srcK10)
        SettingsHint('AX.25: ${state.k10.rxNativeFrames} · TNC2: ${state.k10.rxTextFrames} · 128B drop: ${state.k10.rxTruncatedFrames} · ACK queue: ${state.pendingK10AckCount} / TX queue: ${state.pendingK10TxCount}'),
      if (state.rfRelayLastDecision.isNotEmpty)
        SettingsHint('RF: ${state.rfRelayLastDecision}'),
      if (state.rfRelayCounts.isNotEmpty)
        SettingsHint(state.rfRelayCounts.entries
            .map((e) => '${e.key}=${e.value}').join(' · ')),
    ],
  );

  /// ③ 子页入口
  Widget _entriesCard(BuildContext context, S s) {
    return SettingsSectionCard(
      title: s.deviceEntries,
      // 「每条链路一个子页，各管各的参数」同上：下面五行的标题已经说明了。
      icon: Icons.tune_rounded,
      color: C.cyan,
      children: [
        _entry(
          context,
          icon: Icons.bluetooth_rounded,
          color: C.indigo,
          title: s.tncDeviceTitle,
          desc: s.tncDeviceDesc,
          page: TncDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        // 泉盛 UV-K10 Pro 是**只读 APRS 接收端**，不是 TNC：
        // 单独一页，避免用户去 TNC 页找 KISS 配置。
        _entry(
          context,
          icon: Icons.radio_rounded,
          color: C.orange,
          title: s.k10DeviceTitle,
          desc: state.k10.connected
              ? '${s.connected} · ${s.k10Frames} ${state.k10.rxFrames}'
              : (state.k10On ? s.k10WaitingDesc : s.k10DeviceDesc),
          page: K10DevicePage(state: state),
          disabled: !k10PlatformSupported,
          disabledReason: s.k10Unsupported,
        ),
        _entry(
          context,
          icon: Icons.wifi_tethering_rounded,
          color: C.cyan,
          title: s.icomLanTitle,
          desc: state.audio.config.source == AudioSource.icomLan
              ? icomPhaseLabel(
                  s,
                  state.audio.icomLanLink?.phaseLabel ??
                      (state.audio.connected
                          ? s.connected
                          : s.disconnected))
              : s.icomTitleSubtitle,
          page: Ic705DevicePage(state: state),
        ),
        _entry(
          context,
          icon: Icons.graphic_eq_rounded,
          color: C.cyan,
          title: s.audioSettings,
          desc: s.audioSettingsSubtitle,
          page: AudioSettingsPage(state: state),
        ),
        _entry(
          context,
          icon: Icons.route_rounded,
          color: C.green,
          title: s.pkwdwplDeviceTitle,
          desc: s.pkwdwplDeviceDesc,
          page: PkwdwplDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        // 外接 GPS 模块：同样是一条「设备链路」（扫设备 / 绑定 / 连接），
        // 只是它供的是本机位置。放在这里而不是只藏在数据来源卡里 ——
        // 用户找「设备」时应该一眼看到它。
        _entry(
          context,
          icon: Icons.gps_fixed_rounded,
          color: C.blue,
          title: s.extGpsDeviceTitle,
          desc: s.extGpsDeviceDesc,
          page: ExtGpsDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        // APRSlocus 小盒子（APRSlocusBOX）：它**不是报文来源** —— 盒子自己
        // 就上 APRS-IS、自己组报文，本应用再收一遍只会与 APRS-IS/TNC 重复。
        // 它对手机的意义是「一台要用手机管的设备」：改配置、喂位置、发信标。
        // 所以它只出现在这里，不进「数据来源」多选。
        _entry(
          context,
          icon: Icons.developer_board_rounded,
          color: C.indigo,
          title: s.boxDeviceTitle,
          desc: state.box.config.enabled
              ? '${state.box.connected ? s.connected : s.disconnected}'
                  '${state.box.connected ? ' · ${state.box.device?.name ?? ''}' : ''}'
              : s.boxDeviceDesc,
          page: BoxDevicePage(state: state),
        ),
        // 心率带与佳明 LiveTrack：它们**不是报文链路**（不参与收发报文），
        // 而是「自己位置/心率的来源」，所以放在「设备」这一页的子页入口里，
        // 与上面三条链路并列 —— 而不是塞进信标设置页（用户原话：
        // 「应该把这些链接放在设置设备列表里面，而不是…信标」）。
        _entry(
          context,
          icon: Icons.favorite_rounded,
          color: C.red,
          title: s.hrCardTitle,
          desc: s.hrCardSubtitle,
          page: HrDevicePage(state: state),
          disabled: !bleHrPlatformSupported,
          disabledReason: s.hrNotSupported,
        ),
        _entry(
          context,
          icon: Icons.watch_rounded,
          color: C.green,
          title: s.garminCardTitle,
          desc: s.garminCardSubtitle,
          page: GarminTrackPage(state: state),
        ),
      ],
    );
  }

  Widget _entry(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required Widget page,
    bool disabled = false,
    String? disabledReason,
  }) {
    // 平台不支持（如 iOS 没有 TNC/音频/心率原生通道）：置灰、不可进，
    // 副标题改为「为什么不可用」，而不是点进去才发现是空的。
    final sub = disabled ? (disabledReason ?? desc) : desc;
    return InkWell(
      onTap: disabled
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => page)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: disabled
                  ? C.greyBg
                  : color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon,
                size: 17, color: disabled ? C.greyLight : color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ts(13,
                        w: FontWeight.w700,
                        c: disabled ? C.greyLight : C.ink)),
                const SizedBox(height: 2),
                Text(sub,
                    style: ts(11, c: disabled ? C.orange : C.grey),
                    maxLines: disabled ? 2 : 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Icon(
              disabled
                  ? Icons.lock_outline
                  : Icons.chevron_right_rounded,
              size: 18,
              color: C.greyLight),
        ]),
      ),
    );
  }

  /// ⑥ 日志正文（TNC / 音频 / APRS-IS 三段，按当前启用的来源显示）
  Widget _logBody(BuildContext context, S s) {
    // 多选时可能同时在用两条链路，日志必须能分开看 —— 混在一起会把
    // 「收不到」的排查彻底变成猜谜
    // 两类日志的形态不同：AppState 是结构化 LogEntry（便于筛选/本地化级别），
    // 链路层是纯文本（原生侧只给字符串）。这里统一转成可显示的行。
    final sections = <(String, List<String>)>[];
    if (state.aprsIsOn) {
      sections.add((
        s.dataSourceAprsIs,
        state.logs.map((e) => '${e.source} ${e.message}').toList(),
      ));
    }
    if (state.tncOn) sections.add((s.dataSourceTnc, state.tnc.logs));
    if (state.audioOn) sections.add((s.dataSourceAudio, state.audio.logs));
    if (state.pkwdwplOn) {
      sections.add((s.dataSourcePkwdwpl, state.pkwdwpl.logs));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, logs) in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Row(children: [
              Text(name, style: ts(11, c: C.slate, w: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(
                onPressed: () =>
                    Clipboard.setData(ClipboardData(text: logs.join('\n'))),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(s.copyAllLogs, style: ts(11)),
                style: TextButton.styleFrom(
                  foregroundColor: C.slate,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 30),
                ),
              ),
            ]),
          ),
          if (logs.isEmpty)
            SettingsHint(s.tncLogEmpty)
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in logs.take(20))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        l,
                        style: ts(10, c: C.slate, h: 1.35)
                            .copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
