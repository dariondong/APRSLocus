import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link_error_text.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/radio/tnc_framing.dart';
import '../../../domain/repositories/tnc_device_repository.dart';
import '../../../model/device/tnc_config.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'tnc_device_view_model.dart';

class TncDevicePage extends StatelessWidget {
  const TncDevicePage({super.key, this.viewModel});

  final TncDeviceViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<TncDeviceViewModel>.value(
        value: vm,
        child: const _TncDeviceView(),
      );
    }
    return ChangeNotifierProvider<TncDeviceViewModel>(
      create: (ctx) => TncDeviceViewModel(
        repo: ctx.read<TncDeviceRepository>(),
      ),
      child: const _TncDeviceView(),
    );
  }
}

class _TncDeviceView extends StatefulWidget {
  const _TncDeviceView();

  @override
  State<_TncDeviceView> createState() => _TncDeviceViewState();
}

class _TncDeviceViewState extends State<_TncDeviceView> {
  late final TextEditingController _txDelay;
  late final TextEditingController _txTail;
  late final TextEditingController _persistence;
  late final TextEditingController _slotTime;
  late final TextEditingController _channel;
  late final TextEditingController _maxFrame;
  late final TextEditingController _path;
  late final TextEditingController _toCall;
  late final TextEditingController _hwCmd;
  late final TextEditingController _hwVal;
  late final TextEditingController _initString;
  late final TextEditingController _initDelay;
  late final TextEditingController _baud;
  late final FocusNode _baudFocus;

  bool _initOpen = false;
  bool _kissOpen = false;
  String _txTestResult = '';

  late final TncDeviceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<TncDeviceViewModel>();
    final st = _vm.state;
    _txDelay = TextEditingController(text: '${st.txDelayMs}');
    _txTail = TextEditingController(text: '${st.txTailMs}');
    _persistence = TextEditingController(text: '${st.persistence}');
    _slotTime = TextEditingController(text: '${st.slotTimeMs}');
    _channel = TextEditingController(text: '${st.channel}');
    _maxFrame = TextEditingController(text: '${st.maxFrame}');
    _path = TextEditingController(text: st.path);
    _toCall = TextEditingController(text: st.toCall);
    _hwCmd =
        TextEditingController(text: st.hardwareCmd < 0 ? '' : '${st.hardwareCmd}');
    _hwVal = TextEditingController(text: '${st.hardwareVal}');
    _initString = TextEditingController(text: st.initString);
    _initDelay = TextEditingController(text: '${st.initDelayMs}');
    _baud = TextEditingController(text: '${st.serialBaud}');
    _baudFocus = FocusNode()
      ..addListener(() {
        if (!_baudFocus.hasFocus) unawaited(_collect());
      });
  }

  @override
  void dispose() {
    for (final c in [
      _txDelay,
      _txTail,
      _persistence,
      _slotTime,
      _channel,
      _maxFrame,
      _path,
      _toCall,
      _hwCmd,
      _hwVal,
      _initString,
      _initDelay,
      _baud,
    ]) {
      c.dispose();
    }
    _baudFocus.dispose();
    super.dispose();
  }

  void _toast(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  bool get _desktopSerial =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;

  String _txSerialLabel(S s, TncDeviceState st) {
    final id = st.txSerialId;
    if (id.isEmpty) return s.tncTxSerialDefault;
    for (final d in st.serialDevices) {
      if (d.id == id) return d.label;
    }
    return id;
  }

  Future<void> _pickTxSerial(S s) async {
    await _vm.loadSerials();
    if (!mounted) return;
    final st = _vm.state;
    final cur = st.txSerialId;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.tncTxSerial, style: ts(13, w: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final opt in <(String, String)>[
                ('', s.tncTxSerialDefault),
                for (final d in st.serialDevices) (d.id, d.label),
              ])
                InkWell(
                  onTap: () => Navigator.pop(ctx, opt.$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          opt.$1 == cur
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 17,
                          color: opt.$1 == cur ? C.indigo : C.greyLight,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            opt.$2,
                            style: ts(12, c: C.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _vm.setTxSerialId(picked);
    if (mounted) _toast(s.tncTxSerialHint);
  }

  int _intOf(TextEditingController c, int fallback) =>
      int.tryParse(c.text.trim()) ?? fallback;

  Future<void> _collect() async {
    final st = _vm.state;
    final saved = await _vm.saveConfig(
      txDelayMs: _intOf(_txDelay, st.txDelayMs),
      txTailMs: _intOf(_txTail, st.txTailMs),
      persistence: _intOf(_persistence, st.persistence),
      slotTimeMs: _intOf(_slotTime, st.slotTimeMs),
      channel: _intOf(_channel, st.channel),
      maxFrame: _intOf(_maxFrame, st.maxFrame),
      path: _path.text,
      toCall: _toCall.text,
      hardwareCmd: int.tryParse(_hwCmd.text.trim()),
      hardwareVal: _intOf(_hwVal, st.hardwareVal),
      initString: _initString.text,
      initDelayMs: _intOf(_initDelay, st.initDelayMs),
      serialBaud: _intOf(_baud, st.serialBaud),
    );
    if (!mounted) return;
    if (_toCall.text != saved.toCall) _toCall.text = saved.toCall;
    final baudText = '${saved.serialBaud}';
    if (_baud.text != baudText) _baud.text = baudText;
  }

  Future<void> _setFraming(TncFramingMode mode) async {
    final changed = await _vm.setFraming(mode);
    if (changed && mounted) {
      _toast(S.of(context).tncFramingChanged, color: C.green);
    }
  }

  Future<void> _apply() async {
    final res = await _vm.applyParams(beforeApply: _collect);
    if (!mounted) return;
    switch (res) {
      case TncApplyResult.needConnected:
        _toast(S.of(context).kissNeedConnected, color: C.orange);
      case TncApplyResult.framingChanged:
        _toast(S.of(context).tncFramingChanged, color: C.green);
      case TncApplyResult.paramsSent:
        _toast(S.of(context).kissParamsSent, color: C.green);
      case TncApplyResult.ignored:
        break;
    }
  }

  Future<void> _scan() async {
    final res = await _vm.scan();
    if (!mounted) return;
    if (res == TncScanResult.permissionDenied) {
      _toast(S.of(context).tncNeedPermission, color: C.red);
    }
  }

  Future<void> _toggleLink() async {
    final s = S.of(context);
    final res = await _vm.toggleLink(beforeConnect: _collect);
    if (!mounted) return;
    switch (res.outcome) {
      case TncToggleOutcome.notBound:
        _toast(s.tncNotBound, color: C.orange);
      case TncToggleOutcome.permissionDenied:
        _toast(s.tncNeedPermission, color: C.red);
      case TncToggleOutcome.openFailed:
        _toast(s.tncOpenFailedHint, color: C.red);
      case TncToggleOutcome.failed:
        _toast('${s.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case TncToggleOutcome.disconnected:
      case TncToggleOutcome.connected:
      case TncToggleOutcome.ignored:
        break;
    }
  }

  String _statusText(S s, TncDeviceState st) {
    switch (st.status) {
      case TncStatus.connected:
        return s.connected;
      case TncStatus.connecting:
        return s.connecting;
      case TncStatus.noDevice:
        return s.tncNotBound;
      case TncStatus.unsupported:
        return s.tncSupportedNo;
      case TncStatus.noPermission:
        return s.tncNeedPermission;
      case TncStatus.openFailed:
        return s.tncOpenFailedHint;
      case TncStatus.closed:
        return s.disconnected;
      case TncStatus.error:
        return s.connectFailedCheckConfig;
      default:
        return s.disconnected;
    }
  }

  Future<void> _txSelfTest() async {
    final s = S.of(context);
    final res = await _vm.txSelfTest(beforeTest: _collect);
    if (!mounted) return;
    setState(() {
      _txTestResult = res.ok
          ? s.tncTxTestOk('${res.txFrames}')
          : s.tncTxTestFail(linkErrorText(s, res.error ?? ''));
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<TncDeviceViewModel>().state;
    return SettingsPageShell(
      guideId: 'tncDevice',
      title: s.tncDeviceTitle,
      subtitle: s.tncDeviceDesc,
      icon: Icons.settings_input_antenna_rounded,
      color: C.indigo,
      body: Column(children: [
        _bindCard(s, st),
        const SizedBox(height: 16),
        _txTestCard(s, st),
        const SizedBox(height: 16),
        _rfCard(s, st),
        const SizedBox(height: 16),
        _initCard(s, st),
        if (st.framing == TncFramingMode.kiss) ...[
          const SizedBox(height: 16),
          _kissCard(s, st),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _bindCard(S s, TncDeviceState st) {
    final device = st.device;
    final statusValue = st.connected
        ? '${_statusText(s, st)} · ${s.tncStats('${st.rxFrames}', '${st.txFrames}')}'
        : _statusText(s, st);
    return SettingsSectionCard(
      title: s.tncBindTitle,
      subtitle: s.tncBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.indigo,
      children: [
        if (st.tncPkwdwplConflict)
          SettingsHint(
            '${s.deviceConflictTitle}：${s.deviceConflictDesc}',
            color: C.red,
          ),
        SettingsRow2(
          s.tncBoundDevice,
          device?.label ?? s.tncNotBound,
          valueColor: device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          statusValue,
          valueColor:
              st.connected ? C.green : (st.connecting ? C.blue : C.slate),
        ),
        SettingsChoice<TncFramingMode>(
          s.tncFraming,
          value: st.framing,
          options: const [
            TncFramingMode.kiss,
            TncFramingMode.ax25Hdlc,
            TncFramingMode.textAprs,
          ],
          labelOf: (m) => switch (m) {
            TncFramingMode.kiss => s.tncFramingKiss,
            TncFramingMode.ax25Hdlc => s.tncFramingAx25,
            TncFramingMode.uvK10 => s.tncFramingUvK10,
            TncFramingMode.textAprs => s.tncFramingText,
          },
          onChanged: (m) => unawaited(_setFraming(m)),
          tip: s.tncFramingTip,
        ),
        if (st.framing == TncFramingMode.ax25Hdlc)
          SettingsHint(s.tncFramingRawHint, color: C.orange),
        if (st.framing == TncFramingMode.textAprs)
          SettingsHint(s.tncFramingTextHint, color: C.orange),
        if (!st.supported) SettingsHint(s.tncSupportedNo, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: st.scanning || !st.supported ? null : _scan,
                icon: st.scanning
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search_rounded, size: 16),
                label: Text(s.tncScanPaired),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.indigo,
                  side: BorderSide(color: C.indigo.withValues(alpha: 0.5)),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: st.busy || !st.supported ? null : _toggleLink,
                icon: Icon(
                  st.connected ? Icons.link_off_rounded : Icons.link_rounded,
                  size: 16,
                ),
                label: Text(st.connected ? s.disconnect : s.tncConnectAction),
                style: FilledButton.styleFrom(
                  backgroundColor: st.connected ? C.red : C.green,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: _vm.unbindDevice,
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(s.tncUnbind, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => unawaited(_vm.restart()),
                icon: const Icon(Icons.restart_alt_rounded, size: 15),
                label: Text(s.tncRestart, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.orange),
              ),
            ]),
          ),
        if (st.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in st.devices) _deviceTile(s, st, d),
        ] else if (!st.scanning)
          SettingsHint(s.tncNoPaired, icon: Icons.bluetooth_disabled_rounded),
      ],
    );
  }

  Widget _deviceTile(S s, TncDeviceState st, TncDevice d) {
    final selected = st.device?.id == d.id;
    final isK10 = '${d.name} ${d.id}'.toUpperCase().contains('K10');
    final owner = selected ? null : st.boundOwnerOf(d.id);
    final usedByPkwdwpl = owner == DeviceSources.pkwdwpl;
    final pkwdwplBusy = usedByPkwdwpl && st.pkwdwplConnected;
    return InkWell(
      onTap: pkwdwplBusy ? null : () => _vm.bindDevice(d),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? C.indigo.withValues(alpha: 0.10) : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Icon(
            d.isUsb
                ? Icons.usb_rounded
                : (d.isBle
                    ? Icons.bluetooth_connected_rounded
                    : Icons.bluetooth_rounded),
            size: 16,
            color: pkwdwplBusy
                ? C.greyLight
                : (selected ? C.indigo : C.grey),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.isBle
                      ? '${d.label}  [BLE${isK10 ? ' · K10 Pro' : ''}]'
                      : (d.isBluetooth ? '${d.label}  [SPP]' : d.label),
                  style: pkwdwplBusy
                      ? ts(12, w: FontWeight.w500, c: C.grey)
                      : ts(
                          12,
                          w: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (pkwdwplBusy)
                  Text(s.deviceInUseByPkwdwpl, style: ts(10, c: C.orange)),
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_circle_rounded, size: 16, color: C.indigo),
        ]),
      ),
    );
  }

  Widget _initCard(S s, TncDeviceState st) {
    return SettingsFold(
      title: s.tncInitTitle,
      subtitle: s.tncInitSubtitle,
      icon: Icons.terminal_rounded,
      color: C.purple,
      open: _initOpen,
      onToggle: () => setState(() => _initOpen = !_initOpen),
      children: [
        SettingsHint(
          st.framing == TncFramingMode.kiss ? s.tncInitTip : s.tncInitRawTip,
          color: C.purple,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: TextField(
            controller: _initString,
            maxLines: 4,
            minLines: 2,
            style: ts(12).copyWith(fontFamily: 'monospace'),
            onChanged: (_) => unawaited(_collect()),
            decoration: InputDecoration(
              hintText:
                  st.framing == TncFramingMode.kiss ? 'KISS ON\nRESTART' : null,
              hintStyle: ts(12, c: C.grey).copyWith(fontFamily: 'monospace'),
              isDense: true,
              filled: true,
              fillColor: C.bgSoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SettingsInput(
          s.tncInitDelay,
          _initDelay,
          tip: s.tncInitDelayTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.tncSerialBaud,
          _baud,
          tip: s.tncSerialBaudTip,
          focusNode: _baudFocus,
          onEditingComplete: () => unawaited(_collect()),
        ),
        if (_desktopSerial)
          SettingsNavRow(
            title: s.tncTxSerial,
            subtitle: s.tncTxSerialHint,
            icon: Icons.call_made_rounded,
            color: C.indigo,
            trailing: _txSerialLabel(s, st),
            onTap: () => unawaited(_pickTxSerial(s)),
          ),
        if (st.device?.needsBaud == true)
          SettingsHint(s.tncSerialBaudHint, color: C.orange)
        else
          SettingsHint(s.tncSerialBaudBluetooth, color: C.grey),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: st.connected
                  ? () async {
                      final n = await _vm.sendInitString(beforeSend: _collect);
                      if (!mounted || n == null) return;
                      _toast(
                        n == 0 ? s.tncInitEmpty : s.tncInitSent(n),
                        color: n == 0 ? C.orange : C.green,
                      );
                    }
                  : null,
              icon: const Icon(Icons.send_rounded, size: 16),
              label:
                  Text(s.tncInitSendAction, style: ts(12, w: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: C.purple,
                side: BorderSide(color: C.purple.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kissCard(S s, TncDeviceState st) {
    return SettingsFold(
      title: s.kissParamsTitle,
      subtitle: s.kissParamsSubtitle,
      icon: Icons.tune_rounded,
      color: C.cyan,
      open: _kissOpen,
      onToggle: () => setState(() => _kissOpen = !_kissOpen),
      children: [
        SettingsSwitch(
          s.tncPushParams,
          value: st.pushKissParams,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setPushKissParams(v)),
        ),
        SettingsHint(s.tncPushParamsTip, color: C.cyan),
        SettingsInput(
          s.kissTxDelay,
          _txDelay,
          tip: s.kissTxDelayTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissTxTail,
          _txTail,
          tip: s.kissTxTailTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissPersistence,
          _persistence,
          tip: s.kissPersistenceTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissSlotTime,
          _slotTime,
          tip: s.kissSlotTimeTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsSwitch(
          s.kissFullDuplex,
          value: st.fullDuplex,
          color: C.red,
          onChanged: (v) => unawaited(_vm.setFullDuplex(v)),
        ),
        SettingsInput(
          s.kissChannel,
          _channel,
          tip: s.kissChannelTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissMaxFrame,
          _maxFrame,
          tip: s.kissMaxFrameTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissRfPath,
          _path,
          tip: s.kissRfPathTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissHardwareCmd,
          _hwCmd,
          tip: s.kissHardwareTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissHardwareVal,
          _hwVal,
          tip: s.kissHardwareTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: _apply,
              icon: const Icon(Icons.upload_rounded, size: 16),
              label: Text(
                s.kissApplyParams,
                style: ts(13, c: Colors.white, w: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: C.cyan,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  if (!_vm.kissReturn()) {
                    _toast(s.kissNeedConnected, color: C.orange);
                    return;
                  }
                  _toast(s.kissBackToCommand, color: C.orange);
                },
                icon: const Icon(Icons.terminal_rounded, size: 15),
                label: Text(s.kissBackToCommand, style: ts(11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.orange,
                  side: BorderSide(color: C.orange.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ]),
        ),
        SettingsHint(s.kissBackToCommandTip, color: C.orange),
        SettingsHint(s.kissHardwareTip),
      ],
    );
  }

  Widget _txTestCard(S s, TncDeviceState st) {
    return SettingsSectionCard(
      title: s.tncTxTestTitle,
      subtitle: s.tncTxTestSubtitle,
      icon: Icons.wifi_tethering_rounded,
      color: C.orange,
      children: [
        SettingsHint(s.tncTxTestHint, color: C.orange),
        if (_txTestResult.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                _txTestResult.startsWith(s.tncTxTestOkPrefix)
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
                size: 14,
                color: _txTestResult.startsWith(s.tncTxTestOkPrefix)
                    ? C.green
                    : C.red,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(_txTestResult, style: ts(11, c: C.slate, h: 1.4)),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: FilledButton.icon(
              onPressed: st.connected && !st.busy ? _txSelfTest : null,
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: Text(
                s.tncTxTestAction,
                style: ts(12, c: Colors.white, w: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: C.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        if (!st.connected) SettingsHint(s.tncNeedConnected, color: C.grey),
      ],
    );
  }

  Widget _rfCard(S s, TncDeviceState st) {
    return SettingsSectionCard(
      title: s.tncMsgTitle,
      subtitle: s.tncMsgDesc,
      icon: Icons.warning_amber_rounded,
      color: C.orange,
      children: [
        SettingsInput(
          s.rfToCall,
          _toCall,
          tip: s.rfToCallTip,
          hint: 'APALOC',
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsSwitch(
          s.kissRfBeacon,
          value: st.rfBeacon,
          color: C.orange,
          onChanged: (v) => unawaited(_vm.setRfBeacon(v)),
        ),
        SettingsHint(s.kissRfBeaconTip, color: C.orange),
        SettingsSwitch(
          s.kissAutoAck,
          value: st.autoAck,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setAutoAck(v)),
        ),
        SettingsHint(s.kissAutoAckTip),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: st.autoReconnect,
          color: C.green,
          onChanged: (v) => unawaited(_vm.setAutoReconnect(v)),
        ),
      ],
    );
  }
}
