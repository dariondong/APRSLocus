import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/devices/k10/k10_aprs_cps.dart';
import '../../data/devices/k10/k10_aprs_tx.dart';
import '../../domain/device/k10_rf_blocker.dart';
import '../../domain/device/k10_work_mode.dart';
import '../../domain/repositories/k10_tx_repository.dart';
import '../../model/device/k10_aprs_config.dart';
import '../scenes/devices/k10_usage_page.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import 'k10_tx_view_model.dart';
import 'settings_widgets.dart';

String _rfBlockTextTop(S s, K10RfBlocker b) => switch (b) {
      K10RfBlocker.mode => s.rfBlockMode,
      K10RfBlocker.link => s.rfBlockLink,
      K10RfBlocker.rfConsent => s.rfBlockConsent,
      K10RfBlocker.noSnapshot => s.rfBlockNoSnapshot,
      K10RfBlocker.firmware => s.rfBlockFirmware,
      K10RfBlocker.stale => s.rfBlockStale,
      K10RfBlocker.interval => s.rfBlockInterval,
      K10RfBlocker.call => s.rfBlockCall,
      K10RfBlocker.uncertain => s.rfBlockUncertain,
    };

class K10TxCard extends StatelessWidget {
  const K10TxCard({super.key, this.viewModel});

  final K10TxViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10TxViewModel>.value(
        value: vm,
        child: const _K10TxView(),
      );
    }
    return ChangeNotifierProvider<K10TxViewModel>(
      create: (ctx) => K10TxViewModel(repo: ctx.read<K10TxRepository>()),
      child: const _K10TxView(),
    );
  }
}

class _K10TxView extends StatefulWidget {
  const _K10TxView();

  @override
  State<_K10TxView> createState() => _K10TxViewState();
}

class _K10TxViewState extends State<_K10TxView> {
  Timer? _intervalDebounce;
  late final K10TxViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<K10TxViewModel>();
  }

  @override
  void dispose() {
    _intervalDebounce?.cancel();
    super.dispose();
  }

  String _failureText(S s, K10TxErrorCode error) => switch (error) {
        K10TxErrorCode.disconnected => s.k10AprsConnect,
        K10TxErrorCode.busy => s.k10AprsWorking,
        K10TxErrorCode.timeout ||
        K10TxErrorCode.transport =>
          s.k10AprsCommError,
        K10TxErrorCode.unsupported => s.k10AprsUnsupportedFirmware,
        K10TxErrorCode.protected => s.k10AprsProtected,
        K10TxErrorCode.empty => s.k10AprsEmpty,
        K10TxErrorCode.emptyChannel => s.k10ChannelEmpty,
        K10TxErrorCode.conflict => s.k10AprsConflict,
        K10TxErrorCode.uncertain => s.k10AprsUncertain,
        K10TxErrorCode.txRejected => s.k10TxRejected,
        K10TxErrorCode.txUncertain => s.k10TxUncertain,
        K10TxErrorCode.txCancelled => s.k10TxCancelled,
        K10TxErrorCode.txInvalid => s.k10TxInvalid,
      };

  void _show(String text, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleAutoBeaconOutcome(K10AutoBeaconOutcome outcome) {
    if (!mounted) return;
    final s = S.of(context);
    switch (outcome) {
      case K10AutoBeaconOutcome.followNeedsApp:
        _show(s.k10TxFollowNeedsApp, color: C.orange);
      case K10AutoBeaconOutcome.followUseIndependent:
        _show(s.k10TxFollowUseIndependent, color: C.orange);
      case K10AutoBeaconOutcome.duplicateRf:
        _show(s.k10TxDuplicateRf, color: C.orange);
      case K10AutoBeaconOutcome.nativeTimer:
        _show(s.k10TxNativeTimer, color: C.orange);
      case K10AutoBeaconOutcome.stopped:
      case K10AutoBeaconOutcome.armed:
      case K10AutoBeaconOutcome.awaitingConsent:
      case K10AutoBeaconOutcome.ignored:
        break;
    }
  }

  void _setAutoBeacon(bool enabled) {
    final outcome = _vm.setAutoBeacon(
      enabled,
      onConsentOutcome: _handleAutoBeaconOutcome,
    );
    _handleAutoBeaconOutcome(outcome);
  }

  void _handleTransmitResult(K10TxTransmitResult res) {
    if (!mounted) return;
    final s = S.of(context);
    switch (res.outcome) {
      case K10TxTransmitOutcome.accepted:
        _show(s.k10TxAccepted, color: C.green);
      case K10TxTransmitOutcome.failure:
        if (res.errorCode != null) {
          _show(_failureText(s, res.errorCode!), color: C.red);
        }
      case K10TxTransmitOutcome.awaitingConsent:
      case K10TxTransmitOutcome.ignored:
        break;
    }
  }

  Future<void> _sendPacket({(String, String)? message}) async {
    final st = _vm.state;
    final config = _vm.snapshotConfig;
    final token = _vm.snapshotToken;
    if (!st.canTransmit || config == null) return;
    final s = S.of(context);
    final lat = st.myLat;
    final lng = st.myLng;
    if (message == null &&
        (!st.myPositionReportable || lat == null || lng == null)) {
      _show(s.k10AprsNoFix, color: C.orange);
      return;
    }
    final K10AprsPacket packet;
    try {
      packet = message != null
          ? K10AprsTx.message(
              config,
              message.$1,
              message.$2,
              messageId:
                  Random.secure().nextInt(90000).toString().padLeft(5, '0'),
            )
          : K10AprsTx.beacon(
              config,
              lat!,
              lng!,
              ambiguity: _vm.beaconAmbiguity,
            );
    } on K10AprsInputError {
      _show(s.k10TxInvalid, color: C.orange);
      return;
    } on FormatException {
      _show(s.k10TxInvalid, color: C.orange);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.k10TxTitle),
        content: SelectableText(packet.preview),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(s.txButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !_vm.isActiveSnapshot(token)) {
      return;
    }
    final res = await _vm.requestTransmit(
      snapshotToken: token,
      bytes: packet.bytes,
      preview: packet.preview,
      priority: K10TxPriority.manual,
      isMessage: message != null,
      onDelayedResult: _handleTransmitResult,
    );
    _handleTransmitResult(res);
  }

  Future<void> _feedPosition() async {
    final s = S.of(context);
    final res = await _vm.feedPosition();
    if (!mounted) return;
    switch (res.outcome) {
      case K10TxFeedOutcome.synced:
        _show(s.k10AprsPositionSynced, color: C.green);
      case K10TxFeedOutcome.noFix:
        _show(s.k10AprsNoFix, color: C.orange);
      case K10TxFeedOutcome.failure:
        if (res.errorCode != null) {
          _show(_failureText(s, res.errorCode!), color: C.red);
        }
      case K10TxFeedOutcome.ignored:
        break;
    }
  }

  Future<void> _composeMessage() async {
    final s = S.of(context);
    final message = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) {
        var recipient = '';
        var text = '';
        return AlertDialog(
          title: Text(s.k10TxMessage),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              decoration: InputDecoration(labelText: s.sendTo),
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(9)],
              onChanged: (v) => recipient = v,
            ),
            TextField(
              decoration: InputDecoration(labelText: s.message),
              maxLength: 67,
              onChanged: (v) => text = v,
            ),
          ]),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, (recipient, text)),
              child: Text(s.confirm),
            ),
          ],
        );
      },
    );
    if (mounted && message != null) await _sendPacket(message: message);
  }

  Widget _intervalField(S s, K10TxState st) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.k10TxInterval, style: ts(12, c: C.slate)),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: '${st.k10AutoIntervalSec}',
          keyboardType: TextInputType.number,
          style: ts(13.5, w: FontWeight.w500),
          onChanged: (text) {
            final n = int.tryParse(text.trim());
            if (n == null) return;
            _intervalDebounce?.cancel();
            _intervalDebounce = Timer(const Duration(milliseconds: 300), () {
              if (!mounted) return;
              _vm.setAutoIntervalSec(n);
            });
          },
          decoration: InputDecoration(
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: C.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: C.border),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<K10TxViewModel>().state;
    if (!st.connected) {
      return SettingsSectionCard(
        title: s.k10TxTitle,
        icon: Icons.cell_tower_rounded,
        color: C.orange,
        children: [SettingsHint(s.k10AprsConnect)],
      );
    }
    final loadErrorText = st.loadErrorUnexpected
        ? s.k10AprsCommError
        : (st.loadError == null ? null : _failureText(s, st.loadError!));
    final failure = st.visibleFailure;
    return SettingsSectionCard(
      title: s.k10TxTitle,
      icon: Icons.cell_tower_rounded,
      color: C.orange,
      children: [
        if (loadErrorText != null)
          SettingsHint(loadErrorText, color: C.red)
        else if (!st.hasSnapshot)
          SettingsHint(s.k10AprsWorking)
        else ...[
          SettingsHint(s.k10TxHint),
          SettingsHint(
            st.k10ScheduledByApp
                ? 'K10 TNC: App message/position routing; independent beacon disabled.'
                : 'K10 APRS: stock 0x02DD with FCS; device acceptance is not RF delivery.',
            color: C.slate,
          ),
          if (!st.isSnapshotLatest)
            SettingsActionButton(
              label: s.k10AprsRead,
              icon: Icons.refresh,
              onPressed: st.cpsBusy ? null : () => unawaited(_vm.read()),
            ),
          if (st.nativeInterval != '0')
            SettingsHint(s.k10TxNativeTimer, color: C.orange),
          if (failure != null)
            SettingsHint(_failureText(s, failure), color: C.orange),
          SettingsChoice<bool>(
            s.k10TxSchedule,
            value: st.k10AutoFollow,
            options: const [true, false],
            labelOf: (v) =>
                v ? s.k10TxScheduleFollow : s.k10TxScheduleIndependent,
            onChanged: _vm.setAutoFollow,
          ),
          if (st.k10AutoFollow)
            SettingsHint(s.k10TxFollowHint)
          else ...[
            _intervalField(s, st),
            SettingsHint(s.k10TxIndependentHint),
          ],
          if (st.usingRf && st.rfBeaconEnabled)
            SettingsHint(s.k10TxDuplicateRf, color: C.orange),
          SettingsSwitch(
            s.k10TxAuto,
            value: st.autoBeaconEnabled,
            enabled: st.autoBeaconEnabled ||
                (st.canTransmit &&
                    st.nativeInterval == '0' &&
                    !st.k10ScheduledByApp),
            onChanged: _setAutoBeacon,
            color: C.orange,
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(children: [
            SettingsActionButton(
              label: s.sendBeacon,
              icon: Icons.my_location_rounded,
              onPressed: st.canTransmit ? () => unawaited(_sendPacket()) : null,
            ),
            const SizedBox(height: 8),
            SettingsActionButton(
              label: s.message,
              icon: Icons.sms_outlined,
              kind: SettingsActionKind.secondary,
              onPressed:
                  st.canTransmit ? () => unawaited(_composeMessage()) : null,
            ),
            const SizedBox(height: 8),
            SettingsActionButton(
              label: s.k10AprsSyncPosition,
              icon: Icons.place_rounded,
              kind: SettingsActionKind.secondary,
              onPressed: st.canTransmit && !st.feeding
                  ? () => unawaited(_feedPosition())
                  : null,
            ),
          ]),
        ),
      ],
    );
  }
}

class K10InteropCard extends StatelessWidget {
  const K10InteropCard({super.key, this.viewModel});

  final K10InteropViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10InteropViewModel>.value(
        value: vm,
        child: const _K10InteropView(),
      );
    }
    return ChangeNotifierProvider<K10InteropViewModel>(
      create: (ctx) => K10InteropViewModel(repo: ctx.read<K10TxRepository>()),
      child: const _K10InteropView(),
    );
  }
}

class _K10InteropView extends StatefulWidget {
  const _K10InteropView();

  @override
  State<_K10InteropView> createState() => _K10InteropViewState();
}

class _K10InteropViewState extends State<_K10InteropView> {
  late final K10InteropViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<K10InteropViewModel>();
  }

  bool get _zh => Localizations.localeOf(context).languageCode == 'zh';

  String _modeLabel(K10WorkMode mode) => switch (mode) {
        K10WorkMode.custom => _zh ? '自定义模式' : 'Custom',
        K10WorkMode.radio => _zh ? '电台原生模式' : 'Radio native',
        K10WorkMode.bluetoothTnc =>
          _zh ? '蓝牙 TNC（实验）' : 'Bluetooth TNC (experimental)',
        K10WorkMode.offlineDigi => _zh ? '离线数字中继' : 'Offline digipeater',
        K10WorkMode.offlineAck => _zh ? '离线短信 ACK' : 'Offline message ACK',
        K10WorkMode.receiveGate => _zh ? '单向 iGate' : 'Receive-only iGate',
        K10WorkMode.twoWayGate => _zh ? '双向 iGate' : 'Two-way iGate',
        K10WorkMode.receive || K10WorkMode.messages || K10WorkMode.appBeacon ||
        K10WorkMode.allFeatures =>
          k10SetupModeLabel(S.of(context), mode),
      };

  Future<void> _readForPreset() async {
    final err = await _vm.readForPreset();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
    }
  }

  Future<void> _applyPreset(K10WorkMode mode) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_modeLabel(mode)),
        content: Text(
          _zh
              ? '将设置 App 对应工作模式，关闭自动信标并取消旧等待任务。不会写入电台配置、自动联网或立即发射；启用转发仍需授权。'
              : 'Apply App settings, stop automatic beacons and cancel old jobs. No radio writes, automatic network connection or immediate RF TX. Required consent still applies.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    final applied = _vm.applyWorkMode(mode);
    if (!applied && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _zh
                ? '请完成条件检查或授权后再次应用。'
                : 'Complete checks or consent, then apply again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<K10InteropViewModel>().state;
    final mode = st.effectiveMode;
    final blockers = st.presetBlockers;
    return SettingsSectionCard(
      title: s.k10InteropTitle,
      icon: Icons.sync_alt_rounded,
      color: C.blue,
      children: [
        SettingsChoice<K10WorkMode>(
          _zh ? '工作模式预设' : 'Work mode preset',
          value: mode,
          options: [
            for (final option in K10WorkMode.values)
              if (option == mode || !option.requiresWizard)
                option,
          ],
          labelOf: _modeLabel,
          onChanged: _vm.selectMode,
        ),
        SettingsHint(
          '${_zh ? '当前模式' : 'Active mode'}: ${_modeLabel(st.k10WorkMode)}',
        ),
        if (blockers.isNotEmpty)
          SettingsHint(
            blockers.map((blocker) => k10BlockerLabel(s, blocker)).join(' · '),
            color: C.orange,
          ),
        if (mode == K10WorkMode.receiveGate || mode == K10WorkMode.twoWayGate)
          SettingsHint(
            st.igateActive
                ? 'APRS-IS: verified / active'
                : 'APRS-IS: connect and verify separately',
          ),
        if (mode == K10WorkMode.offlineDigi)
          SettingsHint(
            _zh
                ? '发送台路径 WIDE1-1；中继台建议 300ms 前导。关闭不需要的互联网链路。'
                : 'Use WIDE1-1 on the sender; 300 ms preamble. Disable unused Internet links.',
          ),
        SettingsActionButton(
          label: s.k10AprsRead,
          icon: Icons.refresh,
          onPressed: st.reading || st.cpsBusy ? null : _readForPreset,
        ),
        SettingsActionButton(
          label: _zh ? '应用工作模式' : 'Apply work mode',
          icon: Icons.check_circle_outline,
          onPressed: blockers.isEmpty && !st.reading && !mode.requiresWizard
              ? () => unawaited(_applyPreset(mode))
              : null,
        ),
        if (mode == K10WorkMode.custom)
          SettingsChoice<String>(
            s.k10InteropMode,
            value: st.k10Mode,
            options: const ['radio', 'app'],
            labelOf: (v) => v == 'app' ? s.k10ModeApp : s.k10ModeRadio,
            onChanged: _vm.setK10Mode,
          ),
        if (st.k10Mode == 'radio') ...[
          SettingsSwitch(
            s.k10AutoFeed,
            value: st.k10AutoFeed,
            onChanged: _vm.setK10AutoFeed,
            color: C.blue,
          ),
          SettingsHint(s.k10AutoFeedHint),
          if (st.snapshotInterval != null)
            SettingsRow2(s.k10AprsInterval, '${st.snapshotInterval} s'),
        ] else ...[
          SettingsHint(s.k10AppModeHint),
          SettingsHint(s.rfK10Hint),
          SettingsSwitch(
            s.rfK10Arm,
            value: st.k10ForwardArmed,
            enabled:
                st.k10ForwardArmed || (st.connected && st.k10Mode == 'app'),
            onChanged: _vm.armK10Forwarding,
            color: C.blue,
          ),
          if (st.k10Mode == 'app')
            Builder(builder: (context) {
              final pre = st.preambleMs;
              return SettingsHint(
                pre < 300 || pre > 1000
                    ? '电台前导 $pre ms（发射允许 100–1000 ms，建议初测 300 ms）；请到「电台 APRS 设置」调整。'
                    : '原生消息的自动回复、消息编号与回复文本在「电台 APRS 设置 → 消息」里配置。',
                color: C.slate,
              );
            }),
          if (!st.k10ForwardArmed && st.k10RfBlockers.isNotEmpty)
            SettingsHint(
              st.k10RfBlockers.map((b) => _rfBlockTextTop(s, b)).join(' · '),
              color: C.orange,
            ),
        ],
      ],
    );
  }
}
