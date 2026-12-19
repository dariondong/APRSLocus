import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/device_pages.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../model/aprs_message.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'k10_usage_view_model.dart';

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

class K10GuidePage extends StatelessWidget {
  const K10GuidePage({
    super.key,
    this.fromMessages = false,
    this.messagesBuilder,
    this.viewModel,
  });

  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;
  final K10GuideViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final child = _K10GuideView(
      fromMessages: fromMessages,
      messagesBuilder: messagesBuilder,
    );
    if (vm != null) {
      return ChangeNotifierProvider<K10GuideViewModel>.value(
        value: vm,
        child: child,
      );
    }
    return ChangeNotifierProvider<K10GuideViewModel>(
      create: (ctx) =>
          K10GuideViewModel(repo: ctx.read<K10UsageRepository>()),
      child: child,
    );
  }
}

class _K10GuideView extends StatelessWidget {
  const _K10GuideView({
    required this.fromMessages,
    required this.messagesBuilder,
  });

  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;

  String? _readErrorText(S s, K10GuideReadError? error) => switch (error) {
        null => null,
        K10GuideReadError.busy => s.k10AprsWorking,
        K10GuideReadError.disconnected => s.k10AprsConnect,
        K10GuideReadError.protected => s.k10AprsProtected,
        K10GuideReadError.unsupported => s.k10AprsUnsupportedFirmware,
        K10GuideReadError.commError => s.k10AprsCommError,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<K10GuideViewModel>();
    final st = vm.state;
    final errorText = _readErrorText(s, st.readError);
    final builder = messagesBuilder;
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
                st.receivingAprs
                    ? s.connected
                    : (st.usingUsb ? s.k10UsbHint : s.k10GuideConnectHint),
              ),
              if (!st.receivingAprs && !fromMessages)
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
              if (!st.ready && !st.hasSnapshot)
                SettingsHint(s.k10GuideReadHint),
              if (!st.ready)
                for (final blocker in st.blockers)
                  SettingsHint(
                    k10BlockerLabel(s, blocker),
                    color: C.orange,
                  ),
              if (st.hasSnapshot)
                SettingsRow2(
                  s.k10GuideCallCompare,
                  '${st.myFullCall} / ${st.radioIdentity}',
                ),
              if (errorText != null) SettingsHint(errorText, color: C.orange),
              if (!st.ready && (st.receivingAprs || st.hasSnapshot))
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (st.receivingAprs && !st.ready)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.download_rounded),
                          label: Text(
                            st.reading ? s.k10AprsWorking : s.k10AprsRead,
                          ),
                          onPressed: st.reading || st.aprsSettingsBusy
                              ? null
                              : () => unawaited(vm.readRadioCommand.execute()),
                        ),
                      if (st.hasSnapshot && !st.ready)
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
              SettingsHint(st.ready ? s.k10SmsReady : s.k10GuideEnableHint),
              if (!st.ready)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: FilledButton(
                    onPressed: st.blockers.isEmpty && !st.reading
                        ? () => vm.useK10ForMessages()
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
              if (st.ready && (fromMessages || builder != null))
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: FilledButton.icon(
                    icon: const Icon(Icons.forum_outlined),
                    label: Text(s.message),
                    onPressed: () {
                      if (fromMessages) {
                        Navigator.of(context).pop();
                      } else if (builder != null) {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(builder: builder),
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
  }
}

class K10TopologyPage extends StatelessWidget {
  final K10TopologyViewModel? viewModel;

  const K10TopologyPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10TopologyViewModel>.value(
        value: vm,
        child: const _K10TopologyView(),
      );
    }
    return ChangeNotifierProvider<K10TopologyViewModel>(
      create: (ctx) =>
          K10TopologyViewModel(repo: ctx.read<K10UsageRepository>()),
      child: const _K10TopologyView(),
    );
  }
}

class _K10TopologyView extends StatelessWidget {
  const _K10TopologyView();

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
    final st = context.watch<K10TopologyViewModel>().state;
    final now = MaterialLocalizations.of(context);
    final lastRx = st.lastRxAt;
    final queue = st.pendingTxCount;
    final txStatus = st.transmitting
        ? s.k10TopoSubmitting
        : (queue > 0
              ? s.k10SmsQueued
              : (st.active ? s.k10SmsReady : s.k10SmsSetupHint));
    final connection = st.connecting
        ? s.connecting
        : st.usingUsb
        ? s.k10TopoUsb
        : (st.receivingAprs ? s.k10TopoBle : s.disconnected);
    final message = st.lastK10Message;
    return SettingsPageShell(
      title: s.k10TopoTitle,
      icon: Icons.account_tree_outlined,
      color: C.blue,
      body: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= (st.gate ? 760 : 620);
              final nodes = [
                if (st.gate)
                  _node(
                    Icons.cloud_outlined,
                    'APRS-IS · iGate',
                    st.igateActive ? s.connected : s.disconnected,
                    st.igateActive ? C.green : C.grey,
                  ),
                _node(
                  Icons.devices_rounded,
                  'APRSLocus',
                  st.active
                      ? s.k10SmsRoute
                      : (st.receivingAprs ? s.k10TopoReceiving : connection),
                  C.blue,
                ),
                _node(
                  Icons.radio_rounded,
                  'UV-K10 Pro',
                  connection,
                  st.connected ? C.green : C.grey,
                ),
                _node(
                  Icons.settings_input_antenna_rounded,
                  s.k10TopoRf,
                  st.receivingAprs
                      ? s.k10TopoReceiving
                      : (st.usingUsb ? s.k10TopoUsb : s.disconnected),
                  st.receivingAprs ? C.blue : C.grey,
                ),
              ];
              final edges = [
                if (st.gate)
                  _edge(
                    wide,
                    st.igateActive,
                    sent: st.igateTwoWay ? 0 : null,
                    received: 0,
                  ),
                _edge(
                  wide,
                  st.connected,
                  sent: st.txAcceptedCount,
                  received: st.rxFrames,
                ),
                _edge(
                  wide,
                  st.receivingAprs,
                  sent: st.txAcceptedCount,
                  received: st.rxNativeFrames,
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
              SettingsRow2(s.k10TopoRx, '${st.rxNativeFrames}'),
              if (lastRx != null)
                SettingsRow2(
                  s.k10LastRx,
                  now.formatTimeOfDay(TimeOfDay.fromDateTime(lastRx)),
                ),
              SettingsRow2(s.k10TopoTx, '${st.txAcceptedCount}'),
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
  }
}
