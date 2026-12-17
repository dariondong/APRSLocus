import 'package:flutter/material.dart';

import '../../../data/devices/k10/k10_aprs_cps.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../../model/aprs_message.dart';
import '../../widgets/settings_widgets.dart';
import 'package:provider/provider.dart';

import '../../../app/device_pages.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/device/k10_work_mode.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

String k10BlockerLabel(S s, String blocker) => switch (blocker) {
  'link' => s.rfBlockLink,
  'read-config' => s.rfBlockNoSnapshot,
  'firmware' => s.rfBlockFirmware,
  'stale' => s.rfBlockStale,
  'native-interval-0' => s.rfBlockInterval,
  'callsign-ssid' => s.rfBlockCall,
  'preamble' => s.k10GuidePreamble,
  'native-auto-reply-off' => s.k10GuideNativeReply,
  'aprs-header' => s.k10GuideHeader,
  'tx-uncertain' => s.rfBlockUncertain,
  'blocked' => s.k10GuideUnavailable,
  'cps-busy' => s.k10AprsWorking,
  _ => s.k10GuideUnavailable,
};

String k10MessageStatus(S s, AprsMsg message) => message.acked
    ? s.k10SmsAck
    : switch (message.k10Tx) {
        K10MessageTx.queued => s.k10SmsQueued,
        K10MessageTx.accepted => s.k10RfTxAccepted,
        K10MessageTx.unconfirmed || null => s.k10RfTxUnconfirmed,
      };

class K10GuidePage extends StatefulWidget {
  const K10GuidePage({
    super.key,
    this.fromMessages = false,
    this.messagesBuilder,
  });

  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;

  @override
  State<K10GuidePage> createState() => _K10GuidePageState();
}

class _K10GuidePageState extends State<K10GuidePage> {
  bool _reading = false;
  String? _error;
  late final K10UsageRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = context.read<K10UsageRepository>();
  }

  Future<void> _readRadio(S s) async {
    setState(() {
      _reading = true;
      _error = null;
    });
    try {
      await _repo.k10.aprsSettings.read();
    } on K10AprsFailure catch (failure) {
      _error = switch (failure) {
        K10AprsFailure.busy => s.k10AprsWorking,
        K10AprsFailure.disconnected => s.k10AprsConnect,
        K10AprsFailure.protected => s.k10AprsProtected,
        K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
        _ => s.k10AprsCommError,
      };
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = _repo;
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final link = st.k10;
        final snapshot = link.aprsSettings.lastSnapshot;
        final radioCall = snapshot?.config.value(K10AprsField.localCall) ?? '';
        final ssid = snapshot?.config.value(K10AprsField.localSsid);
        final radioIdentity = ssid == null || ssid == '0'
            ? radioCall
            : '$radioCall-$ssid';
        final blockers = st.k10PresetBlockers(K10WorkMode.bluetoothTnc);
        final ready = st.dataSourceMsg == DeviceSources.k10 && st.msgLinkUp;
        final messagesBuilder = widget.messagesBuilder;
        return SettingsPageShell(
          title: s.k10GuideTitle,
          icon: Icons.help_outline_rounded,
          color: C.blue,
          body: Column(
            children: [
              SettingsSectionCard(
                title: s.k10GuideConnect,
                icon: Icons.bluetooth_rounded,
                color: C.blue,
                children: [
                  SettingsHint(
                    link.receivingAprs
                        ? s.connected
                        : (link.usingUsb
                              ? s.k10UsbHint
                              : s.k10GuideConnectHint),
                  ),
                  if (!link.receivingAprs && !widget.fromMessages)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(s.k10DeviceTitle),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SettingsSectionCard(
                title: s.k10GuidePrepare,
                icon: Icons.tune_rounded,
                color: C.blue,
                children: [
                  if (!ready && snapshot == null)
                    SettingsHint(s.k10GuideReadHint),
                  if (!ready)
                    for (final blocker in blockers)
                      SettingsHint(
                        k10BlockerLabel(s, blocker),
                        color: C.orange,
                      ),
                  if (snapshot != null)
                    SettingsRow2(
                      s.k10GuideCallCompare,
                      '${st.myFullCall} / $radioIdentity',
                    ),
                  if (_error case final error?)
                    SettingsHint(error, color: C.orange),
                  if (!ready && (link.receivingAprs || snapshot != null))
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (link.receivingAprs && !ready)
                            OutlinedButton.icon(
                              icon: const Icon(Icons.download_rounded),
                              label: Text(
                                _reading ? s.k10AprsWorking : s.k10AprsRead,
                              ),
                              onPressed: _reading || link.aprsSettings.busy
                                  ? null
                                  : () => _readRadio(s),
                            ),
                          if (snapshot != null && !ready)
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: buildK10AprsSettingsPage,
                                ),
                              ),
                              child: Text(s.k10AprsSettings),
                            ),
                        ],
                      ),
                    ),
                  SettingsHint(ready ? s.k10SmsReady : s.k10GuideEnableHint),
                  if (!ready)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: FilledButton(
                        onPressed: blockers.isEmpty && !_reading
                            ? () => st.useK10ForMessages()
                            : null,
                        child: Text(s.k10SmsEnable),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SettingsSectionCard(
                title: s.k10GuideTest,
                icon: Icons.chat_bubble_outline_rounded,
                color: C.blue,
                children: [
                  SettingsHint(s.k10GuideTestHint),
                  if (ready && (widget.fromMessages || messagesBuilder != null))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: FilledButton.icon(
                        icon: const Icon(Icons.forum_outlined),
                        label: Text(s.message),
                        onPressed: () {
                          if (widget.fromMessages) {
                            Navigator.of(context).pop();
                          } else if (messagesBuilder != null) {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(builder: messagesBuilder),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class K10TopologyPage extends StatelessWidget {
  const K10TopologyPage({super.key});

  Widget _node(IconData icon, String title, String detail, Color color) =>
      Container(
        constraints: const BoxConstraints(minWidth: 128, minHeight: 112),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.surfaceFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: .45)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: ts(14, w: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: ts(12, c: C.slate),
            ),
          ],
        ),
      );

  Widget _edge(
    bool horizontal,
    bool ready, {
    required int? sent,
    required int received,
  }) {
    Widget arrow(IconData icon, int count, Color color) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Icon(
        icon,
        key: ValueKey(count),
        size: 19,
        color: ready ? color : C.grey,
      ),
    );
    return SizedBox(
      width: horizontal ? 44 : null,
      height: horizontal ? null : 38,
      child: Center(
        child: Flex(
          direction: horizontal ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sent != null)
              arrow(
                horizontal
                    ? Icons.arrow_forward_rounded
                    : Icons.arrow_downward_rounded,
                sent,
                C.blue,
              ),
            arrow(
              horizontal
                  ? Icons.arrow_back_rounded
                  : Icons.arrow_upward_rounded,
              received,
              C.green,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = context.read<K10UsageRepository>();
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final link = state.k10;
        final cps = link.aprsSettings;
        final ble = link.receivingAprs;
        final active =
            state.dataSourceMsg == DeviceSources.k10 && state.msgLinkUp;
        final message = state.messages
            .where((m) => m.k10Tx != null)
            .firstOrNull;
        final now = MaterialLocalizations.of(context);
        final lastRx = link.lastRxAt;
        final queue = cps.pendingTxCount;
        final txStatus = cps.transmitting
            ? s.k10TopoSubmitting
            : (queue > 0
                  ? s.k10SmsQueued
                  : (active ? s.k10SmsReady : s.k10SmsSetupHint));
        final connection = link.connecting
            ? s.connecting
            : link.usingUsb
            ? s.k10TopoUsb
            : (ble ? s.k10TopoBle : s.disconnected);
        final gate =
            state.igateEnabled && state.rfRelaySource == DeviceSources.k10;
        return SettingsPageShell(
          title: s.k10TopoTitle,
          icon: Icons.account_tree_outlined,
          color: C.blue,
          body: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= (gate ? 760 : 620);
                  final nodes = [
                    if (gate)
                      _node(
                        Icons.cloud_outlined,
                        'APRS-IS · iGate',
                        state.igateActive ? s.connected : s.disconnected,
                        state.igateActive ? C.green : C.grey,
                      ),
                    _node(
                      Icons.devices_rounded,
                      'APRSLocus',
                      active
                          ? s.k10SmsRoute
                          : (ble ? s.k10TopoReceiving : connection),
                      C.blue,
                    ),
                    _node(
                      Icons.radio_rounded,
                      'UV-K10 Pro',
                      connection,
                      link.connected ? C.green : C.grey,
                    ),
                    _node(
                      Icons.settings_input_antenna_rounded,
                      s.k10TopoRf,
                      ble
                          ? s.k10TopoReceiving
                          : (link.usingUsb ? s.k10TopoUsb : s.disconnected),
                      ble ? C.blue : C.grey,
                    ),
                  ];
                  final edges = [
                    if (gate)
                      _edge(
                        wide,
                        state.igateActive,
                        sent: state.igateTwoWay ? 0 : null,
                        received: 0,
                      ),
                    _edge(
                      wide,
                      link.connected,
                      sent: cps.txAcceptedCount,
                      received: link.rxFrames,
                    ),
                    _edge(
                      wide,
                      ble,
                      sent: cps.txAcceptedCount,
                      received: link.rxNativeFrames,
                    ),
                  ];
                  return Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < nodes.length; index++) ...[
                        if (index > 0) edges[index - 1],
                        if (wide)
                          Expanded(child: nodes[index])
                        else
                          nodes[index],
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              SettingsSectionCard(
                title: s.k10TopoActivity,
                icon: Icons.monitor_heart_outlined,
                color: C.blue,
                children: [
                  SettingsRow2(s.k10TopoRx, '${link.rxNativeFrames}'),
                  if (lastRx != null)
                    SettingsRow2(
                      s.k10LastRx,
                      now.formatTimeOfDay(TimeOfDay.fromDateTime(lastRx)),
                    ),
                  SettingsRow2(s.k10TopoTx, '${cps.txAcceptedCount}'),
                  SettingsRow2(s.k10TopoQueue, '$queue · $txStatus'),
                  if (message != null)
                    SettingsRow2(
                      s.k10TopoLastSms,
                      k10MessageStatus(s, message),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
