import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/app_surface.dart';
import '../../../data/radio/tnc/tnc_link.dart';
import '../../widgets/settings_widgets.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/radio/link_error_text.dart';
import '../../../domain/repositories/tnc_device_repository.dart';
import '../../theme/theme.dart';
import '../../../data/devices/tnc_link.dart';
import '../../../model/device/tnc_config.dart';

import '../../widgets/common_widgets.dart';
import '../../../domain/radio/tnc_framing.dart';

class TncDevicePage extends StatefulWidget {
  const TncDevicePage({super.key});

  @override
  State<TncDevicePage> createState() => _TncDevicePageState();
}

class _TncDevicePageState extends State<TncDevicePage> {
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

  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;
  bool _initOpen = false;
  bool _kissOpen = false;
  String _txTestResult = '';

  late final TncDeviceRepository st;
  TncLink get tnc => st.tnc;

  @override
  void initState() {
    super.initState();
    st = context.read<TncDeviceRepository>();
    final c = tnc.config;
    _txDelay = TextEditingController(text: '${c.txDelayMs}');
    _txTail = TextEditingController(text: '${c.txTailMs}');
    _persistence = TextEditingController(text: '${c.persistence}');
    _slotTime = TextEditingController(text: '${c.slotTimeMs}');
    _channel = TextEditingController(text: '${c.channel}');
    _maxFrame = TextEditingController(text: '${c.maxFrame}');
    _path = TextEditingController(text: c.path);
    _toCall = TextEditingController(text: c.toCall);
    _hwCmd =
        TextEditingController(text: c.hardwareCmd < 0 ? '' : '${c.hardwareCmd}');
    _hwVal = TextEditingController(text: '${c.hardwareVal}');
    _initString = TextEditingController(text: c.initString);
    _initDelay = TextEditingController(text: '${c.initDelayMs}');
    _baud = TextEditingController(text: '${c.serialBaud}');
    _baudFocus = FocusNode()
      ..addListener(() {
        if (!_baudFocus.hasFocus) unawaited(_collect());
      });
    unawaited(_probe());
  }

  @override
  void dispose() {
    for (final c in [
      _txDelay, _txTail, _persistence, _slotTime,
      _channel, _maxFrame, _path, _toCall, _hwCmd, _hwVal, _initString, _initDelay,
      _baud,
    ]) {
      c.dispose();
    }
    _baudFocus.dispose();
    super.dispose();
  }

  Future<void> _probe() async {
    final ok = await tnc.supported();
    if (mounted) setState(() => _supported = ok);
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

  List<TncDevice> _serials = const [];

  Future<void> _loadSerials() async {
    if (!_desktopSerial) return;
    try {
      await tnc.scan();
      if (!mounted) return;
      setState(() => _serials = tnc.devices.where((d) => d.needsBaud).toList());
    } catch (_) {}
  }

  String _txSerialLabel(S s) {
    final id = tnc.config.txSerialId;
    if (id.isEmpty) return s.tncTxSerialDefault;
    for (final d in _serials) {
      if (d.id == id) return d.label;
    }
    return id;
  }

  Future<void> _pickTxSerial(S s) async {
    await _loadSerials();
    if (!mounted) return;
    final cur = tnc.config.txSerialId;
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
                for (final d in _serials) (d.id, d.label),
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
    setState(() => tnc.config.txSerialId = picked);
    await tnc.persistConfig();
    _toast(s.tncTxSerialHint);
  }

  int _intOf(TextEditingController c, int fallback) =>
      int.tryParse(c.text.trim()) ?? fallback;

  Future<void> _collect() async {
    final c = tnc.config;
    c.txDelayMs = _intOf(_txDelay, c.txDelayMs).clamp(0, 2550);
    c.txTailMs = _intOf(_txTail, c.txTailMs).clamp(0, 2550);
    c.persistence = _intOf(_persistence, c.persistence).clamp(0, 255);
    c.slotTimeMs = _intOf(_slotTime, c.slotTimeMs).clamp(0, 2550);
    c.channel = _intOf(_channel, c.channel).clamp(0, 15);
    c.maxFrame = _intOf(_maxFrame, c.maxFrame).clamp(0, 2048);
    c.path = _path.text.trim();
    final tc = RfToCall.normalize(_toCall.text);
    if (tc != null) {
      c.toCall = tc;
      if (_toCall.text != tc) _toCall.text = tc;
    }
    final cmd = int.tryParse(_hwCmd.text.trim());
    c.hardwareCmd = (cmd == null || cmd < 0) ? -1 : cmd.clamp(0, 15);
    c.hardwareVal = _intOf(_hwVal, c.hardwareVal).clamp(0, 255);
    c.initString = _initString.text;
    c.initDelayMs = _intOf(_initDelay, c.initDelayMs).clamp(0, 5000);
    final newBaud = _intOf(_baud, c.serialBaud).clamp(1200, 1000000);
    _baud.text = '$newBaud';
    c.serialBaud = newBaud;
    await tnc.persistConfig();
  }

  Future<void> _setFraming(TncFramingMode mode) async {
    if (tnc.config.framing == mode) return;
    setState(() => tnc.config.framing = mode);
    await tnc.persistConfig();
    if (tnc.connected) {
      await tnc.disconnect();
      await tnc.connect();
    }
    if (mounted) {
      _toast(S.of(context).tncFramingChanged, color: C.green);
    }
    st.reloadUi();
  }

  Future<void> _apply() async {
    await _collect();
    if (!tnc.connected) {
      _toast(S.of(context).kissNeedConnected, color: C.orange);
      return;
    }
    if (tnc.config.framing == TncFramingMode.ax25Hdlc ||
        tnc.config.framing == TncFramingMode.textAprs) {
      if (tnc.device?.needsBaud == true) {
        await tnc.disconnect();
        await tnc.connect();
      }
      _toast(S.of(context).tncFramingChanged, color: C.green);
      setState(() {});
      return;
    }
    tnc.applyKiss();
    if (tnc.device?.needsBaud == true) {
      await tnc.disconnect();
      await tnc.connect();
    }
    _toast(S.of(context).kissParamsSent, color: C.green);
    setState(() {});
  }

  Future<void> _scan() async {
    setState(() => _scanning = true);
    if (!await tnc.requestPermissions()) {
      if (mounted) {
        setState(() => _scanning = false);
        _toast(S.of(context).tncNeedPermission, color: C.red);
      }
      return;
    }
    await tnc.scan();
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _toggleLink() async {
    setState(() => _busy = true);
    if (tnc.connected) {
      await tnc.disconnect();
      st.adoptDeviceLink(DeviceSources.tnc, false);
      st.setConnStatus(ConnPhase.manual);
    } else {
      if (tnc.device == null) {
        setState(() => _busy = false);
        _toast(S.of(context).tncNotBound, color: C.orange);
        return;
      }
      if (!await tnc.requestPermissions()) {
        setState(() => _busy = false);
        _toast(S.of(context).tncNeedPermission, color: C.red);
        return;
      }
      await st.guardDeviceConnect(DeviceSources.tnc);
      await _collect();
      final ok = await tnc.connect();
      st.adoptDeviceLink(DeviceSources.tnc, ok);
      if (ok) {
        st.setConnStatus(ConnPhase.tncConnected,
            arg: tnc.device?.label ?? '');
      } else {
        st.setConnStatus(ConnPhase.retryTnc,
            arg: tnc.lastError, seconds: 8);
        if (tnc.status == TncStatus.openFailed) {
          _toast(S.of(context).tncOpenFailedHint, color: C.red);
        } else {
          _toast('${S.of(context).connectFailedCheckConfig} ${tnc.lastDetail}',
              color: C.red);
        }
      }
    }
    st.reloadUi();
    if (mounted) setState(() => _busy = false);
  }

  String _statusText(S s) {
    switch (tnc.status) {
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
    await _collect();
    final err = await tnc.txSelfTest(st.myFullCall, st.txPath);
    if (!mounted) return;
    setState(() {
      _txTestResult =
          err == null ? s.tncTxTestOk('${tnc.txFrames}') : s.tncTxTestFail(linkErrorText(s, err));
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => SettingsPageShell(
        guideId: 'tncDevice',
        title: s.tncDeviceTitle,
        subtitle: s.tncDeviceDesc,
        icon: Icons.settings_input_antenna_rounded,
        color: C.indigo,
        body: Column(children: [
          _bindCard(s),
          const SizedBox(height: 16),
          _txTestCard(s),
          const SizedBox(height: 16),
          _rfCard(s),
          const SizedBox(height: 16),
          _initCard(s),
          if (tnc.config.framing == TncFramingMode.kiss) ...[
            const SizedBox(height: 16),
            _kissCard(s),
          ],
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _bindCard(S s) {
    final statusValue = tnc.connected
        ? '${_statusText(s)} · ${s.tncStats('${tnc.rxFrames}', '${tnc.txFrames}')}'
        : _statusText(s);
    return SettingsSectionCard(
      title: s.tncBindTitle,
      subtitle: s.tncBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.indigo,
      children: [
        if (st.tncPkwdwplConflict)
          SettingsHint('${s.deviceConflictTitle}：${s.deviceConflictDesc}',
              color: C.red),
        SettingsRow2(
          s.tncBoundDevice,
          tnc.device?.label ?? s.tncNotBound,
          valueColor: tnc.device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          statusValue,
          valueColor: tnc.connected
              ? C.green
              : (tnc.connecting ? C.blue : C.slate),
        ),
        SettingsChoice<TncFramingMode>(
          s.tncFraming,
          value: tnc.config.framing,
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
        if (tnc.config.framing == TncFramingMode.ax25Hdlc)
          SettingsHint(s.tncFramingRawHint, color: C.orange),
        if (tnc.config.framing == TncFramingMode.textAprs)
          SettingsHint(s.tncFramingTextHint, color: C.orange),
        if (!_supported) SettingsHint(s.tncSupportedNo, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _scanning || !_supported ? null : _scan,
                icon: _scanning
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
                onPressed: _busy || !_supported ? null : _toggleLink,
                icon: Icon(
                  tnc.connected
                      ? Icons.link_off_rounded
                      : Icons.link_rounded,
                  size: 16,
                ),
                label: Text(tnc.connected ? s.disconnect : s.tncConnectAction),
                style: FilledButton.styleFrom(
                  backgroundColor: tnc.connected ? C.red : C.green,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (tnc.device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: () async {
                  tnc.bind(null);
                  setState(() {});
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(s.tncUnbind, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  setState(() => _busy = true);
                  await tnc.restart();
                  st.adoptDeviceLink(DeviceSources.tnc, tnc.connected);
                  st.reloadUi();
                  if (mounted) setState(() => _busy = false);
                },
                icon: const Icon(Icons.restart_alt_rounded, size: 15),
                label: Text(s.tncRestart, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.orange),
              ),
            ]),
          ),
        if (tnc.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in tnc.devices) _deviceTile(d),
        ] else if (!_scanning)
          SettingsHint(s.tncNoPaired, icon: Icons.bluetooth_disabled_rounded),
      ],
    );
  }

  Widget _deviceTile(TncDevice d) {
    final s = S.of(context);
    final selected = tnc.device?.id == d.id;
    final isK10 = '${d.name} ${d.id}'.toUpperCase().contains('K10');
    final owner = selected ? null : st.deviceBoundBy(d.id);
    final usedByPkwdwpl = owner == DeviceSources.pkwdwpl;
    final pkwdwplBusy = usedByPkwdwpl && st.pkwdwpl.connected;
    return InkWell(
      onTap: pkwdwplBusy
          ? null
          : () async {
              st.takeOverDeviceBinding(DeviceSources.tnc, d);
              tnc.bind(d);
              if (mounted) setState(() {});
            },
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
                        : ts(12,
                            w: selected
                                ? FontWeight.w700
                                : FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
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

  Widget _initCard(S s) {
    return SettingsFold(
      title: s.tncInitTitle,
      subtitle: s.tncInitSubtitle,
      icon: Icons.terminal_rounded,
      color: C.purple,
      open: _initOpen,
      onToggle: () => setState(() => _initOpen = !_initOpen),
      children: [
        SettingsHint(
          tnc.config.framing == TncFramingMode.kiss
              ? s.tncInitTip
              : s.tncInitRawTip,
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
              hintText: tnc.config.framing == TncFramingMode.kiss
                  ? 'KISS ON\nRESTART'
                  : null,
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
        SettingsInput(s.tncInitDelay, _initDelay,
            tip: s.tncInitDelayTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.tncSerialBaud, _baud,
            tip: s.tncSerialBaudTip,
            focusNode: _baudFocus,
            onEditingComplete: () => unawaited(_collect())),
        if (_desktopSerial)
          SettingsNavRow(
            title: s.tncTxSerial,
            subtitle: s.tncTxSerialHint,
            icon: Icons.call_made_rounded,
            color: C.indigo,
            trailing: _txSerialLabel(s),
            onTap: () => unawaited(_pickTxSerial(s)),
          ),
        if (tnc.device?.needsBaud == true)
          SettingsHint(s.tncSerialBaudHint, color: C.orange)
        else
          SettingsHint(s.tncSerialBaudBluetooth, color: C.grey),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: tnc.connected
                  ? () async {
                      await _collect();
                      final n = await tnc.sendInitString();
                      if (!mounted) return;
                      _toast(
                        n == 0 ? s.tncInitEmpty : s.tncInitSent(n),
                        color: n == 0 ? C.orange : C.green,
                      );
                      setState(() {});
                    }
                  : null,
              icon: const Icon(Icons.send_rounded, size: 16),
              label: Text(s.tncInitSendAction, style: ts(12, w: FontWeight.w600)),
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

  Widget _kissCard(S s) {
    return SettingsFold(
      title: s.kissParamsTitle,
      subtitle: s.kissParamsSubtitle,
      icon: Icons.tune_rounded,
      color: C.cyan,
      open: _kissOpen,
      onToggle: () => setState(() => _kissOpen = !_kissOpen),
      children: [
        SettingsSwitch(s.tncPushParams, value: tnc.config.pushKissParams,
            color: C.cyan, onChanged: (v) async {
          tnc.config.pushKissParams = v;
          await tnc.persistConfig();
          if (mounted) setState(() {});
        }),
        SettingsHint(s.tncPushParamsTip, color: C.cyan),
        SettingsInput(s.kissTxDelay, _txDelay,
            tip: s.kissTxDelayTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissTxTail, _txTail,
            tip: s.kissTxTailTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissPersistence, _persistence,
            tip: s.kissPersistenceTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissSlotTime, _slotTime,
            tip: s.kissSlotTimeTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsSwitch(s.kissFullDuplex, value: tnc.config.fullDuplex,
            color: C.red, onChanged: (v) async {
          tnc.config.fullDuplex = v;
          await tnc.persistConfig();
          setState(() {});
        }),
        SettingsInput(s.kissChannel, _channel,
            tip: s.kissChannelTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissMaxFrame, _maxFrame,
            tip: s.kissMaxFrameTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissRfPath, _path,
            tip: s.kissRfPathTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissHardwareCmd, _hwCmd,
            tip: s.kissHardwareTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissHardwareVal, _hwVal,
            tip: s.kissHardwareTip,
            onChanged: (_) => unawaited(_collect())),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: _apply,
              icon: const Icon(Icons.upload_rounded, size: 16),
              label: Text(s.kissApplyParams,
                  style: ts(13, c: Colors.white, w: FontWeight.w700)),
              style: FilledButton.styleFrom(
                backgroundColor: C.cyan,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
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
                  if (!tnc.connected) {
                    _toast(s.kissNeedConnected, color: C.orange);
                    return;
                  }
                  tnc.kissReturn();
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

  Widget _txTestCard(S s) {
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
                child: Text(_txTestResult,
                    style: ts(11, c: C.slate, h: 1.4)),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: FilledButton.icon(
              onPressed: tnc.connected && !_busy ? _txSelfTest : null,
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: Text(s.tncTxTestAction,
                  style: ts(12, c: Colors.white, w: FontWeight.w600)),
              style: FilledButton.styleFrom(
                backgroundColor: C.orange,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
        if (!tnc.connected) SettingsHint(s.tncNeedConnected, color: C.grey),
      ],
    );
  }

  Future<void> _setRfBeacon(bool v) async {
    if (v && !st.ensureRfConsent(() => unawaited(_setRfBeacon(true)))) return;
    tnc.config.rfBeacon = v;
    await tnc.persistConfig();
    st.reloadUi();
    if (mounted) setState(() {});
  }

  Widget _rfCard(S s) {
    return SettingsSectionCard(
      title: s.tncMsgTitle,
      subtitle: s.tncMsgDesc,
      icon: Icons.warning_amber_rounded,
      color: C.orange,
      children: [
        SettingsInput(s.rfToCall, _toCall,
            tip: s.rfToCallTip,
            hint: 'APALOC',
            onChanged: (_) => unawaited(_collect())),
        SettingsSwitch(s.kissRfBeacon, value: tnc.config.rfBeacon,
            color: C.orange, onChanged: (v) => unawaited(_setRfBeacon(v))),
        SettingsHint(s.kissRfBeaconTip, color: C.orange),
        SettingsSwitch(s.kissAutoAck, value: tnc.config.autoAck,
            color: C.cyan, onChanged: (v) async {
          tnc.config.autoAck = v;
          await tnc.persistConfig();
          if (mounted) setState(() {});
        }),
        SettingsHint(s.kissAutoAckTip),
        SettingsSwitch(s.kissAutoReconnect, value: tnc.config.autoReconnect,
            color: C.green, onChanged: (v) async {
          tnc.config.autoReconnect = v;
          await tnc.persistConfig();
          if (mounted) setState(() {});
        }),
      ],
    );
  }
}
