import 'package:flutter/material.dart';

import 'device_page.dart';
import 'k10_aprs_cps.dart';
import 'k10_aprs_settings_page.dart';
import 'k10_device_page.dart';
import 'k10_history_page.dart';
import 'k10_tx_card.dart';
import 'models.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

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
    required this.state,
    this.fromMessages = false,
    this.messagesBuilder,
  });

  final AppState state;
  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;

  @override
  State<K10GuidePage> createState() => _K10GuidePageState();
}

class _K10GuidePageState extends State<K10GuidePage> {
  bool _reading = false;
  String? _error;
  final _openSections = <String>{};

  void _open(WidgetBuilder builder) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: builder));

  void _openDevice() {
    if (widget.fromMessages) {
      _open((_) => K10DevicePage(state: widget.state));
    } else {
      Navigator.of(context).pop();
    }
  }

  void _openRadioControls() {
    final st = widget.state;
    _open((context) => ListenableBuilder(
      listenable: st,
      builder: (context, _) => SettingsPageShell(
        state: st,
        title: S.of(context).k10AdvancedTitle,
        icon: Icons.tune_rounded,
        color: C.orange,
        body: Column(children: [
          K10InteropCard(state: st),
          if (st.k10.receivingAprs && st.k10Mode == 'app') ...[
            const SizedBox(height: 12),
            K10TxCard(state: st),
          ],
        ]),
      ),
    ));
  }

  Widget _section(String title, IconData icon, List<Widget> children) => SettingsFold(
    title: title,
    icon: icon,
    color: C.blue,
    open: _openSections.contains(title),
    onToggle: () => setState(() {
      if (!_openSections.remove(title)) _openSections.add(title);
    }),
    children: children,
  );

  Widget _action(String label, IconData icon, VoidCallback onPressed) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    ),
  );

  Future<void> _readRadio(S s) async {
    setState(() {
      _reading = true;
      _error = null;
    });
    try {
      await widget.state.k10.aprsSettings.read();
    } on K10AprsFailure catch (failure) {
      _error = switch (failure) {
        K10AprsFailure.busy => s.k10AprsWorking,
        K10AprsFailure.disconnected => s.k10AprsConnect,
        K10AprsFailure.protected => s.k10AprsProtected,
        K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
        _ => widget.state.k10.usingUsb ? s.connectFailedCheckConfig : s.k10AprsCommError,
      };
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.state;
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final link = st.k10;
        final snapshot = link.aprsSettings.lastSnapshot;
        final radioIdentity = st.k10RadioCall;
        final blockers = st.k10PresetBlockers(K10WorkMode.bluetoothTnc);
        final ready = st.dataSourceMsg == AppState.srcK10 && st.msgLinkUp;
        final messagesBuilder = widget.messagesBuilder;
        return SettingsPageShell(
          state: st,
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
                  SettingsHint(s.k10GuideReceiveHint),
                  if (!link.receivingAprs)
                    _action(s.k10DeviceTitle, Icons.bluetooth_rounded, _openDevice),
                  _action(s.k10TopoTitle, Icons.account_tree_outlined,
                      () => _open((_) => K10TopologyPage(state: st))),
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
                      if (!link.usingUsb || (blocker != 'link' && blocker != 'firmware'))
                        SettingsHint(k10BlockerLabel(s, blocker), color: C.orange),
                  if (radioIdentity != null)
                    SettingsRow2(
                      s.k10GuideCallCompare,
                      '${st.myFullCall} / $radioIdentity',
                    ),
                  if (radioIdentity != null && radioIdentity != st.myFullCall.toUpperCase())
                    SettingsHint(s.k10GuideSeparateCalls, color: C.orange),
                  if (_error case final error?)
                    SettingsHint(error, color: C.orange),
                  if (!ready && (link.connected || snapshot != null))
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (link.connected && !ready)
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
                                  builder: (_) =>
                                      K10AprsSettingsPage(state: st),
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
              const SizedBox(height: 12),
              _section(s.k10GuideBeaconTitle, Icons.my_location_rounded, [
                SettingsHint(s.k10GuideBeaconRadio),
                SettingsHint(s.k10GuideBeaconApp),
                _action(s.k10AprsSettings, Icons.tune_rounded,
                    () => _open((_) => K10AprsSettingsPage(state: st))),
                _action(s.k10AdvancedTitle, Icons.cell_tower_rounded, _openRadioControls),
              ]),
              const SizedBox(height: 12),
              _section(s.k10HistoryTitle, Icons.history_rounded, [
                SettingsHint(s.k10GuideHistoryHint),
                _action(s.k10HistoryTitle, Icons.history_rounded,
                    () => _open((_) => K10HistoryPage(state: st))),
              ]),
              const SizedBox(height: 12),
              _section(s.rfRelayTitle, Icons.swap_horiz_rounded, [
                SettingsHint(s.k10GuideRelayHint),
                SettingsHint(s.k10GuideGateHint),
                _action(s.k10AdvancedTitle, Icons.cell_tower_rounded, _openRadioControls),
                _action(s.rfRelayTitle, Icons.settings_ethernet_rounded, () => _open((_) =>
                    DeviceOverviewPage(state: st, initialSection: s.rfRelayTitle))),
                _action(s.igateTitle, Icons.cloud_upload_outlined, () => _open((_) =>
                    DeviceOverviewPage(state: st, initialSection: s.igateTitle))),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class K10TopologyPage extends StatelessWidget {
  const K10TopologyPage({super.key, required this.state});

  final AppState state;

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
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final link = state.k10;
        final cps = link.aprsSettings;
        final ble = link.receivingAprs;
        final active =
            state.dataSourceMsg == AppState.srcK10 && state.msgLinkUp;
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
            state.igateEnabled && state.rfRelaySource == AppState.srcK10;
        return SettingsPageShell(
          state: state,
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
